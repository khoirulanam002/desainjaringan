import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/services/network_info_service.dart';
import '../../domain/models/network_info_model.dart';

final networkInfoServiceProvider = Provider<NetworkInfoService>((ref) {
  return NetworkInfoService();
});

/// Reactively exposes the connectivity stream.
/// Watches stream events and manages registration lifecycle cleanly.
final connectivityStreamProvider = StreamProvider.autoDispose<ConnectionType>((ref) {
  final service = ref.watch(networkInfoServiceProvider);
  return service.connectivityStream;
});

class NetworkInfoNotifier extends AsyncNotifier<NetworkInfoModel> {
  @override
  FutureOr<NetworkInfoModel> build() async {
    // Watch the connectivity status.
    // When the network status changes (e.g. WiFi connects/disconnects),
    // Riverpod automatically invalidates and rebuilds this notifier.
    final connectivityAsync = ref.watch(connectivityStreamProvider);
    final ConnectionType connectionType = connectivityAsync.value ?? ConnectionType.none;

    final service = ref.read(networkInfoServiceProvider);

    // If we are completely offline, return offline state instantly.
    if (connectionType == ConnectionType.none) {
      return const NetworkInfoModel(connectionType: ConnectionType.none);
    }

    return service.getNetworkInfo();
  }

  /// Manually force-refresh network parameters
  Future<void> refresh() async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() {
      return ref.read(networkInfoServiceProvider).getNetworkInfo();
    });
  }
}

final networkInfoProvider = AsyncNotifierProvider.autoDispose<NetworkInfoNotifier, NetworkInfoModel>(() {
  return NetworkInfoNotifier();
});
