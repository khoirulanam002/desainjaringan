import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:permission_handler/permission_handler.dart';
import '../../domain/models/network_info_model.dart';
import '../providers/network_info_provider.dart';
import '../theme/colors.dart';
import '../theme/typography.dart';
import '../widgets/axiom_hairline.dart';
import '../widgets/netx_background.dart';
import 'about_screen.dart';
import 'app_simulator_screen.dart';
import 'device_scanner_screen.dart';
import 'speed_test_screen.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  @override
  void initState() {
    super.initState();
    // Prompt permission check after the first frame is rendered
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkPermissionOnStart();
    });
  }

  Future<void> _checkPermissionOnStart() async {
    final status = await Permission.location.status;
    if (status.isDenied) {
      if (mounted) {
        final proceed = await showDialog<bool>(
          context: context,
          barrierDismissible: false,
          builder: (context) => _buildPermissionRationaleDialog(context),
        );
        if (proceed == true) {
          final result = await Permission.location.request();
          if (result.isGranted && mounted) {
            // Refresh info to read SSID immediately
            ref.read(networkInfoProvider.notifier).refresh();
          }
        }
      }
    }
  }

  Widget _buildPermissionRationaleDialog(BuildContext context) {
    return AlertDialog(
      backgroundColor: AxiomColors.background,
      surfaceTintColor: Colors.transparent,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
      title: Text(
        'IZIN LOKASI DIPERLUKAN',
        style: AxiomTypography.subHeading.copyWith(fontWeight: FontWeight.bold),
      ),
      content: Text(
        'Aplikasi NetX memerlukan Izin Lokasi aktif untuk dapat mengidentifikasi nama jaringan Wi-Fi (SSID) tempat Anda terhubung. Izin ini tidak digunakan untuk melacak koordinat fisik Anda.',
        style: AxiomTypography.body,
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(
            'IZINKAN',
            style: AxiomTypography.label.copyWith(color: AxiomColors.ink),
          ),
        ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(
            'NANTI SAJA',
            style: AxiomTypography.label.copyWith(color: AxiomColors.editorialGrayLight),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final networkInfoAsync = ref.watch(networkInfoProvider);

    return Scaffold(
      backgroundColor: AxiomColors.background,
      body: NetXBackground(
        child: SafeArea(
          child: RefreshIndicator(
            color: AxiomColors.ink,
            backgroundColor: AxiomColors.background,
            onRefresh: () => ref.read(networkInfoProvider.notifier).refresh(),
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                // Header title
                SliverPadding(
                  padding: const EdgeInsets.only(left: 24.0, right: 24.0, top: 40.0, bottom: 20.0),
                  sliver: SliverToBoxAdapter(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'NetX',
                          style: AxiomTypography.sectionHeading.copyWith(
                            fontSize: 16.0,
                            letterSpacing: 2.0,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        const SizedBox(height: 4.0),
                        Text(
                          'Network Intelligence, Refined.',
                          style: AxiomTypography.metadata.copyWith(
                            color: AxiomColors.editorialGrayLight,
                          ),
                        ),
                        const AxiomHairline(topMargin: 20.0, bottomMargin: 20.0),
                      ],
                    ),
                  ),
                ),

                // Network Info Hero section
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 24.0),
                  sliver: SliverToBoxAdapter(
                    child: networkInfoAsync.when(
                      data: (info) => _buildHeroInfo(context, info),
                      loading: () => _buildHeroLoading(),
                      error: (err, stack) => _buildHeroError(context, err.toString()),
                    ),
                  ),
                ),

                const SliverPadding(
                  padding: EdgeInsets.symmetric(horizontal: 24.0),
                  sliver: SliverToBoxAdapter(
                    child: AxiomHairline(topMargin: 40.0, bottomMargin: 24.0),
                  ),
                ),

                // Numbered Menu Section
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 24.0),
                  sliver: SliverList(
                    delegate: SliverChildListDelegate([
                      _buildMenuItem(
                        context: context,
                        index: '01',
                        title: 'SPEED TEST',
                        subtitle: 'Uji latensi, jitter, unduhan & unggahan',
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute(builder: (_) => const SpeedTestScreen()),
                        ),
                      ),
                      _buildMenuItem(
                        context: context,
                        index: '02',
                        title: 'DEVICE SCANNER',
                        subtitle: 'Deteksi perangkat aktif di jaringan lokal',
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute(builder: (_) => const DeviceScannerScreen()),
                        ),
                      ),
                      _buildMenuItem(
                        context: context,
                        index: '03',
                        title: 'APP SIMULATOR',
                        subtitle: 'Simulasi kelayakan koneksi untuk kebutuhan aplikasi populer',
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute(builder: (_) => const AppSimulatorScreen()),
                        ),
                      ),
                      _buildMenuItem(
                        context: context,
                        index: '04',
                        title: 'SETTINGS & ABOUT',
                        subtitle: 'Tentang aplikasi dan informasi lisensi',
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute(builder: (_) => const AboutScreen()),
                        ),
                      ),
                      const SizedBox(height: 60.0), // Large whitespace bottom
                    ]),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeroInfo(BuildContext context, NetworkInfoModel info) {
    final bool isOnline = info.connectionType != ConnectionType.none;
    final String statusText = isOnline
        ? (info.connectionType == ConnectionType.wifi ? 'WI-FI CONNECTED' : 'CELLULAR ACTIVE')
        : 'OFFLINE STATE';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              width: 8.0,
              height: 8.0,
              decoration: BoxDecoration(
                color: isOnline ? AxiomColors.accentPositive : AxiomColors.accentWarning,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 8.0),
            Expanded(
              child: Text(
                statusText,
                style: AxiomTypography.subHeading.copyWith(
                  fontWeight: FontWeight.w900,
                  fontSize: 13.0,
                  color: isOnline ? AxiomColors.accentPositive : AxiomColors.accentWarning,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12.0),
        
        // Large hero SSID or Offline text
        Text(
          isOnline ? (info.ssid ?? 'TERHUBUNG') : 'TIDAK ADA KONEKSI',
          style: AxiomTypography.heroMetric.copyWith(
            fontSize: 40.0, // Adjusted slightly to fit small screens better
            letterSpacing: -2.0,
            height: 1.0,
          ),
        ),
        const SizedBox(height: 32.0),

        // Asymmetrical Detail Grid
        if (isOnline)
          Table(
            columnWidths: const {
              0: FlexColumnWidth(1.2),
              1: FlexColumnWidth(2.0),
            },
            children: [
              _buildInfoRow('IP PUBLIK', info.publicIp ?? 'Sedang memuat...'),
              _buildInfoRow('IP LOKAL', info.localIp ?? '—'),
              _buildInfoRow('SUBNET MASK', info.subnetMask ?? '—'),
              _buildInfoRow('GATEWAY ROUTER', info.gateway ?? '—'),
            ],
          ),
      ],
    );
  }

  Widget _buildHeroLoading() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const SizedBox(
              width: 8.0,
              height: 8.0,
              child: CircularProgressIndicator(
                strokeWidth: 1.5,
                color: AxiomColors.ink,
              ),
            ),
            const SizedBox(width: 12.0),
            Text(
              'MEMBACA JARINGAN...',
              style: AxiomTypography.label.copyWith(color: AxiomColors.editorialGrayMedium),
            ),
          ],
        ),
        const SizedBox(height: 16.0),
        Container(
          height: 48.0,
          width: 250.0,
          color: AxiomColors.hairline.withValues(alpha: 0.3),
        ),
        const SizedBox(height: 32.0),
        Column(
          children: List.generate(4, (index) => Padding(
            padding: const EdgeInsets.symmetric(vertical: 8.0),
            child: Row(
              children: [
                Container(width: 80.0, height: 12.0, color: AxiomColors.hairline.withValues(alpha: 0.3)),
                const SizedBox(width: 24.0),
                Container(width: 150.0, height: 12.0, color: AxiomColors.hairline.withValues(alpha: 0.3)),
              ],
            ),
          )),
        ),
      ],
    );
  }

  Widget _buildHeroError(BuildContext context, String error) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'ERROR DETECTED',
          style: AxiomTypography.subHeading.copyWith(
            color: AxiomColors.accentWarning,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12.0),
        Text(
          'Gagal mendiagnosa detail jaringan.',
          style: AxiomTypography.body,
        ),
        const SizedBox(height: 8.0),
        Text(
          error,
          style: AxiomTypography.metadata.copyWith(color: AxiomColors.accentWarning),
        ),
        const SizedBox(height: 16.0),
        GestureDetector(
          onTap: () => ref.read(networkInfoProvider.notifier).refresh(),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 16.0),
            decoration: BoxDecoration(
              border: Border.all(color: AxiomColors.ink, width: 1.0),
            ),
            child: Text(
              'COBA LAGI',
              style: AxiomTypography.label.copyWith(color: AxiomColors.ink),
            ),
          ),
        ),
      ],
    );
  }

  TableRow _buildInfoRow(String label, String value) {
    return TableRow(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 6.0),
          child: Text(
            label,
            style: AxiomTypography.label.copyWith(
              color: AxiomColors.editorialGrayLight,
              fontSize: 10.0,
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 6.0),
          child: Text(
            value,
            style: AxiomTypography.bodyBold.copyWith(
              fontSize: 13.0,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildMenuItem({
    required BuildContext context,
    required String index,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 20.0),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  index,
                  style: AxiomTypography.indexIndicator,
                ),
                const SizedBox(width: 24.0),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: AxiomTypography.subHeading.copyWith(
                          fontWeight: FontWeight.w900,
                          letterSpacing: 0.5,
                        ),
                      ),
                      const SizedBox(height: 4.0),
                      Text(
                        subtitle,
                        style: AxiomTypography.body.copyWith(
                          fontSize: 12.0,
                          color: AxiomColors.editorialGrayLight,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(
                  Icons.arrow_forward_ios,
                  size: 14.0,
                  color: AxiomColors.ink,
                ),
              ],
            ),
          ),
          Container(
            height: 1.0,
            color: AxiomColors.hairline,
          ),
        ],
      ),
    );
  }
}
