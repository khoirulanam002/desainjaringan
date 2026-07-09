class AppRequirementModel {
  final String appName;
  final String category;
  final double minDownloadMbps;
  final double minUploadMbps;
  final double maxPingMs;

  const AppRequirementModel({
    required this.appName,
    required this.category,
    required this.minDownloadMbps,
    required this.minUploadMbps,
    required this.maxPingMs,
  });

  factory AppRequirementModel.fromJson(Map<String, dynamic> json) {
    return AppRequirementModel(
      appName: json['appName'] as String,
      category: json['category'] as String,
      minDownloadMbps: (json['minDownloadMbps'] as num).toDouble(),
      minUploadMbps: (json['minUploadMbps'] as num).toDouble(),
      maxPingMs: (json['maxPingMs'] as num).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'appName': appName,
      'category': category,
      'minDownloadMbps': minDownloadMbps,
      'minUploadMbps': minUploadMbps,
      'maxPingMs': maxPingMs,
    };
  }

  @override
  String toString() {
    return 'AppRequirementModel(appName: $appName, category: $category, minDownloadMbps: $minDownloadMbps, minUploadMbps: $minUploadMbps, maxPingMs: $maxPingMs)';
  }
}

enum RequirementVerdict {
  layak,    // Suitable
  marginal, // Borderline
  tidakLayak // Unsuitable
}
