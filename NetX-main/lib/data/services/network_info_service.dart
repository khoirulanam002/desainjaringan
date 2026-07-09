import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';
import 'package:network_info_plus/network_info_plus.dart';
import 'package:permission_handler/permission_handler.dart';
import '../../domain/models/network_info_model.dart';

class NetworkInfoService {
  final Connectivity _connectivity = Connectivity();
  final NetworkInfo _networkInfo = NetworkInfo();
  
  final Dio _dio = Dio(BaseOptions(
    connectTimeout: const Duration(seconds: 5),
    receiveTimeout: const Duration(seconds: 5),
  ));

  /// Stream of connection type changes
  Stream<ConnectionType> get connectivityStream {
    return _connectivity.onConnectivityChanged.map((results) {
      if (results.isEmpty) return ConnectionType.none;
      return _mapResult(results.first);
    });
  }

  /// Maps ConnectivityResult to Domain ConnectionType
  ConnectionType _mapResult(ConnectivityResult result) {
    switch (result) {
      case ConnectivityResult.wifi:
        return ConnectionType.wifi;
      case ConnectivityResult.mobile:
        return ConnectionType.cellular;
      case ConnectivityResult.none:
      default:
        return ConnectionType.none;
    }
  }

  /// Get current connection type
  Future<ConnectionType> getCurrentConnectionType() async {
    final results = await _connectivity.checkConnectivity();
    if (results.isEmpty) return ConnectionType.none;
    return _mapResult(results.first);
  }

  /// Fetches the public IP address with timeout and fallback providers
  Future<String?> getPublicIp() async {
    // Primary: ipify JSON API
    try {
      final response = await _dio.get('https://api.ipify.org?format=json');
      if (response.statusCode == 200 && response.data != null) {
        return response.data['ip'] as String?;
      }
    } catch (_) {
      // Fallback 1: ipinfo.io JSON API
      try {
        final response = await _dio.get('https://ipinfo.io/json');
        if (response.statusCode == 200 && response.data != null) {
          return response.data['ip'] as String?;
        }
      } catch (_) {
        // Fallback 2: icanhazip.com plain text
        try {
          final response = await _dio.get('https://icanhazip.com');
          if (response.statusCode == 200 && response.data != null) {
            return (response.data as String).trim();
          }
        } catch (_) {
          return null;
        }
      }
    }
    return null;
  }

  /// Gathers all local and public network information
  Future<NetworkInfoModel> getNetworkInfo() async {
    final connectionType = await getCurrentConnectionType();
    if (connectionType == ConnectionType.none) {
      return const NetworkInfoModel(connectionType: ConnectionType.none);
    }

    String? localIp;
    String? subnetMask;
    String? gateway;
    String? ssid;

    if (connectionType == ConnectionType.wifi) {
      try {
        localIp = await _networkInfo.getWifiIP();
        subnetMask = await _networkInfo.getWifiSubmask();
        gateway = await _networkInfo.getWifiGatewayIP();
      } catch (_) {
        // Fail silently for local parameters
      }

      // Read SSID depending on permissions
      final permission = await Permission.location.status;
      if (permission.isGranted) {
        try {
          ssid = await _networkInfo.getWifiName();
          if (ssid != null && ssid.startsWith('"') && ssid.endsWith('"')) {
            ssid = ssid.substring(1, ssid.length - 1);
          }
          if (ssid == null || ssid == "unknown ssid") {
            ssid = "Wi-Fi Terhubung";
          }
        } catch (_) {
          ssid = "Wi-Fi Terhubung";
        }
      } else {
        ssid = "Wi-Fi (Izin Lokasi Diperlukan)";
      }
    } else if (connectionType == ConnectionType.cellular) {
      try {
        localIp = await _networkInfo.getWifiIP();
      } catch (_) {}
      ssid = "Koneksi Seluler";
    }

    // Run public IP fetching concurrently to avoid blocking
    final publicIp = await getPublicIp();

    return NetworkInfoModel(
      connectionType: connectionType,
      publicIp: publicIp,
      localIp: localIp,
      subnetMask: subnetMask,
      gateway: gateway,
      ssid: ssid,
    );
  }
}
