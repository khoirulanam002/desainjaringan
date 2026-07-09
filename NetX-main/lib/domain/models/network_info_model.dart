enum ConnectionType { wifi, cellular, none }

class NetworkInfoModel {
  final ConnectionType connectionType;
  final String? publicIp;
  final String? localIp;
  final String? subnetMask;
  final String? gateway;
  final String? ssid;

  const NetworkInfoModel({
    required this.connectionType,
    this.publicIp,
    this.localIp,
    this.subnetMask,
    this.gateway,
    this.ssid,
  });

  NetworkInfoModel copyWith({
    ConnectionType? connectionType,
    String? publicIp,
    String? localIp,
    String? subnetMask,
    String? gateway,
    String? ssid,
  }) {
    return NetworkInfoModel(
      connectionType: connectionType ?? this.connectionType,
      publicIp: publicIp ?? this.publicIp,
      localIp: localIp ?? this.localIp,
      subnetMask: subnetMask ?? this.subnetMask,
      gateway: gateway ?? this.gateway,
      ssid: ssid ?? this.ssid,
    );
  }

  @override
  String toString() {
    return 'NetworkInfoModel(connectionType: $connectionType, publicIp: $publicIp, localIp: $localIp, subnetMask: $subnetMask, gateway: $gateway, ssid: $ssid)';
  }
}
