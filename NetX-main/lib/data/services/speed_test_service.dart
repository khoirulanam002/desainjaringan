import 'dart:async';
import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

enum SpeedTestPhase { idle, ping, download, upload, completed, error }

class SpeedTestState {
  final SpeedTestPhase phase;
  final double progress; // 0.0 to 1.0
  final double currentSpeedMbps;
  final double pingMs;
  final double jitterMs;
  final double finalDownloadMbps;
  final double finalUploadMbps;
  final String? errorMessage;

  const SpeedTestState({
    required this.phase,
    required this.progress,
    required this.currentSpeedMbps,
    required this.pingMs,
    required this.jitterMs,
    required this.finalDownloadMbps,
    required this.finalUploadMbps,
    this.errorMessage,
  });

  factory SpeedTestState.initial() => const SpeedTestState(
        phase: SpeedTestPhase.idle,
        progress: 0,
        currentSpeedMbps: 0,
        pingMs: 0,
        jitterMs: 0,
        finalDownloadMbps: 0,
        finalUploadMbps: 0,
      );

  SpeedTestState copyWith({
    SpeedTestPhase? phase,
    double? progress,
    double? currentSpeedMbps,
    double? pingMs,
    double? jitterMs,
    double? finalDownloadMbps,
    double? finalUploadMbps,
    String? errorMessage,
  }) {
    return SpeedTestState(
      phase: phase ?? this.phase,
      progress: progress ?? this.progress,
      currentSpeedMbps: currentSpeedMbps ?? this.currentSpeedMbps,
      pingMs: pingMs ?? this.pingMs,
      jitterMs: jitterMs ?? this.jitterMs,
      finalDownloadMbps: finalDownloadMbps ?? this.finalDownloadMbps,
      finalUploadMbps: finalUploadMbps ?? this.finalUploadMbps,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }
}

class SpeedTestService {
  /// Starts the speed test suite, yielding progress state over a Stream.
  Stream<SpeedTestState> runSpeedTest(CancelToken globalCancelToken) async* {
    SpeedTestState state = SpeedTestState.initial().copyWith(phase: SpeedTestPhase.ping);
    yield state;

    // Create phase-specific cancel tokens to immediately abort active network requests
    // when each phase finishes, preventing background downloads from clogging subsequent runs.
    final downloadCancelToken = CancelToken();
    final uploadCancelToken = CancelToken();

    // Link global cancellation to phase-specific tokens
    globalCancelToken.whenCancel.then((_) {
      if (!downloadCancelToken.isCancelled) downloadCancelToken.cancel('Global cancel');
      if (!uploadCancelToken.isCancelled) uploadCancelToken.cancel('Global cancel');
    });

    const targetHost = 'speed.cloudflare.com';
    List<double> pingSamples = [];

    // --- PHASE 1: PING & JITTER (TCP Latency) ---
    try {
      for (int i = 0; i < 10; i++) {
        if (globalCancelToken.isCancelled) throw Exception('Test dibatalkan oleh pengguna');
        
        final stopwatch = Stopwatch()..start();
        final socket = await Socket.connect(targetHost, 443, timeout: const Duration(seconds: 2));
        stopwatch.stop();
        await socket.close();

        final double sampleMs = stopwatch.elapsedMicroseconds / 1000.0;
        pingSamples.add(sampleMs);
        
        state = state.copyWith(
          progress: (i + 1) / 10.0 * 0.1, // Ping represents 10% progress
          pingMs: sampleMs,
        );
        yield state;
        
        await Future.delayed(const Duration(milliseconds: 80));
      }

      double avgPing = pingSamples.reduce((a, b) => a + b) / pingSamples.length;
      double sumJitterDiff = 0.0;
      for (int i = 0; i < pingSamples.length - 1; i++) {
        sumJitterDiff += (pingSamples[i + 1] - pingSamples[i]).abs();
      }
      double jitter = sumJitterDiff / (pingSamples.length - 1);

      state = state.copyWith(
        pingMs: avgPing,
        jitterMs: jitter,
        phase: SpeedTestPhase.download,
        progress: 0.1,
      );
      yield state;
    } catch (e) {
      yield state.copyWith(
        phase: SpeedTestPhase.error,
        errorMessage: 'Gagal mengukur latensi: ${e.toString()}',
      );
      return;
    }

    // --- PHASE 2: DOWNLOAD SPEED (Single-connection / Fixed 6s Duration / Warmup Discard) ---
    // Uses Vultr Singapore Looking Glass mirror which is open for bandwidth benchmark testing,
    // offering close proximity to Southeast Asia (low latency/high speed) without WAF rate-limiting.
    try {
      final downloadStopwatch = Stopwatch()..start();
      int totalDownloadBytes = 0;
      int measurementDownloadBytes = 0;
      final measurementDownloadStopwatch = Stopwatch();
      bool warmupFinished = false;
      bool downloadFinished = false;

      // Worker thread downloading chunk stream to minimize memory allocations and GC spikes
      Future<void> downloadWorker() async {
        final workerDio = Dio(BaseOptions(
          connectTimeout: const Duration(seconds: 5),
          receiveTimeout: const Duration(seconds: 5),
        ));
        
        try {
          int lastReceived = 0;
          // Request a large 100MB payload as a stream from Singapore server (closest to Indonesia)
          final response = await workerDio.get<ResponseBody>(
            'https://sgp-ping.vultr.com/vultr.com.100MB.bin',
            cancelToken: downloadCancelToken,
            options: Options(responseType: ResponseType.stream),
          );

          if (response.data != null) {
            await for (final chunk in response.data!.stream) {
              if (downloadCancelToken.isCancelled) break;
              
              final received = lastReceived + chunk.length;
              final delta = received - lastReceived;
              lastReceived = received;
              
              totalDownloadBytes += delta;
              if (warmupFinished) {
                measurementDownloadBytes += delta;
              }
            }
          }
        } catch (e) {
          if (e is DioException && CancelToken.isCancel(e)) {
            // Safe, normal cancellation when 6s is up
          } else {
            debugPrint('NetX Download Worker error: $e');
          }
        } finally {
          workerDio.close();
          downloadFinished = true;
        }
      }

      // Launch single download worker
      final downloadFuture = downloadWorker();

      double smoothedSpeed = 0.0;
      const double alpha = 0.20;

      while (downloadStopwatch.elapsed.inMilliseconds < 6000 && !downloadFinished) {
        if (globalCancelToken.isCancelled) throw Exception('Test dibatalkan oleh pengguna');

        final double elapsedSeconds = downloadStopwatch.elapsedMicroseconds / 1000000.0;
        if (elapsedSeconds > 0) {
          // Warmup transition (ignores first 1.5s slow-start)
          if (!warmupFinished && elapsedSeconds >= 1.5) {
            warmupFinished = true;
            measurementDownloadStopwatch.start();
          }

          // Calculate instant Mbps
          final double instantSpeed = (totalDownloadBytes * 8) / (elapsedSeconds * 1000000.0);
          if (smoothedSpeed == 0.0) {
            smoothedSpeed = instantSpeed;
          } else {
            smoothedSpeed = (alpha * instantSpeed) + ((1.0 - alpha) * smoothedSpeed);
          }

          final double progress = 0.1 + ((elapsedSeconds / 6.0) * 0.45);
          state = state.copyWith(
            progress: progress,
            currentSpeedMbps: smoothedSpeed,
          );
          yield state;
        }
        await Future.delayed(const Duration(milliseconds: 100));
      }

      // Force cancel download workers to immediately free sockets and bandwidth
      if (!downloadCancelToken.isCancelled) {
        downloadCancelToken.cancel('Download phase finished');
      }

      // Wait for download stream to complete or exit
      await downloadFuture;
      measurementDownloadStopwatch.stop();

      final double measurementSeconds = measurementDownloadStopwatch.elapsedMicroseconds / 1000000.0;
      double finalDownload = 0.0;
      if (measurementSeconds > 0 && measurementDownloadBytes > 0) {
        finalDownload = (measurementDownloadBytes * 8) / (measurementSeconds * 1000000.0);
      } else {
        final double totalSec = downloadStopwatch.elapsedMicroseconds / 1000000.0;
        finalDownload = (totalDownloadBytes * 8) / (totalSec * 1000000.0);
      }

      state = state.copyWith(
        finalDownloadMbps: finalDownload > 0 ? finalDownload : 0,
        currentSpeedMbps: 0,
        phase: SpeedTestPhase.upload,
        progress: 0.55,
      );
      yield state;
    } catch (e) {
      if (globalCancelToken.isCancelled) {
        yield state.copyWith(
          phase: SpeedTestPhase.error,
          errorMessage: 'Test dihentikan oleh pengguna',
        );
      } else {
        yield state.copyWith(
          phase: SpeedTestPhase.error,
          errorMessage: 'Gagal mengunduh data: ${e.toString()}',
        );
      }
      return;
    }

    // --- PHASE 3: UPLOAD SPEED (Multi-connection / Fixed 5s Duration / Warmup Discard) ---
    try {
      final uploadStopwatch = Stopwatch()..start();
      int totalUploadBytes = 0;
      int measurementUploadBytes = 0;
      final measurementUploadStopwatch = Stopwatch();
      bool uploadWarmupFinished = false;
      List<int> workerLastSent = [0, 0, 0];

      // Prepare 1MB dummy data chunk
      final dummyData = List<int>.generate(1024 * 1024, (i) => i % 256);

      Future<void> uploadWorker(int workerId) async {
        final workerDio = Dio(BaseOptions(
          connectTimeout: const Duration(seconds: 5),
          receiveTimeout: const Duration(seconds: 5),
        ));

        while (uploadStopwatch.elapsed.inMilliseconds < 5000) {
          if (uploadCancelToken.isCancelled) break;
          try {
            workerLastSent[workerId] = 0;
            await workerDio.post(
              'https://speed.cloudflare.com/__up',
              data: Stream.fromIterable([dummyData]),
              cancelToken: uploadCancelToken,
              options: Options(
                headers: {
                  Headers.contentLengthHeader: dummyData.length,
                },
              ),
              onSendProgress: (sent, total) {
                final delta = sent - workerLastSent[workerId];
                workerLastSent[workerId] = sent;

                totalUploadBytes += delta;
                if (uploadWarmupFinished) {
                  measurementUploadBytes += delta;
                }
              },
            );
          } catch (e) {
            if (e is DioException && CancelToken.isCancel(e)) {
              // Safe normal cancellation when 5s upload completes, exit worker immediately
              break;
            } else {
              debugPrint('NetX Upload Worker $workerId error: $e');
              await Future.delayed(const Duration(milliseconds: 150));
            }
          }
        }
        workerDio.close();
      }

      // Launch 3 parallel upload workers
      final uploadFutures = List.generate(3, (id) => uploadWorker(id));

      double smoothedSpeed = 0.0;
      const double alpha = 0.20;

      while (uploadStopwatch.elapsed.inMilliseconds < 5000) {
        if (globalCancelToken.isCancelled) throw Exception('Test dibatalkan oleh pengguna');

        final double elapsedSeconds = uploadStopwatch.elapsedMicroseconds / 1000000.0;
        if (elapsedSeconds > 0) {
          // Warmup transition (ignores first 1.0s slow-start)
          if (!uploadWarmupFinished && elapsedSeconds >= 1.0) {
            uploadWarmupFinished = true;
            measurementUploadStopwatch.start();
          }

          final double instantSpeed = (totalUploadBytes * 8) / (elapsedSeconds * 1000000.0);
          if (smoothedSpeed == 0.0) {
            smoothedSpeed = instantSpeed;
          } else {
            smoothedSpeed = (alpha * instantSpeed) + ((1.0 - alpha) * smoothedSpeed);
          }

          final double progress = 0.55 + ((elapsedSeconds / 5.0) * 0.45);
          state = state.copyWith(
            progress: progress,
            currentSpeedMbps: smoothedSpeed,
          );
          yield state;
        }
        await Future.delayed(const Duration(milliseconds: 100));
      }

      // Force cancel upload workers to release connection immediately
      if (!uploadCancelToken.isCancelled) {
        uploadCancelToken.cancel('Upload phase finished');
      }

      await Future.wait(uploadFutures);
      measurementUploadStopwatch.stop();

      final double measurementSeconds = measurementUploadStopwatch.elapsedMicroseconds / 1000000.0;
      double finalUpload = 0.0;
      if (measurementSeconds > 0 && measurementUploadBytes > 0) {
        finalUpload = (measurementUploadBytes * 8) / (measurementSeconds * 1000000.0);
      } else {
        final double totalSec = uploadStopwatch.elapsedMicroseconds / 1000000.0;
        finalUpload = (totalUploadBytes * 8) / (totalSec * 1000000.0);
      }

      state = state.copyWith(
        finalUploadMbps: finalUpload > 0 ? finalUpload : 0,
        currentSpeedMbps: 0,
        phase: SpeedTestPhase.completed,
        progress: 1.0,
      );
      yield state;
    } catch (e) {
      if (globalCancelToken.isCancelled) {
        yield state.copyWith(
          phase: SpeedTestPhase.error,
          errorMessage: 'Test dihentikan oleh pengguna',
        );
      } else {
        yield state.copyWith(
          phase: SpeedTestPhase.error,
          errorMessage: 'Gagal mengunggah data: ${e.toString()}',
        );
      }
    }
  }
}
