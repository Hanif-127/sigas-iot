import 'package:flutter/material.dart';
import '../../constants/app_colors.dart';
import '../../services/sigas_service.dart';
import '../../services/auth_service.dart';
import '../../services/language_service.dart';
import 'home_tab.dart';
import 'schedule_tab.dart';
import 'history_tab.dart';
import 'settings_tab.dart';
import 'qr_scanner_screen.dart';

/// Screen Utama SIGAS Mobile — Light Mode + Blue Accents
class MainNavigationScreen extends StatefulWidget {
  final SigasService service;
  final AuthService? authService;

  const MainNavigationScreen({
    super.key,
    required this.service,
    this.authService,
  });

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int _activeTabIndex = 0;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([widget.service, LanguageService.instance]),
      builder: (context, _) {
        final service = widget.service;
        final toast = service.activeToast;

        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: _buildTopAppBar(service),
          body: Stack(
            children: [
              IndexedStack(
                index: _activeTabIndex,
                children: [
                  HomeTab(service: service),
                  ScheduleTab(service: service),
                  HistoryTab(service: service),
                  SettingsTab(service: service, authService: widget.authService),
                ],
              ),
              if (toast != null)
                Positioned(
                  top: 12,
                  left: 16,
                  right: 16,
                  child: _buildToastNotification(toast, service),
                ),
            ],
          ),
          bottomNavigationBar: _buildBottomNav(),
        );
      },
    );
  }

  PreferredSizeWidget _buildTopAppBar(SigasService service) {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      scrolledUnderElevation: 0.5,
      centerTitle: false,
      title: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppColors.border),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(9),
              child: Image.asset(
                'assets/images/sigas_logo.png',
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => Container(
                  color: AppColors.primarySubtle,
                  child: const Icon(Icons.shield_rounded, color: AppColors.primary, size: 20),
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'SIGAS Mobile',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -0.3,
                  color: AppColors.textPrimary,
                ),
              ),
              Text(
                LanguageService.instance.t('Sistem Proteksi Gas UMKM', 'SME Kitchen Gas Safety System'),
                style: const TextStyle(fontSize: 10, color: AppColors.textMuted, fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ],
      ),
      actions: [
        // Tombol Ganti Bahasa (ID / EN)
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: () => LanguageService.instance.toggle(),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
              decoration: BoxDecoration(
                color: AppColors.primarySubtle,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.primary.withValues(alpha: 0.3)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.language_rounded, size: 14, color: AppColors.primary),
                  const SizedBox(width: 4),
                  Text(
                    LanguageService.instance.isEnglish ? 'EN' : 'ID',
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      color: AppColors.primary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(right: 8),
          child: IconButton(
            tooltip: LanguageService.instance.t('Pindai QR Alat', 'Scan Device QR'),
            icon: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppColors.accentSubtle,
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.accentLight),
              ),
              child: const Icon(
                Icons.qr_code_scanner_rounded,
                size: 18,
                color: AppColors.accent,
              ),
            ),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (ctx) => QrScannerScreen(sigasService: service),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildToastNotification(ToastMessage toast, SigasService service) {
    final lang = LanguageService.instance;
    Color accentColor;
    IconData icon;

    switch (toast.type) {
      case 'danger':
        accentColor = const Color(0xFFEF4444); // Crimson Red
        icon = Icons.warning_rounded;
        break;
      case 'warning':
        accentColor = const Color(0xFFF59E0B); // Amber Orange
        icon = Icons.error_outline_rounded;
        break;
      case 'info':
        accentColor = const Color(0xFF38BDF8); // Sky Blue
        icon = Icons.info_outline_rounded;
        break;
      case 'success':
      default:
        accentColor = const Color(0xFF10B981); // Emerald Green
        icon = Icons.check_circle_rounded;
    }

    return Dismissible(
      key: ValueKey('${toast.title}_${toast.message}'),
      direction: DismissDirection.up,
      onDismissed: (_) => service.dismissToast(),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 4),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
        decoration: BoxDecoration(
          color: const Color(0xFF0F172A), // Dark Slate 900
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.white.withValues(alpha: 0.12), width: 1),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.28),
              blurRadius: 20,
              offset: const Offset(0, 8),
              spreadRadius: 1,
            ),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Icon Badge with Glow
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: accentColor.withValues(alpha: 0.18),
                shape: BoxShape.circle,
                border: Border.all(color: accentColor.withValues(alpha: 0.35), width: 1.5),
              ),
              child: Icon(icon, color: accentColor, size: 20),
            ),
            const SizedBox(width: 12),

            // Content
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    _translateToastTitle(toast.title, lang),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                      letterSpacing: 0.2,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    _translateToastMessage(toast.message, lang),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w500,
                      color: Colors.white.withValues(alpha: 0.8),
                      height: 1.3,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(width: 8),

            // Close button
            InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: () => service.dismissToast(),
              child: Container(
                padding: const EdgeInsets.all(5),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.08),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.close_rounded, size: 14, color: Colors.white70),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _translateToastTitle(String title, LanguageService lang) {
    if (!lang.isEnglish) return title;
    switch (title) {
      case 'Katup Gas Ditutup': return 'Gas Valve Closed';
      case 'Katup Gas Dibuka': return 'Gas Valve Opened';
      case 'Buzzer Dibisukan': return 'Buzzer Muted';
      case 'Sistem Direset Normal': return 'System Reset to Normal';
      case 'Timer Dibatalkan': return 'Timer Cancelled';
      case 'Timer Masak Aktif': return 'Cooking Timer Active';
      case 'Timer Masak Selesai':
      case 'Timer Masak Selesai (00:00)':
      case 'Timer Masak Selesai (00:00)!':
        return 'Cooking Timer Finished (00:00)';
      case 'Jadwal Operasional Aktif': return 'Operational Schedule Active';
      case 'Jadwal Dinonaktifkan': return 'Schedule Disabled';
      case 'Jadwal Dihapus': return 'Schedule Deleted';
      case 'Gagal Pairing': return 'Pairing Failed';
      case 'Belum Ada Perangkat': return 'No Device Connected';
      case 'Gagal Mengirim Perintah': return 'Command Failed';
      case 'Mode Toko Tutup': return 'Store Closing Mode';
      case 'Skenario: Dapur Normal': return 'Scenario: Normal Kitchen';
      case 'Skenario: Rembesan Gas': return 'Scenario: Gas Seepage';
      default: return title;
    }
  }

  String _translateToastMessage(String message, LanguageService lang) {
    if (!lang.isEnglish) return message;
    if (message.contains('Aliran gas regulator berhasil dimatikan secara manual.')) {
      return 'Regulator gas flow successfully turned off manually.';
    }
    if (message.contains('Aliran gas dibuka kembali untuk operasional dapur.')) {
      return 'Gas flow opened for kitchen operations.';
    }
    if (message.contains('Alarm lokal dapur telah dibisukan.')) {
      return 'Local kitchen alarm muted. Please check gas source promptly.';
    }
    if (message.contains('Kondisi dapur telah dinormalkan dan katup dibuka kembali.')) {
      return 'Kitchen status normalized and valve reopened.';
    }
    if (message.contains('Timer masak telah direset kembali ke 00:00.')) {
      return 'Cooking timer has been reset to 00:00.';
    }
    if (message.contains('Jadwal jam operasional') && message.contains('berhasil disimpan')) {
      return message
          .replaceAll('Jadwal jam operasional', 'Operating hours schedule')
          .replaceAll('berhasil disimpan & diaktifkan.', 'saved & activated.');
    }
    if (message.contains('berhasil disimpan ke RTC')) {
      return message
          .replaceAll('Sinkronisasi jam operasional', 'Operating hours sync')
          .replaceAll('berhasil disimpan ke RTC.', 'saved & synced.');
    }
    if (message.contains('Penguncian otomatis jam operasional telah dinonaktifkan.')) {
      return 'Automatic operating hours locking has been disabled.';
    }
    if (message.contains('Jadwal berhasil dihapus dan disinkronkan.')) {
      return 'Schedule deleted and synchronized.';
    }
    if (message.contains('Aliran gas dibuka. Kompor akan dimatikan otomatis saat waktu mencapai 00:00.')) {
      return 'Gas flow opened. Stove will shut off automatically when timer reaches 00:00.';
    }
    if (message.contains('Aliran gas kompor otomatis ditutup')) {
      return 'Stove gas flow closed automatically for kitchen safety.';
    }
    if (message.contains('Waktu masak habis!')) {
      return 'Cooking time ended! Stove gas flow has been shut off automatically.';
    }
    if (message.contains('Silakan hubungkan unit alat SIGAS terlebih dahulu.')) {
      return 'Please connect a SIGAS hardware unit first.';
    }
    if (message.contains('Gas otomatis diputus')) {
      return message.replaceAll('Gas otomatis diputus', 'Gas automatically cut off');
    }
    return message;
  }

  Widget _buildBottomNav() {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: AppColors.border, width: 0.5)),
      ),
      child: NavigationBar(
        selectedIndex: _activeTabIndex,
        backgroundColor: Colors.transparent,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        indicatorColor: AppColors.primaryLight,
        onDestinationSelected: (idx) => setState(() => _activeTabIndex = idx),
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.home_outlined, color: AppColors.textMuted),
            selectedIcon: const Icon(Icons.home_rounded, color: AppColors.primary),
            label: LanguageService.instance.t('Beranda', 'Home'),
          ),
          NavigationDestination(
            icon: const Icon(Icons.calendar_month_outlined, color: AppColors.textMuted),
            selectedIcon: const Icon(Icons.calendar_month_rounded, color: AppColors.primary),
            label: LanguageService.instance.t('Jadwal', 'Schedule'),
          ),
          NavigationDestination(
            icon: const Icon(Icons.history_rounded, color: AppColors.textMuted),
            selectedIcon: const Icon(Icons.history_rounded, color: AppColors.primary),
            label: LanguageService.instance.t('Riwayat', 'History'),
          ),
          NavigationDestination(
            icon: const Icon(Icons.settings_outlined, color: AppColors.textMuted),
            selectedIcon: const Icon(Icons.settings_rounded, color: AppColors.primary),
            label: LanguageService.instance.t('Pengaturan', 'Settings'),
          ),
        ],
      ),
    );
  }
}
