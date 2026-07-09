import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/services/device_scanner_service.dart';
import '../../domain/models/device_model.dart';

final deviceScannerServiceProvider = Provider<DeviceScannerService>((ref) {
  return DeviceScannerService();
});

class DeviceScannerState {
  final bool isScanning;
  final List<DeviceModel> devices;
  final String? errorMessage;

  const DeviceScannerState({
    required this.isScanning,
    required this.devices,
    this.errorMessage,
  });

  factory DeviceScannerState.initial() => const DeviceScannerState(
        isScanning: false,
        devices: [],
      );

  DeviceScannerState copyWith({
    bool? isScanning,
    List<DeviceModel>? devices,
    String? errorMessage,
  }) {
    return DeviceScannerState(
      isScanning: isScanning ?? this.isScanning,
      devices: devices ?? this.devices,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }
}

class DeviceScannerNotifier extends Notifier<DeviceScannerState> {
  StreamSubscription<DeviceModel>? _subscription;

  @override
  DeviceScannerState build() {
    ref.onDispose(() {
      _subscription?.cancel();
      ref.read(deviceScannerServiceProvider).cancelScan();
    });
    return DeviceScannerState.initial();
  }

  /// Starts scanning the network segment.
  void startScan(String localIp) {
    _subscription?.cancel();
    ref.read(deviceScannerServiceProvider).cancelScan();

    state = const DeviceScannerState(isScanning: true, devices: []);

    final service = ref.read(deviceScannerServiceProvider);
    _subscription = service.scanLocalNetwork(localIp).listen(
      (device) {
        final exists = state.devices.any((d) => d.ipAddress == device.ipAddress);
        if (!exists) {
          final updatedList = [...state.devices, device];
          // Sort numerically by the last IP segment
          updatedList.sort((a, b) {
            final aSegment = int.tryParse(a.ipAddress.split('.').last) ?? 0;
            final bSegment = int.tryParse(b.ipAddress.split('.').last) ?? 0;
            return aSegment.compareTo(bSegment);
          });
          state = state.copyWith(devices: updatedList);
        }
      },
      onError: (err) {
        state = state.copyWith(
          isScanning: false,
          errorMessage: 'Pemindaian terganggu: ${err.toString()}',
        );
      },
      onDone: () {
        state = state.copyWith(isScanning: false);
      },
    );
  }

  /// Cancels the scanner sweep.
  void stopScan() {
    _subscription?.cancel();
    ref.read(deviceScannerServiceProvider).cancelScan();
    state = state.copyWith(isScanning: false);
  }
}

final deviceScannerProvider = NotifierProvider.autoDispose<DeviceScannerNotifier, DeviceScannerState>(() {
  return DeviceScannerNotifier();
});
