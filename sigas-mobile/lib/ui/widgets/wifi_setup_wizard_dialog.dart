import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../constants/app_colors.dart';
import '../../services/language_service.dart';

/// Wizard Interaktif Konfigurasi Wi-Fi Perangkat Fisik SIGAS (Mode AP SIGAS-Setup / 192.168.4.1)
class WifiSetupWizardDialog extends StatefulWidget {
  const WifiSetupWizardDialog({super.key});

  /// Tampilkan modal wizard; mengembalikan `true` jika pengguna menekan "Lanjut Hubungkan Alat".
  static Future<bool?> show(BuildContext context) {
    return showDialog<bool>(
      context: context,
      builder: (ctx) => const WifiSetupWizardDialog(),
    );
  }

  @override
  State<WifiSetupWizardDialog> createState() => _WifiSetupWizardDialogState();
}

class _WifiSetupWizardDialogState extends State<WifiSetupWizardDialog> {
  int _step = 0;
  static const int _totalSteps = 4;

  void _copyText(String label, String value) {
    final lang = LanguageService.instance;
    Clipboard.setData(ClipboardData(text: value));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          lang.t('$label "$value" disalin.', '$label "$value" copied.'),
        ),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  Future<void> _openPortalUrl() async {
    final lang = LanguageService.instance;
    final uri = Uri.parse('http://192.168.4.1');
    try {
      final launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
      if (!launched && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              lang.t(
                'Buka Chrome/Safari lalu ketik http://192.168.4.1 setelah terhubung ke SIGAS-Setup.',
                'Open your browser and go to http://192.168.4.1 after joining SIGAS-Setup.',
              ),
            ),
          ),
        );
      }
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            lang.t(
              'Buka Chrome/Safari lalu ketik alamat: 192.168.4.1',
              'Open your browser and navigate to: 192.168.4.1',
            ),
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final lang = LanguageService.instance;

    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      insetPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 24),
      titlePadding: const EdgeInsets.fromLTRB(20, 18, 12, 8),
      contentPadding: const EdgeInsets.fromLTRB(20, 6, 20, 14),
      actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
      title: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.primaryLight,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(Icons.wifi_rounded, color: AppColors.primaryDark, size: 20),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  lang.t('Setup Wi-Fi Unit SIGAS', 'SIGAS Unit Wi-Fi Setup'),
                  style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
                ),
                Text(
                  lang.t(
                    'Langkah ${_step + 1} dari $_totalSteps',
                    'Step ${_step + 1} of $_totalSteps',
                  ),
                  style: const TextStyle(
                    fontSize: 11.5,
                    color: AppColors.textMuted,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: lang.t('Tutup', 'Close'),
            onPressed: () => Navigator.pop(context, false),
            icon: const Icon(Icons.close_rounded, color: AppColors.textMuted, size: 20),
          ),
        ],
      ),
      content: SizedBox(
        width: double.maxFinite,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Indikator progres 4 langkah yang ringkas dan dapat diketuk
              Row(
                children: List.generate(_totalSteps, (index) {
                  final isActive = index <= _step;
                  return Expanded(
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => setState(() => _step = index),
                      child: Padding(
                        padding: EdgeInsets.only(right: index < _totalSteps - 1 ? 6 : 0, top: 4, bottom: 4),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          height: 6,
                          decoration: BoxDecoration(
                            color: isActive ? AppColors.primary : AppColors.border,
                            borderRadius: BorderRadius.circular(99),
                          ),
                        ),
                      ),
                    ),
                  );
                }),
              ),
              const SizedBox(height: 14),
              _buildStepBody(lang),
            ],
          ),
        ),
      ),
      actions: [
        if (_step > 0)
          TextButton(
            onPressed: () => setState(() => _step--),
            child: Text(lang.t('Sebelumnya', 'Back')),
          )
        else
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(lang.t('Tutup', 'Close'), style: const TextStyle(color: AppColors.textMuted)),
          ),
        ElevatedButton.icon(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
            elevation: 0,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
          onPressed: () {
            if (_step < _totalSteps - 1) {
              setState(() => _step++);
            } else {
              Navigator.pop(context, true);
            }
          },
          icon: Icon(
            _step < _totalSteps - 1 ? Icons.arrow_forward_rounded : Icons.qr_code_scanner_rounded,
            size: 17,
          ),
          label: Text(
            _step < _totalSteps - 1
                ? lang.t('Lanjut', 'Next')
                : lang.t('Lanjut Hubungkan Alat', 'Proceed to Pair'),
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
        ),
      ],
    );
  }

  Widget _buildStepBody(LanguageService lang) {
    switch (_step) {
      case 0:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              lang.t('Aktifkan Mode Setup di Unit SIGAS', 'Activate Setup Mode on SIGAS Unit'),
              style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w800, color: AppColors.textPrimary),
            ),
            const SizedBox(height: 12),
            _buildStepItem(
              icon: Icons.power_rounded,
              title: lang.t('Nyalakan Unit', 'Power On Unit'),
              subtitle: lang.t(
                'Pastikan adaptor daya alat SIGAS terhubung ke stopkontak.',
                'Make sure the SIGAS power adapter is plugged in and turned on.',
              ),
            ),
            const SizedBox(height: 10),
            _buildStepItem(
              icon: Icons.touch_app_rounded,
              title: lang.t('Tahan Tombol Setup (> 8 Detik)', 'Hold Setup Button (> 8 Seconds)'),
              subtitle: lang.t(
                'Tekan & tahan tombol pada bodi unit hingga terdengar bunyi bip dan layar OLED menampilkan "Browser: 192.168.4.1".',
                'Press & hold the hardware button until it beeps and the OLED screen shows "Browser: 192.168.4.1".',
              ),
            ),
            const SizedBox(height: 12),
            _buildSubtleNote(
              icon: Icons.info_outline_rounded,
              text: lang.t(
                'Langkah ini hanya perlu dilakukan saat pemasangan awal atau ketika mengganti jaringan Wi-Fi dapur.',
                'You only need to do this once during initial installation or when changing your kitchen Wi-Fi.',
              ),
            ),
          ],
        );

      case 1:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              lang.t('Sambungkan HP ke Hotspot Alat', 'Connect Phone to Unit Hotspot'),
              style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w800, color: AppColors.textPrimary),
            ),
            const SizedBox(height: 6),
            Text(
              lang.t(
                'Buka Pengaturan Wi-Fi di HP Anda, lalu hubungkan ke hotspot sementara yang dipancarkan oleh unit SIGAS:',
                'Open Wi-Fi Settings on your phone and connect to the temporary hotspot broadcast by your SIGAS unit:',
              ),
              style: const TextStyle(fontSize: 12.5, color: AppColors.textSecondary, height: 1.45),
            ),
            const SizedBox(height: 12),
            Container(
              decoration: BoxDecoration(
                color: AppColors.surfaceSubtle,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                children: [
                  _buildCredentialRow(
                    label: lang.t('Nama Wi-Fi (SSID)', 'Wi-Fi Name (SSID)'),
                    value: 'SIGAS-Setup',
                  ),
                  const Divider(height: 1, color: AppColors.border),
                  _buildCredentialRow(
                    label: lang.t('Kata Sandi', 'Password'),
                    value: 'sigas123',
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            _buildSubtleNote(
              icon: Icons.signal_wifi_statusbar_connected_no_internet_4_rounded,
              color: AppColors.warningDark,
              bgColor: AppColors.warningLight,
              borderColor: AppColors.warning.withValues(alpha: 0.35),
              text: lang.t(
                'Jika muncul notifikasi "Tidak ada koneksi internet", pilih "Tetap terhubung" dan matikan data seluler sementara.',
                'If prompted "No internet access", tap "Keep connection" and briefly pause mobile data.',
              ),
            ),
          ],
        );

      case 2:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              lang.t('Masukkan Wi-Fi Toko / Dapur', 'Enter Your Shop / Kitchen Wi-Fi'),
              style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w800, color: AppColors.textPrimary),
            ),
            const SizedBox(height: 10),
            _buildNumberedLine(
              1,
              lang.t(
                'Buka alamat portal konfigurasi di browser HP Anda.',
                'Open the configuration portal in your phone browser.',
              ),
            ),
            const SizedBox(height: 6),
            _buildNumberedLine(
              2,
              lang.t(
                'Pilih atau ketik nama & kata sandi Wi-Fi warung/dapur Anda.',
                'Select or enter your shop/kitchen Wi-Fi name and password.',
              ),
            ),
            const SizedBox(height: 6),
            _buildNumberedLine(
              3,
              lang.t(
                'Pastikan ID unit sudah sesuai, lalu tekan Simpan.',
                'Confirm the unit ID matches your device, then tap Save.',
              ),
            ),
            const SizedBox(height: 12),
            Container(
              decoration: BoxDecoration(
                color: AppColors.surfaceSubtle,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.border),
              ),
              child: _buildCredentialRow(
                label: lang.t('Alamat Portal', 'Portal Address'),
                value: '192.168.4.1',
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.primaryDark,
                  side: BorderSide(color: AppColors.primary.withValues(alpha: 0.45)),
                  padding: const EdgeInsets.symmetric(vertical: 11),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: _openPortalUrl,
                icon: const Icon(Icons.open_in_browser_rounded, size: 18),
                label: Text(
                  lang.t('Buka http://192.168.4.1 di Browser', 'Open http://192.168.4.1 in Browser'),
                  style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700),
                ),
              ),
            ),
          ],
        );

      default:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              lang.t('Tunggu Online & Hubungkan Alat', 'Wait Until Online & Pair Unit'),
              style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w800, color: AppColors.textPrimary),
            ),
            const SizedBox(height: 6),
            Text(
              lang.t(
                'Setelah disimpan, unit SIGAS akan restart otomatis (~10–15 detik) hingga layar OLED menampilkan status ONLINE.',
                'After saving, your SIGAS unit restarts automatically (~10–15s) until the OLED screen shows ONLINE.',
              ),
              style: const TextStyle(fontSize: 12.5, color: AppColors.textSecondary, height: 1.45),
            ),
            const SizedBox(height: 12),
            _buildStepItem(
              icon: Icons.wifi_find_rounded,
              title: lang.t('Kembalikan Koneksi Internet HP', 'Restore Phone Internet Connection'),
              subtitle: lang.t(
                'Sambungkan kembali HP Anda ke Wi-Fi toko atau aktifkan data seluler.',
                'Reconnect your phone to regular Wi-Fi or re-enable mobile data.',
              ),
            ),
            const SizedBox(height: 10),
            _buildStepItem(
              icon: Icons.qr_code_2_rounded,
              title: lang.t('Pindai QR / Masukkan ID & PIN Alat', 'Scan QR or Enter Unit ID & PIN'),
              subtitle: lang.t(
                'Gunakan ID unit dan PIN 6 digit permanen yang tertera pada stiker bodi unit.',
                'Use the Unit ID and permanent 6-digit PIN printed on the unit sticker.',
              ),
            ),
          ],
        );
    }
  }

  Widget _buildStepItem({
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return Container(
      padding: const EdgeInsets.all(11),
      decoration: BoxDecoration(
        color: AppColors.surfaceSubtle,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(7),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(9),
              border: Border.all(color: AppColors.border),
            ),
            child: Icon(icon, size: 17, color: AppColors.primaryDark),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: const TextStyle(fontSize: 11.5, color: AppColors.textSecondary, height: 1.4),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNumberedLine(int number, String text) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 20,
          height: 20,
          margin: const EdgeInsets.only(top: 1),
          decoration: BoxDecoration(
            color: AppColors.primaryLight,
            borderRadius: BorderRadius.circular(6),
          ),
          child: Center(
            child: Text(
              '$number',
              style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: AppColors.primaryDark),
            ),
          ),
        ),
        const SizedBox(width: 9),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(fontSize: 12.5, color: AppColors.textSecondary, height: 1.4),
          ),
        ),
      ],
    );
  }

  Widget _buildSubtleNote({
    required IconData icon,
    required String text,
    Color color = AppColors.textSecondary,
    Color bgColor = AppColors.surfaceSubtle,
    Color borderColor = AppColors.border,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 9),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: borderColor),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 15, color: color),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: TextStyle(fontSize: 11.5, color: color, height: 1.4),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCredentialRow({required String label, required String value}) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(fontSize: 10.5, color: AppColors.textMuted, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 1),
                Text(
                  value,
                  style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800, color: AppColors.textPrimary),
                ),
              ],
            ),
          ),
          IconButton(
            visualDensity: VisualDensity.compact,
            tooltip: value,
            onPressed: () => _copyText(label, value),
            icon: const Icon(Icons.copy_rounded, size: 17, color: AppColors.primaryDark),
          ),
        ],
      ),
    );
  }
}
