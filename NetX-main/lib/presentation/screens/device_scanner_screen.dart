import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/models/network_info_model.dart';
import '../providers/device_scanner_provider.dart';
import '../providers/network_info_provider.dart';
import '../theme/colors.dart';
import '../theme/typography.dart';
import '../widgets/axiom_hairline.dart';
import '../widgets/netx_background.dart';
import 'package:permission_handler/permission_handler.dart';

class DeviceScannerScreen extends ConsumerStatefulWidget {
  const DeviceScannerScreen({super.key});

  @override
  ConsumerState<DeviceScannerScreen> createState() => _DeviceScannerScreenState();
}

class _DeviceScannerScreenState extends ConsumerState<DeviceScannerScreen> with SingleTickerProviderStateMixin {
  late AnimationController _animController;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 1),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final networkInfoAsync = ref.watch(networkInfoProvider);
    final scanState = ref.watch(deviceScannerProvider);
    final notifier = ref.read(deviceScannerProvider.notifier);

    return Scaffold(
      backgroundColor: AxiomColors.background,
      body: NetXBackground(
        child: SafeArea(
          child: networkInfoAsync.when(
            data: (info) {
              final isWifi = info.connectionType == ConnectionType.wifi;
              final localIp = info.localIp;
  
              return CustomScrollView(
                slivers: [
                  // Header back navigation
                  SliverPadding(
                    padding: const EdgeInsets.only(left: 24.0, right: 24.0, top: 40.0, bottom: 10.0),
                    sliver: SliverToBoxAdapter(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          GestureDetector(
                            onTap: () {
                              if (scanState.isScanning) {
                                notifier.stopScan();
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
  
                  // Title
                  SliverPadding(
                    padding: const EdgeInsets.symmetric(horizontal: 24.0),
                    sliver: SliverToBoxAdapter(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '02 / DEVICE SCANNER',
                            style: AxiomTypography.indexIndicator.copyWith(
                              fontSize: 16.0,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 8.0),
                          Text(
                            'MEMINDAI IP PADA SUB-JARINGAN LOKAL',
                            style: AxiomTypography.metadata.copyWith(
                              color: AxiomColors.editorialGrayLight,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
  
                  // Validation or scanning control block
                  if (!isWifi || localIp == null)
                    SliverPadding(
                      padding: const EdgeInsets.all(24.0),
                      sliver: SliverToBoxAdapter(
                        child: _buildWarningBlock(
                          'PINDAL LOKAL DINONAKTIFKAN',
                          'Fitur ini hanya dapat digunakan jika perangkat Anda terhubung ke jaringan Wi-Fi lokal.',
                        ),
                      ),
                    )
                  else ...[
                    // Control panel / Scan status
                    SliverPadding(
                      padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 24.0),
                      sliver: SliverToBoxAdapter(
                        child: _buildControlPanel(localIp, scanState, notifier),
                      ),
                    ),
  
                    // Results Header
                    if (scanState.devices.isNotEmpty || scanState.isScanning)
                      SliverPadding(
                        padding: const EdgeInsets.symmetric(horizontal: 24.0),
                        sliver: SliverToBoxAdapter(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'PERANGKAT TERDETEKSI (${scanState.devices.length})',
                                style: AxiomTypography.label.copyWith(
                                  fontSize: 10.0,
                                  color: AxiomColors.editorialGrayLight,
                                  letterSpacing: 1.0,
                                ),
                              ),
                              const SizedBox(height: 8.0),
                              Container(height: 1.0, color: AxiomColors.ink),
                            ],
                          ),
                        ),
                      ),
  
                    // Devices list rows (Progressive stream)
                    SliverPadding(
                      padding: const EdgeInsets.symmetric(horizontal: 24.0),
                      sliver: SliverList(
                        delegate: SliverChildBuilderDelegate(
                          (context, index) {
                            final device = scanState.devices[index];
                            final int displayNum = index + 1;
                            final String indexStr = displayNum < 10 ? '0$displayNum' : '$displayNum';
                            
                            // Visual representation of Host vs Client device name
                            final String displayName = device.isCurrentDevice
                                ? 'Perangkat Ini'
                                : (device.hostname != null ? device.hostname! : 'Perangkat Aktif');
  
                            return Column(
                              children: [
                                Padding(
                                  padding: const EdgeInsets.symmetric(vertical: 18.0),
                                  child: Row(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        indexStr,
                                        style: AxiomTypography.indexIndicator.copyWith(
                                          fontSize: 16.0,
                                          color: AxiomColors.editorialGrayLight,
                                        ),
                                      ),
                                      const SizedBox(width: 24.0),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              device.ipAddress,
                                              style: AxiomTypography.subHeading.copyWith(
                                                fontWeight: FontWeight.bold,
                                                letterSpacing: 0.5,
                                              ),
                                            ),
                                            const SizedBox(height: 2.0),
                                            Text(
                                              displayName,
                                              style: AxiomTypography.metadata.copyWith(
                                                color: device.isCurrentDevice
                                                    ? AxiomColors.accentPositive
                                                    : AxiomColors.editorialGrayLight,
                                                fontWeight: device.isCurrentDevice
                                                    ? FontWeight.bold
                                                    : FontWeight.normal,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      Text(
                                        device.isCurrentDevice ? 'HOST' : 'ACTIVE',
                                        style: AxiomTypography.metadata.copyWith(
                                          color: device.isCurrentDevice ? AxiomColors.accentPositive : AxiomColors.editorialGrayLight,
                                          fontWeight: FontWeight.bold,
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
                          childCount: scanState.devices.length,
                        ),
                      ),
                    ),
  
                    // Empty State inside scan results
                    if (!scanState.isScanning && scanState.devices.isEmpty && scanState.errorMessage == null)
                      SliverPadding(
                        padding: const EdgeInsets.symmetric(vertical: 60.0, horizontal: 24.0),
                        sliver: SliverToBoxAdapter(
                          child: Center(
                            child: Text(
                              'Belum ada pemindaian jaringan.',
                              style: AxiomTypography.body.copyWith(color: AxiomColors.editorialGrayLight),
                            ),
                          ),
                        ),
                      ),
  
                    // Error message output
                    if (scanState.errorMessage != null)
                      SliverPadding(
                        padding: const EdgeInsets.all(24.0),
                        sliver: SliverToBoxAdapter(
                          child: _buildWarningBlock('PEMINDAIAN GAGAL', scanState.errorMessage!),
                        ),
                      ),
  
                    const SliverPadding(padding: EdgeInsets.only(bottom: 80.0)),
                  ],
                ],
              );
            },
            loading: () => const Center(
              child: CircularProgressIndicator(color: AxiomColors.ink),
            ),
            error: (err, stack) => Center(
              child: Text('Terjadi kesalahan: $err'),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildControlPanel(String localIp, DeviceScannerState state, DeviceScannerNotifier notifier) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'LOCAL IP BASE',
          style: AxiomTypography.label.copyWith(
            fontSize: 10.0,
            color: AxiomColors.editorialGrayLight,
          ),
        ),
        Text(
          localIp,
          style: AxiomTypography.secondaryMetric,
        ),
        const SizedBox(height: 24.0),
        
        if (state.isScanning) ...[
          // Typographic Scanning Animation (§4.6)
          AnimatedBuilder(
            animation: _animController,
            builder: (context, child) {
              return Opacity(
                opacity: _animController.value,
                child: Text(
                  '● P E M I N D A I A N   A K T I F . . .',
                  style: AxiomTypography.label.copyWith(
                    color: AxiomColors.ink,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 16.0),
          _buildActionButton(
            label: 'HENTIKAN PEMINDAIAN',
            onTap: () => notifier.stopScan(),
            isWarning: true,
          ),
        ] else ...[
          _buildActionButton(
            label: state.devices.isNotEmpty ? 'PINDAI ULANG JARINGAN' : 'MULAI PINDAI JARINGAN',
            onTap: () => _handleLocationPermissionAndScan(localIp, notifier),
          ),
        ],
      ],
    );
  }

  /// Handles SSID location permission rationale flow before scan (fulfills §8.1)
  Future<void> _handleLocationPermissionAndScan(String localIp, DeviceScannerNotifier notifier) async {
    final status = await Permission.location.status;
    if (status.isDenied) {
      if (mounted) {
        final proceed = await showDialog<bool>(
          context: context,
          barrierDismissible: false,
          builder: (context) => _buildPermissionRationaleDialog(context),
        );
        if (proceed == true) {
          await Permission.location.request();
          notifier.startScan(localIp);
        }
      }
    } else {
      notifier.startScan(localIp);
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
        'Sistem operasi Android memerlukan Izin Lokasi aktif untuk dapat membaca nama jaringan Wi-Fi (SSID) Anda. Aplikasi NetX menjamin data lokasi Anda tidak akan dikirimkan ke server mana pun.',
        style: AxiomTypography.body,
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(
            'LANJUTKAN',
            style: AxiomTypography.label.copyWith(color: AxiomColors.ink),
          ),
        ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(
            'TIDAK, TERIMA KASIH',
            style: AxiomTypography.label.copyWith(color: AxiomColors.editorialGrayLight),
          ),
        ),
      ],
    );
  }

  Widget _buildWarningBlock(String title, String message) {
    return Container(
      padding: const EdgeInsets.all(20.0),
      decoration: BoxDecoration(
        border: Border.all(color: AxiomColors.accentWarning, width: 1.0),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: AxiomTypography.subHeading.copyWith(
              color: AxiomColors.accentWarning,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8.0),
          Text(
            message,
            style: AxiomTypography.body.copyWith(
              color: AxiomColors.editorialGray,
            ),
          ),
        ],
      ),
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
}
