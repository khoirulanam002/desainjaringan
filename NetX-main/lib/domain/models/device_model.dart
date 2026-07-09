class DeviceModel {
  final String ipAddress;
  final String? hostname;
  final bool isCurrentDevice;
  final DateTime discoveredAt;

  const DeviceModel({
    required this.ipAddress,
    this.hostname,
    required this.isCurrentDevice,
    required this.discoveredAt,
  });

  DeviceModel copyWith({
    String? ipAddress,
    String? hostname,
    bool? isCurrentDevice,
    DateTime? discoveredAt,
  }) {
    return DeviceModel(
      ipAddress: ipAddress ?? this.ipAddress,
      hostname: hostname ?? this.hostname,
      isCurrentDevice: isCurrentDevice ?? this.isCurrentDevice,
      discoveredAt: discoveredAt ?? this.discoveredAt,
    );
  }

  @override
  String toString() {
    return 'DeviceModel(ipAddress: $ipAddress, hostname: $hostname, isCurrentDevice: $isCurrentDevice, discoveredAt: $discoveredAt)';
  }
}
