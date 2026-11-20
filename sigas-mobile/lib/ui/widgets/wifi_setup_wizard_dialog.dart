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
          lang.t('$label "$value" disalin ke papan klip.', '$label "$value" copied to clipboard.'),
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
                'Gagal membuka browser otomatis. Buka manual http://192.168.4.1 setelah terhubung ke Wi-Fi SIGAS-Setup.',
                'Could not open browser automatically. Visit http://192.168.4.1 after joining SIGAS-Setup Wi-Fi.',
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
              'Buka browser Chrome/Safari lalu ketik alamat: 192.168.4.1',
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
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
      titlePadding: const EdgeInsets.fromLTRB(20, 18, 12, 8),
      contentPadding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
      actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
      title: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.primaryLight,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(Icons.wifi_tethering_rounded, color: AppColors.primaryDark, size: 20),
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
                    'Langkah ${_step + 1} dari $_totalSteps • 192.168.4.1',
                    'Step ${_step + 1} of $_totalSteps • 192.168.4.1',
                  ),
                  style: const TextStyle(
                    fontSize: 11,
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
              // Indikator progres langkah 1-4 (dapat ditekan untuk lompat langkah)
              Row(
                children: List.generate(_totalSteps, (index) {
                  final isCurrent = index == _step;
                  final isDone = index < _step;
                  return Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(right: index < _totalSteps - 1 ? 6 : 0),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(8),
                        onTap: () => setState(() => _step = index),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 6),
                          decoration: BoxDecoration(
                            color: isCurrent
                                ? AppColors.primary
                                : (isDone ? AppColors.primaryLight : AppColors.surfaceSubtle),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: isCurrent || isDone ? AppColors.primary : AppColors.border,
                            ),
                          ),
                          child: Center(
                            child: Text(
                              '${index + 1}',
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w800,
                                color: isCurrent
                                    ? Colors.white
                                    : (isDone ? AppColors.primaryDark : AppColors.textMuted),
                              ),
                            ),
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
            child: Text(lang.t('Tutup', 'Close')),
          ),
        ElevatedButton.icon(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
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
            _step < _totalSteps - 1 ? Icons.arrow_forward_rounded : Icons.check_circle_outline_rounded,
            size: 18,
          ),
          label: Text(
            _step < _totalSteps - 1
                ? lang.t('Lanjut', 'Next')
                : lang.t('Lanjut Hubungkan Alat', 'Proceed to Pair'),
            style: const TextStyle(fontWeight: FontWeight.w800),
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
              lang.t('1. Aktifkan Mode Setup di Unit SIGAS', '1. Activate Setup Mode on SIGAS Unit'),
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: AppColors.textPrimary),
            ),
            const SizedBox(height: 8),
            Text(
              lang.t(
                'Colokkan adaptor daya unit SIGAS, lalu tekan & tahan tombol fisik pada unit selama lebih dari 8 detik hingga terdengar bunyi bip dan layar OLED menampilkan "Browser: 192.168.4.1".',
                'Power on your SIGAS unit, then press & hold the physical button for over 8 seconds until it beeps and OLED shows "Browser: 192.168.4.1".',
              ),
              style: const TextStyle(fontSize: 12.5, color: AppColors.textSecondary, height: 1.45),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.accentLight,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.accent.withValues(alpha: 0.3)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.bolt_rounded, size: 16, color: AppColors.accentDark),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          lang.t('Opsi Cepat (Wi-Fi Bawaan Pabrik)', 'Quick Option (Factory Default Wi-Fi)'),
                          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: AppColors.accentDark),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    lang.t(
                      'Jika router / hotspot warung Anda memakai nama "sigasiot", unit SIGAS langsung terhubung otomatis tanpa masuk mode setup.',
                      'If your store router / hotspot uses SSID "sigasiot", SIGAS connects automatically without entering setup portal.',
                    ),
                    style: const TextStyle(fontSize: 11.5, color: AppColors.textSecondary, height: 1.4),
                  ),
                  const SizedBox(height: 8),
                  _buildCopyChipRow(lang.t('SSID Default', 'Default SSID'), 'sigasiot'),
                  const SizedBox(height: 6),
                  _buildCopyChipRow(lang.t('Sandi Default', 'Default Pass'), '12345678'),
                ],
              ),
            ),
          ],
        );

      case 1:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              lang.t('2. Sambungkan HP ke Wi-Fi "SIGAS-Setup"', '2. Connect Phone to "SIGAS-Setup" Wi-Fi'),
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: AppColors.textPrimary),
            ),
            const SizedBox(height: 8),
            Text(
              lang.t(
                'Buka Pengaturan Wi-Fi di HP Anda, cari hotspot yang dipancarkan oleh unit SIGAS lalu sambungkan menggunakan kredensial berikut:',
                'Open your phone Wi-Fi settings, find the hotspot broadcast by SIGAS hardware, and connect using:',
              ),
              style: const TextStyle(fontSize: 12.5, color: AppColors.textSecondary, height: 1.45),
            ),
            const SizedBox(height: 12),
            _buildCopyChipRow(lang.t('Nama Wi-Fi (SSID)', 'Wi-Fi SSID'), 'SIGAS-Setup'),
            const SizedBox(height: 8),
            _buildCopyChipRow(lang.t('Kata Sandi Wi-Fi', 'Wi-Fi Password'), 'sigas123'),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.warningLight,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.warning.withValues(alpha: 0.35)),
              ),
              child: Text(
                lang.t(
                  'Tip Android: Jika muncul peringatan "Wi-Fi tidak ada koneksi internet", pilih "Tetap terhubung" atau matikan data seluler sementara agar halaman portal bisa terbuka.',
                  'Android Tip: If prompted "No internet access", choose "Keep connection" or briefly pause mobile data so the local portal opens cleanly.',
                ),
                style: const TextStyle(fontSize: 11.5, color: AppColors.textSecondary, height: 1.4),
              ),
            ),
          ],
        );

      case 2:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              lang.t('3. Isi Wi-Fi Dapur di 192.168.4.1', '3. Enter Kitchen Wi-Fi at 192.168.4.1'),
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: AppColors.textPrimary),
            ),
            const SizedBox(height: 8),
            Text(
              lang.t(
                'Setelah HP terhubung ke SIGAS-Setup, buka alamat portal konfigurasi di browser, masukkan nama & sandi Wi-Fi dapur Anda (misal Wi-Fi warung), periksa Device ID & PIN 6 digit, lalu tekan Simpan.',
                'Once connected to SIGAS-Setup, open the setup portal in your browser, fill in your kitchen Wi-Fi SSID & password, verify Device ID & 6-digit PIN, then tap Save.',
              ),
              style: const TextStyle(fontSize: 12.5, color: AppColors.textSecondary, height: 1.45),
            ),
            const SizedBox(height: 12),
            _buildCopyChipRow(lang.t('Alamat Portal', 'Portal URL'), '192.168.4.1'),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.accentDark,
                  side: const BorderSide(color: AppColors.accent),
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
              lang.t('4. Tunggu Status ONLINE & Hubungkan', '4. Wait for ONLINE Status & Pair'),
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: AppColors.textPrimary),
            ),
            const SizedBox(height: 8),
            Text(
              lang.t(
                'Setelah disimpan, unit SIGAS akan restart otomatis (~10–15 detik) hingga layar OLED menampilkan status ONLINE (Wi-Fi OK).',
                'After saving, the SIGAS unit restarts (~10–15s) until its OLED shows ONLINE (Wi-Fi OK).',
              ),
              style: const TextStyle(fontSize: 12.5, color: AppColors.textSecondary, height: 1.45),
            ),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.primarySubtle,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.primary.withValues(alpha: 0.28)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    lang.t('Checklist Akhir:', 'Final Checklist:'),
                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: AppColors.primaryDark),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    lang.t(
                      '• Kembalikan koneksi Wi-Fi / data internet di HP Anda.\n• Pindai stiker QR di bodi alat atau masukkan Device ID & PIN 6 digit (bawaan: 123456).',
                      '• Reconnect your phone to normal internet Wi-Fi / mobile data.\n• Scan the QR sticker or enter Device ID & 6-digit PIN (default: 123456).',
                    ),
                    style: const TextStyle(fontSize: 12, color: AppColors.textSecondary, height: 1.45),
                  ),
                ],
              ),
            ),
          ],
        );
    }
  }

  Widget _buildCopyChipRow(String label, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: AppColors.surfaceSubtle,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.border),
      ),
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
                Text(
                  value,
                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: AppColors.textPrimary),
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
