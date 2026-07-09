import 'package:flutter/material.dart';
import '../theme/colors.dart';
import '../theme/typography.dart';
import '../widgets/axiom_hairline.dart';
import '../widgets/netx_background.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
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
                        '04 / ABOUT & CREDITS',
                        style: AxiomTypography.indexIndicator.copyWith(
                          fontSize: 16.0,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8.0),
                      Text(
                        'INFORMASI DETIL APLIKASI',
                        style: AxiomTypography.metadata.copyWith(
                          color: AxiomColors.editorialGrayLight,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Information Block
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 32.0),
                sliver: SliverToBoxAdapter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'NetX',
                        style: AxiomTypography.heroMetric.copyWith(
                          fontSize: 36.0,
                          letterSpacing: -1.0,
                        ),
                      ),
                      const SizedBox(height: 8.0),
                      Text(
                        'VERSI 1.0.0 (Next Update : Coming Soon)',
                        style: AxiomTypography.label.copyWith(
                          color: AxiomColors.editorialGrayLight,
                        ),
                      ),
                      const SizedBox(height: 24.0),
                      Text(
                        'NetX merupakan aplikasi utilitas pemantauan jaringan yang dibangun menggunakan Flutter. Mengusung konsep Swiss Editorial Standard, kami memperlakukan data teknis sebagai bagian integral dari estetika visual.',
                        style: AxiomTypography.body,
                      ),
                      const AxiomHairline(topMargin: 30.0, bottomMargin: 30.0),

                      Text(
                        'KREDIT PENGEMBANGAN',
                        style: AxiomTypography.subHeading.copyWith(
                          fontWeight: FontWeight.bold,
                          fontSize: 14.0,
                        ),
                      ),
                      const SizedBox(height: 8.0),
                      Text(
                        'Aplikasi ini disusun oleh kelompok 1 pada mata kuliah Desain Manajemen Jaringan jurusan Teknik Informatika Universitas Muhammadiyah Surabaya\n\n1. Renaldy antonio (20241337054)\n2. Abdullah Khoirul Anam (20241337002)\n3. Fawaz Al Fajr (20241337008)\n4. Hersanda Muhammad Alfarizi (20241337031)',
                        style: AxiomTypography.body,
                      ),
                    ],
                  ),
                ),
              ),

              const SliverPadding(padding: EdgeInsets.only(bottom: 80.0)),
            ],
          ),
        ),
      ),
    );
  }
}