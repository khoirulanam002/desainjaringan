import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/models/app_requirement_model.dart';
import '../providers/app_simulator_provider.dart';
import '../providers/speed_test_provider.dart';
import '../theme/colors.dart';
import '../theme/typography.dart';
import '../widgets/axiom_hairline.dart';
import '../widgets/netx_background.dart';
import 'speed_test_screen.dart';

class AppSimulatorScreen extends ConsumerWidget {
  const AppSimulatorScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final speedResult = ref.watch(lastSpeedTestResultProvider);
    final results = ref.watch(appSimulatorProvider);

    return Scaffold(
      backgroundColor: AxiomColors.background,
      body: NetXBackground(
        child: SafeArea(
          child: CustomScrollView(
            slivers: [
              // Header back button
              SliverPadding(
                padding: const EdgeInsets.only(left: 24.0, right: 24.0, top: 40.0, bottom: 10.0),
                sliver: SliverToBoxAdapter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      GestureDetector(
                        onTap: () => Navigator.of(context).pop(),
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

              // Screen Title
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 24.0),
                sliver: SliverToBoxAdapter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '03 / APP SIMULATOR',
                        style: AxiomTypography.indexIndicator.copyWith(
                          fontSize: 16.0,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8.0),
                      Text(
                        'KELAYAKAN KONEKSI UNTUK APLIKASI POPULER',
                        style: AxiomTypography.metadata.copyWith(
                          color: AxiomColors.editorialGrayLight,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              if (speedResult == null)
                // Empty State (No speed test executed yet)
                SliverPadding(
                  padding: const EdgeInsets.all(24.0),
                  sliver: SliverToBoxAdapter(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 40.0),
                        Text(
                          'DATA SPEED TEST TIDAK DITEMUKAN',
                          style: AxiomTypography.subHeading.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 12.0),
                        Text(
                          'Aplikasi membutuhkan data hasil pengujian kecepatan internet terakhir Anda untuk mensimulasikan kelayakan bandwidth.',
                          style: AxiomTypography.body,
                        ),
                        const SizedBox(height: 24.0),
                        InkWell(
                          onTap: () {
                            // Open Speed Test screen
                            Navigator.of(context).pushReplacement(
                              MaterialPageRoute(builder: (_) => const SpeedTestScreen()),
                            );
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 18.0),
                            color: AxiomColors.ink,
                            child: Center(
                              child: Text(
                                'JALANKAN SPEED TEST SEKARANG',
                                style: AxiomTypography.subHeading.copyWith(
                                  color: AxiomColors.background,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13.0,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              else ...[
                // Metadata header (speed result details & timestamp status)
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 24.0),
                  sliver: SliverToBoxAdapter(
                    child: _buildHeaderSummary(speedResult),
                  ),
                ),

                // Divider
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 24.0),
                  sliver: SliverToBoxAdapter(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'SIMULASI APLIKASI',
                          style: AxiomTypography.label.copyWith(
                            fontSize: 10.0,
                            color: AxiomColors.editorialGrayLight,
                          ),
                        ),
                        const SizedBox(height: 8.0),
                        Container(height: 1.0, color: AxiomColors.ink),
                      ],
                    ),
                  ),
                ),

                // Asymmetric App list rows (§5.4)
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 24.0),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        final item = results[index];
                        final verdictColor = _getVerdictColor(item.verdict);
                        final verdictLabel = _getVerdictLabel(item.verdict);

                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 24.0),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // Sparingly used status line indicator
                                  Container(
                                    width: 3.0,
                                    height: 48.0,
                                    color: verdictColor,
                                  ),
                                  const SizedBox(width: 16.0),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                          children: [
                                            Text(
                                              item.requirement.appName.toUpperCase(),
                                              style: AxiomTypography.subHeading.copyWith(
                                                fontWeight: FontWeight.w900,
                                                fontSize: 14.0,
                                              ),
                                            ),
                                            Text(
                                              verdictLabel,
                                              style: AxiomTypography.label.copyWith(
                                                color: verdictColor,
                                                fontSize: 10.0,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 2.0),
                                        Text(
                                          item.requirement.category.toUpperCase(),
                                          style: AxiomTypography.metadata.copyWith(
                                            color: AxiomColors.editorialGrayLight,
                                            fontSize: 9.0,
                                          ),
                                        ),
                                        const SizedBox(height: 8.0),
                                        Text(
                                          item.rationale,
                                          style: AxiomTypography.body.copyWith(
                                            fontSize: 12.0,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              height: 1.0,
                              color: AxiomColors.hairline,
                            ),
                          ],
                        );
                      },
                      childCount: results.length,
                    ),
                  ),
                ),

                const SliverPadding(padding: EdgeInsets.only(bottom: 80.0)),
              ]
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeaderSummary(speedResult) {
    final diff = DateTime.now().difference(speedResult.timestamp);
    final isStale = diff.inMinutes > 60; // 1 hour threshold as per §2.4

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Table(
          columnWidths: const {
            0: FlexColumnWidth(1.0),
            1: FlexColumnWidth(1.0),
            2: FlexColumnWidth(1.0),
          },
          children: [
            TableRow(
              children: [
                _buildSummaryField('DOWNLOAD', '${speedResult.downloadMbps.toStringAsFixed(1)} Mbps'),
                _buildSummaryField('UPLOAD', '${speedResult.uploadMbps.toStringAsFixed(1)} Mbps'),
                _buildSummaryField('PING', '${speedResult.pingMs.toStringAsFixed(0)} ms'),
              ],
            )
          ],
        ),
        const SizedBox(height: 20.0),
        
        // Stale data warnings
        if (isStale)
          Row(
            children: [
              const Icon(Icons.warning_amber_rounded, size: 14.0, color: AxiomColors.accentWarning),
              const SizedBox(width: 6.0),
              Expanded(
                child: Text(
                  'Hasil uji kecepatan internet ini berusia lebih dari 1 jam dan mungkin sudah tidak akurat.',
                  style: AxiomTypography.metadata.copyWith(
                    color: AxiomColors.accentWarning,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          )
        else
          Text(
            'Diuji pada ${speedResult.timestamp.hour.toString().padLeft(2, '0')}.${speedResult.timestamp.minute.toString().padLeft(2, '0')} (${diff.inMinutes} menit yang lalu)',
            style: AxiomTypography.metadata.copyWith(color: AxiomColors.editorialGrayLight),
          ),
      ],
    );
  }

  Widget _buildSummaryField(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AxiomTypography.label.copyWith(
            fontSize: 9.0,
            color: AxiomColors.editorialGrayLight,
          ),
        ),
        const SizedBox(height: 2.0),
        Text(
          value,
          style: AxiomTypography.subHeading.copyWith(
            fontSize: 16.0,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Color _getVerdictColor(RequirementVerdict verdict) {
    switch (verdict) {
      case RequirementVerdict.layak:
        return AxiomColors.accentPositive;
      case RequirementVerdict.marginal:
        return AxiomColors.ink;
      case RequirementVerdict.tidakLayak:
        return AxiomColors.accentWarning;
    }
  }

  String _getVerdictLabel(RequirementVerdict verdict) {
    switch (verdict) {
      case RequirementVerdict.layak:
        return 'LAYAK';
      case RequirementVerdict.marginal:
        return 'MARGINAL';
      case RequirementVerdict.tidakLayak:
        return 'TIDAK LAYAK';
    }
  }
}
