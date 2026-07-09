import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/services/speed_test_service.dart';
import '../providers/speed_test_provider.dart';
import '../theme/colors.dart';
import '../theme/typography.dart';
import '../widgets/axiom_hairline.dart';
import '../widgets/axiom_progress_painter.dart';
import '../widgets/netx_background.dart';

class SpeedTestScreen extends ConsumerWidget {
  const SpeedTestScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final testState = ref.watch(speedTestProvider);
    final notifier = ref.read(speedTestProvider.notifier);

    final bool isRunning = testState.phase == SpeedTestPhase.ping ||
        testState.phase == SpeedTestPhase.download ||
        testState.phase == SpeedTestPhase.upload;

    return Scaffold(
      backgroundColor: AxiomColors.background,
      body: NetXBackground(
        child: SafeArea(
          child: CustomScrollView(
            slivers: [
              // Custom Back Navigation Header
              SliverPadding(
                padding: const EdgeInsets.only(left: 24.0, right: 24.0, top: 40.0, bottom: 10.0),
                sliver: SliverToBoxAdapter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      GestureDetector(
                        onTap: () {
                          if (isRunning) {
                            notifier.cancelTest();
                          }
                          Navigator.of(context).pop();
                        },
                        child: Row(
                          children: [
                            const Icon(Icons.arrow_back, size: 18.0, color: AxiomColors.ink),
                            const SizedBox(width: 8.0),
                            Text(
                              'KEMBALI',
                              style: AxiomTypography.label.copyWith(color: AxiomColors.ink),
                            ),
                          ],
                        ),
                      ),
                      const AxiomHairline(topMargin: 20.0, bottomMargin: 20.0),
                    ],
                  ),
                ),
              ),
  
              // Feature Title
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 24.0),
                sliver: SliverToBoxAdapter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '01 / SPEED TEST',
                        style: AxiomTypography.indexIndicator.copyWith(
                          fontSize: 16.0,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8.0),
                      Text(
                        'MENGUKUR BANDWIDTH JARINGAN',
                        style: AxiomTypography.metadata.copyWith(
                          color: AxiomColors.editorialGrayLight,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
  
              // Large Hero display for speed metrics
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 32.0),
                sliver: SliverToBoxAdapter(
                  child: _buildMetricHero(testState),
                ),
              ),
  
              // Custom Painted Progress Bar
              if (isRunning)
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
                  sliver: SliverToBoxAdapter(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        CustomPaint(
                          size: const Size(double.infinity, 24.0),
                          painter: AxiomProgressPainter(progress: testState.progress),
                        ),
                        const SizedBox(height: 8.0),
                        Text(
                          _getPhaseName(testState.phase),
                          style: AxiomTypography.metadata.copyWith(
                            color: AxiomColors.ink,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
  
              // Asymmetric Secondary Metrics block
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 20.0),
                sliver: SliverToBoxAdapter(
                  child: _buildAsymmetricGrid(testState),
                ),
              ),
  
              // Action Trigger with plenty of whitespace around
              SliverPadding(
                padding: const EdgeInsets.only(left: 24.0, right: 24.0, top: 40.0, bottom: 60.0),
                sliver: SliverToBoxAdapter(
                  child: Center(
                    child: isRunning
                        ? _buildActionButton(
                            label: 'BATALKAN UJI',
                            onTap: () => notifier.cancelTest(),
                            isWarning: true,
                          )
                        : _buildActionButton(
                            label: testState.phase == SpeedTestPhase.completed
                                ? 'UJI KEMBALI'
                                : 'MULAI PENGUJIAN',
                            onTap: () => notifier.startTest(),
                          ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMetricHero(SpeedTestState state) {
    double speedToShow = 0.0;
    String label = 'DOWNLOAD';

    if (state.phase == SpeedTestPhase.download) {
      speedToShow = state.currentSpeedMbps;
    } else if (state.phase == SpeedTestPhase.upload) {
      speedToShow = state.currentSpeedMbps;
      label = 'UPLOAD';
    } else if (state.phase == SpeedTestPhase.completed) {
      speedToShow = state.finalDownloadMbps;
    }

    final String speedString = speedToShow > 0 ? speedToShow.toStringAsFixed(1) : '0.0';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AxiomTypography.label.copyWith(
            color: AxiomColors.editorialGrayLight,
            fontSize: 12.0,
            letterSpacing: 2.0,
          ),
        ),
        const SizedBox(height: 8.0),
        Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Text(
              speedString,
              style: AxiomTypography.heroMetric,
            ),
            const SizedBox(width: 8.0),
            Text(
              'Mbps',
              style: AxiomTypography.subHeading.copyWith(
                fontSize: 24.0,
                fontWeight: FontWeight.w900,
                color: AxiomColors.ink,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildAsymmetricGrid(SpeedTestState state) {
    final String pingStr = state.pingMs > 0 ? '${state.pingMs.toStringAsFixed(0)} ms' : '—';
    final String jitterStr = state.jitterMs > 0 ? '${state.jitterMs.toStringAsFixed(1)} ms' : '—';
    final String uploadStr = state.finalUploadMbps > 0
        ? '${state.finalUploadMbps.toStringAsFixed(1)} Mbps'
        : (state.phase == SpeedTestPhase.upload && state.currentSpeedMbps > 0
            ? '${state.currentSpeedMbps.toStringAsFixed(1)} Mbps'
            : '—');

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Column 1
        Expanded(
          flex: 4,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildGridItem('PING LATENCY', pingStr),
              const SizedBox(height: 24.0),
              _buildGridItem('JITTER STABILITY', jitterStr),
            ],
          ),
        ),
        // Divider line
        Container(
          width: 1.0,
          height: 100.0,
          color: AxiomColors.hairline,
        ),
        const SizedBox(width: 24.0),
        // Column 2 (asymmetric, larger size for upload metric)
        Expanded(
          flex: 6,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'FINAL UPLOAD SPEED',
                style: AxiomTypography.label.copyWith(
                  fontSize: 10.0,
                  color: AxiomColors.editorialGrayLight,
                ),
              ),
              const SizedBox(height: 6.0),
              Text(
                uploadStr,
                style: AxiomTypography.secondaryMetric,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildGridItem(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AxiomTypography.label.copyWith(
            fontSize: 10.0,
            color: AxiomColors.editorialGrayLight,
          ),
        ),
        const SizedBox(height: 4.0),
        Text(
          value,
          style: AxiomTypography.subHeading.copyWith(
            fontSize: 20.0,
            fontWeight: FontWeight.bold,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
  }

  Widget _buildActionButton({
    required String label,
    required VoidCallback onTap,
    bool isWarning = false,
  }) {
    return InkWell(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 18.0),
        decoration: BoxDecoration(
          color: isWarning ? AxiomColors.accentWarning : AxiomColors.ink,
        ),
        child: Center(
          child: Text(
            label,
            style: AxiomTypography.subHeading.copyWith(
              color: AxiomColors.background,
              fontWeight: FontWeight.w900,
              fontSize: 13.0,
              letterSpacing: 1.0,
            ),
          ),
        ),
      ),
    );
  }

  String _getPhaseName(SpeedTestPhase phase) {
    switch (phase) {
      case SpeedTestPhase.ping:
        return 'MENGUKUR LATENSI & JITTER (10 TAHAP)...';
      case SpeedTestPhase.download:
        return 'MENGUNDUH PAYLOAD DUMMY...';
      case SpeedTestPhase.upload:
        return 'MENGUNGGAH PAYLOAD DUMMY...';
      case SpeedTestPhase.completed:
        return 'PENGUJIAN SELESAI';
      case SpeedTestPhase.error:
        return 'PENGUJIAN GAGAL';
      default:
        return '';
    }
  }
}
