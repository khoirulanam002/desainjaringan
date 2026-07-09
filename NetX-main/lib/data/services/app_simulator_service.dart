import '../../domain/models/app_requirement_model.dart';
import '../../domain/models/speed_test_result.dart';

class SimulatorResult {
  final AppRequirementModel requirement;
  final RequirementVerdict verdict;
  final String rationale;

  const SimulatorResult({
    required this.requirement,
    required this.verdict,
    required this.rationale,
  });
}

class AppSimulatorService {
  /// Local lookup table of app bandwidth requirements as specified in §2.4 and §10.1
  static const List<AppRequirementModel> defaultRequirements = [
    AppRequirementModel(
      appName: 'Google Meet (HD)',
      category: 'Konferensi Video',
      minDownloadMbps: 3.2,
      minUploadMbps: 3.2,
      maxPingMs: 150.0,
    ),
    AppRequirementModel(
      appName: 'YouTube 4K Streaming',
      category: 'Streaming Video',
      minDownloadMbps: 20.0,
      minUploadMbps: 0.0,
      maxPingMs: 250.0,
    ),
    AppRequirementModel(
      appName: 'YouTube 1080p',
      category: 'Streaming Video',
      minDownloadMbps: 5.0,
      minUploadMbps: 0.0,
      maxPingMs: 250.0,
    ),
    AppRequirementModel(
      appName: 'Cloud Gaming (GeForce NOW)',
      category: 'Gaming',
      minDownloadMbps: 15.0,
      minUploadMbps: 5.0,
      maxPingMs: 40.0,
    ),
    AppRequirementModel(
      appName: 'Spotify (Sangat Tinggi)',
      category: 'Streaming Audio',
      minDownloadMbps: 0.3,
      minUploadMbps: 0.0,
      maxPingMs: 300.0,
    ),
    AppRequirementModel(
      appName: 'Mobile Legends / PUBG Mobile',
      category: 'Gaming Online',
      minDownloadMbps: 2.0,
      minUploadMbps: 1.0,
      maxPingMs: 60.0,
    ),
  ];

  /// Evaluates the user's latest speed test results against standard applications
  List<SimulatorResult> evaluateRequirements(SpeedTestResult? speedResult) {
    if (speedResult == null) return [];

    return defaultRequirements.map((req) {
      final downloadMbps = speedResult.downloadMbps;
      final uploadMbps = speedResult.uploadMbps;
      final pingMs = speedResult.pingMs;

      // Hard failures
      final bool dlFail = downloadMbps < req.minDownloadMbps;
      final bool ulFail = req.minUploadMbps > 0 && uploadMbps < req.minUploadMbps;
      final bool pingFail = req.maxPingMs > 0 && pingMs > req.maxPingMs;

      if (dlFail || ulFail || pingFail) {
        // Collect specific fail reasons
        final List<String> reasons = [];
        if (dlFail) {
          reasons.add('unduh kurang (${downloadMbps.toStringAsFixed(1)} < ${req.minDownloadMbps} Mbps)');
        }
        if (ulFail) {
          reasons.add('unggah kurang (${uploadMbps.toStringAsFixed(1)} < ${req.minUploadMbps} Mbps)');
        }
        if (pingFail) {
          reasons.add('ping terlalu lambat (${pingMs.toStringAsFixed(0)} > ${req.maxPingMs.toStringAsFixed(0)} ms)');
        }
        return SimulatorResult(
          requirement: req,
          verdict: RequirementVerdict.tidakLayak,
          rationale: 'Tidak memenuhi syarat minimum: ${reasons.join(', ')}.',
        );
      }

      // Marginal conditions (within 20% margin above minimum or 80% margin below max ping)
      final bool dlMarginal = downloadMbps < (req.minDownloadMbps * 1.25);
      final bool ulMarginal = req.minUploadMbps > 0 && uploadMbps < (req.minUploadMbps * 1.25);
      final bool pingMarginal = req.maxPingMs > 0 && pingMs > (req.maxPingMs * 0.75);

      if (dlMarginal || ulMarginal || pingMarginal) {
        final List<String> margins = [];
        if (dlMarginal) margins.add('kecepatan unduh pas-pasan');
        if (ulMarginal) margins.add('kecepatan unggah terbatas');
        if (pingMarginal) margins.add('ping kurang ideal');

        return SimulatorResult(
          requirement: req,
          verdict: RequirementVerdict.marginal,
          rationale: 'Bisa berjalan, namun ${margins.join(' dan ')}.',
        );
      }

      return SimulatorResult(
        requirement: req,
        verdict: RequirementVerdict.layak,
        rationale: 'Sangat lancar. Koneksi Anda melebihi semua syarat minimum.',
      );
    }).toList();
  }
}
