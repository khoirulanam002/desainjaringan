import 'dart:async';
import 'dart:io';
import 'dart:isolate';
import '../../domain/models/device_model.dart';

class ScannerParams {
  final String subnetBase;
  final SendPort sendPort;
  final int concurrency;
  final List<String> currentDeviceIps;

  ScannerParams({
    required this.subnetBase,
    required this.sendPort,
    required this.concurrency,
    required this.currentDeviceIps,
  });
}

class DeviceScannerService {
  Isolate? _scannerIsolate;
  ReceivePort? _receivePort;
  StreamController<DeviceModel>? _controller;

  /// Starts scanning the local network segment.
  /// Emits discovered devices via Stream.
  Stream<DeviceModel> scanLocalNetwork(String localIp) {
    _controller = StreamController<DeviceModel>();
    _receivePort = ReceivePort();

    final parts = localIp.split('.');
    if (parts.length != 4) {
      _controller?.addError(Exception('IP lokal tidak valid untuk subnet sweep'));
      _controller?.close();
      return const Stream.empty();
    }

    final subnetBase = '${parts[0]}.${parts[1]}.${parts[2]}.';
    
    // Determine target local IPs to flag
    final List<String> currentDeviceIps = [localIp, '127.0.0.1'];

    // Spawn Isolate to perform background sweeping without blocking UI thread
    Isolate.spawn(
      _isolateEntry,
      ScannerParams(
        subnetBase: subnetBase,
        sendPort: _receivePort!.sendPort,
        concurrency: 25, // Sweep 25 IPs in parallel
        currentDeviceIps: currentDeviceIps,
      ),
    ).then((isolate) {
      _scannerIsolate = isolate;
    }).catchError((e) {
      _controller?.addError(e);
      _controller?.close();
    });

    // Listen for discoveries sent back from the isolate
    _receivePort!.listen(
      (message) {
        if (message is String) {
          if (message == 'DONE') {
            _cleanup();
            _controller?.close();
          } else {
            // Message format: "IP;hostname" or "IP;null"
            final segments = message.split(';');
            final ip = segments[0];
            final String? resolvedHost = (segments.length > 1 && segments[1] != 'null') 
                ? segments[1] 
                : null;

            final isCurrent = ip == localIp;
            _controller?.add(DeviceModel(
              ipAddress: ip,
              hostname: isCurrent ? 'Perangkat Ini' : resolvedHost,
              isCurrentDevice: isCurrent,
              discoveredAt: DateTime.now(),
            ));
          }
        }
      },
      onDone: () {
        _controller?.close();
      },
    );

    return _controller!.stream;
  }

  /// Entry point for the background Isolate
  static void _isolateEntry(ScannerParams params) async {
    final List<int> hosts = List<int>.generate(254, (i) => i + 1);
    int currentIndex = 0;

    Future<void> worker() async {
      while (currentIndex < hosts.length) {
        final hostNum = hosts[currentIndex++];
        final ip = '${params.subnetBase}$hostNum';

        final isAlive = await _probeHost(ip);
        if (isAlive) {
          final hostname = await _resolveHostname(ip);
          params.sendPort.send('$ip;$hostname');
        }
      }
    }

    // Run parallel workers up to concurrency limit
    final List<Future<void>> workers = [];
    for (int i = 0; i < params.concurrency; i++) {
      workers.add(worker());
    }

    await Future.wait(workers);
    params.sendPort.send('DONE');
  }

  /// Probes hostnames using reverse DNS query.
  /// Runs inside the worker isolate to avoid blocking the main UI thread.
  static Future<String?> _resolveHostname(String ip) async {
    try {
      final address = InternetAddress(ip);
      // Run reverse DNS lookup with a short timeout to prevent slow sweeps
      final resolved = await address.reverse().timeout(const Duration(milliseconds: 600));
      if (resolved.host != resolved.address) {
        return resolved.host;
      }
    } catch (_) {
      // Fail silently
    }
    return null;
  }

  /// Probe a single IP address by attempting TCP socket connection on common ports.
  /// If connection is successful or explicitly refused, the host is deemed online.
  static Future<bool> _probeHost(String ip) async {
    // List of common ports to probe: HTTP (80), HTTPS (443), NetBIOS/SMB (135, 139, 445), SSH (22), DNS (53), Web (8080)
    final ports = [80, 443, 139, 445, 22, 53, 8080];
    
    for (final port in ports) {
      try {
        final socket = await Socket.connect(ip, port, timeout: const Duration(milliseconds: 300));
        await socket.close();
        return true; // Socket successfully opened
      } on SocketException catch (e) {
        // Connection refused (e.g. Error 61, 111, 1225) means host is online but port is closed.
        // Timeout means host is likely offline or blocking probes.
        final errorStr = e.toString().toLowerCase();
        if (errorStr.contains('connection refused') || 
            e.osError?.errorCode == 61 || 
            e.osError?.errorCode == 111 || 
            e.osError?.errorCode == 1225) {
          return true;
        }
      } catch (_) {
        // Fallthrough
      }
    }
    return false;
  }

  void _cleanup() {
    _scannerIsolate?.kill(priority: Isolate.beforeNextEvent);
    _scannerIsolate = null;
    _receivePort?.close();
    _receivePort = null;
  }

  /// Cancels the running scanner.
  void cancelScan() {
    _cleanup();
    _controller?.close();
  }
}
