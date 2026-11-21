import 'package:flutter/material.dart';
import '../../constants/app_colors.dart';
import '../../services/sigas_service.dart';
import '../../services/auth_service.dart';
import '../../services/language_service.dart';
import '../../utils/toast_translator.dart';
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
                  HomeTab(service: service, authService: widget.authService),
                  ScheduleTab(service: service),
                  HistoryTab(service: service),
                  SettingsTab(service: service, authService: widget.authService),
                ],
              ),
              Positioned(
                top: 10,
                left: 16,
                right: 16,
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 220),
                  switchInCurve: Curves.easeOutCubic,
                  switchOutCurve: Curves.easeInCubic,
                  transitionBuilder: (child, animation) => FadeTransition(
                    opacity: animation,
                    child: SlideTransition(
                      position: Tween<Offset>(
                        begin: const Offset(0, -0.15),
                        end: Offset.zero,
                      ).animate(animation),
                      child: child,
                    ),
                  ),
                  child: toast != null
                      ? _buildToastNotification(toast, service)
                      : const SizedBox.shrink(),
                ),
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
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'SIGAS Mobile',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w900,
                    letterSpacing: -0.3,
                    color: AppColors.textPrimary,
                  ),
                ),
                Text(
                  LanguageService.instance.t('Sistem Proteksi Gas UMKM', 'SME Kitchen Gas Safety System'),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 10, color: AppColors.textMuted, fontWeight: FontWeight.w600),
                ),
              ],
            ),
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
    final Color accentColor;
    final Color badgeBgColor;
    final Color borderColor;
    final Color surfaceColor;
    final IconData icon;

    switch (toast.type) {
      case 'danger':
        accentColor = AppColors.danger;
        badgeBgColor = AppColors.dangerLight;
        borderColor = AppColors.dangerBorder;
        surfaceColor = AppColors.dangerSubtle;
        icon = Icons.error_rounded;
        break;
      case 'warning':
        accentColor = AppColors.warningDark;
        badgeBgColor = AppColors.warningLight;
        borderColor = AppColors.warningBorder;
        surfaceColor = AppColors.warningSubtle;
        icon = Icons.warning_amber_rounded;
        break;
      case 'info':
        accentColor = AppColors.primary;
        badgeBgColor = AppColors.primarySubtle;
        borderColor = AppColors.primaryLight;
        surfaceColor = Colors.white;
        icon = Icons.info_rounded;
        break;
      case 'success':
      default:
        accentColor = AppColors.accentDark;
        badgeBgColor = AppColors.accentSubtle;
        borderColor = AppColors.accentLight;
        surfaceColor = Colors.white;
        icon = Icons.check_circle_rounded;
    }

    return Dismissible(
      key: ValueKey('${toast.title}_${toast.message}'),
      direction: DismissDirection.up,
      onDismissed: (_) => service.dismissToast(),
      child: Container(
        decoration: BoxDecoration(
          color: surfaceColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: borderColor, width: 1),
          boxShadow: [
            BoxShadow(
              color: AppColors.primaryDeep.withValues(alpha: 0.10),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 4,
              offset: const Offset(0, 1),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: badgeBgColor,
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: Icon(icon, color: accentColor, size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        ToastTranslator.translateTitle(toast.title, lang),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textPrimary,
                          letterSpacing: -0.15,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        ToastTranslator.translateMessage(toast.message, lang),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w500,
                          color: AppColors.textSecondary,
                          height: 1.35,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 6),
                InkWell(
                  borderRadius: BorderRadius.circular(10),
                  onTap: () => service.dismissToast(),
                  child: Padding(
                    padding: const EdgeInsets.all(6),
                    child: Icon(
                      Icons.close_rounded,
                      size: 16,
                      color: AppColors.textSecondary.withValues(alpha: 0.7),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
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
