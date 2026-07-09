import 'dart:async';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/services/speed_test_service.dart';
import '../../domain/models/speed_test_result.dart';

final speedTestServiceProvider = Provider<SpeedTestService>((ref) {
  return SpeedTestService();
});

class LastSpeedTestResultNotifier extends Notifier<SpeedTestResult?> {
  @override
  SpeedTestResult? build() => null;

  void updateResult(SpeedTestResult? result) {
    state = result;
  }
}

/// Shared state holding the last completed Speed Test result.
/// Fulfills §6.3 for State Sharing between the test dashboard and simulator.
final lastSpeedTestResultProvider = NotifierProvider<LastSpeedTestResultNotifier, SpeedTestResult?>(() {
  return LastSpeedTestResultNotifier();
});

class SpeedTestNotifier extends Notifier<SpeedTestState> {
  StreamSubscription<SpeedTestState>? _subscription;
  CancelToken? _cancelToken;

  @override
  SpeedTestState build() {
    ref.onDispose(() {
      _subscription?.cancel();
      _cancelToken?.cancel();
    });
    return SpeedTestState.initial();
  }

  /// Begins the asynchronous speed testing suite.
  void startTest() {
    _subscription?.cancel();
    _cancelToken?.cancel();
    _cancelToken = CancelToken();

    state = SpeedTestState.initial().copyWith(phase: SpeedTestPhase.ping);

    final service = ref.read(speedTestServiceProvider);
    _subscription = service.runSpeedTest(_cancelToken!).listen(
      (update) {
        state = update;
        if (update.phase == SpeedTestPhase.completed) {
          ref.read(lastSpeedTestResultProvider.notifier).updateResult(SpeedTestResult(
            downloadMbps: update.finalDownloadMbps,
            uploadMbps: update.finalUploadMbps,
            pingMs: update.pingMs,
            jitterMs: update.jitterMs,
            timestamp: DateTime.now(),
          ));
        }
      },
      onError: (err) {
        state = state.copyWith(
          phase: SpeedTestPhase.error,
          errorMessage: 'Terjadi kegagalan tidak terduga: ${err.toString()}',
        );
      },
    );
  }

  /// Aborts any active speed test.
  void cancelTest() {
    _subscription?.cancel();
    _cancelToken?.cancel();
    state = SpeedTestState.initial();
  }
}

final speedTestProvider = NotifierProvider.autoDispose<SpeedTestNotifier, SpeedTestState>(() {
  return SpeedTestNotifier();
});
