import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/services/app_simulator_service.dart';
import 'speed_test_provider.dart';

final appSimulatorServiceProvider = Provider<AppSimulatorService>((ref) {
  return AppSimulatorService();
});

/// Evaluates connection quality against app network requirements.
/// Automatically updates when `lastSpeedTestResultProvider` changes.
final appSimulatorProvider = Provider.autoDispose<List<SimulatorResult>>((ref) {
  final speedResult = ref.watch(lastSpeedTestResultProvider);
  final service = ref.watch(appSimulatorServiceProvider);
  return service.evaluateRequirements(speedResult);
});
