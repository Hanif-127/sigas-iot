import 'package:flutter/material.dart';
import '../../constants/app_colors.dart';
import '../../models/kitchen_unit.dart';
import '../../models/schedule_model.dart';
import '../../services/sigas_service.dart';
import '../../services/language_service.dart';

/// Tab 2: Jadwal Operasional Toko & Auto-Lock Regulator (Proposal Hal 2 & 10)
class ScheduleTab extends StatefulWidget {
  final SigasService service;

  const ScheduleTab({super.key, required this.service});

  @override
  State<ScheduleTab> createState() => _ScheduleTabState();
}

class _ScheduleTabState extends State<ScheduleTab> {
  String _openTime = '06:00';
  String _closeTime = '21:00';
  int _draftTimerSeconds = 900; // Default preset: 15 menit (900 detik)
  final List<String> _dayNames = ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'];
  final Set<int> _selectedDayIndices = {0, 1, 2, 3, 4}; // Senin - Jumat

  String? _syncedUnitId;
  String? _syncedOpenTime;
  String? _syncedCloseTime;
  int? _syncedDaysMask;

  static const List<Map<String, dynamic>> _timerPresets = [
    {'labelId': '3 Menit (Seduh)', 'labelEn': '3 Mins (Boil)', 'sec': 180},
    {'labelId': '5 Menit (Rebus)', 'labelEn': '5 Mins (Boil)', 'sec': 300},
    {'labelId': '10 Menit (Tumis)', 'labelEn': '10 Mins (Sauté)', 'sec': 600},
    {'labelId': '15 Menit (Kukus)', 'labelEn': '15 Mins (Steam)', 'sec': 900},
    {'labelId': '30 Menit (Kaldu)', 'labelEn': '30 Mins (Broth)', 'sec': 1800},
    {'labelId': '60 Menit (Ungkep)', 'labelEn': '60 Mins (Slow Cook)', 'sec': 3600},
  ];

  @override
  void initState() {
    super.initState();
    _syncIfNeeded(widget.service.currentUnit);
  }

  void _syncIfNeeded(KitchenUnit unit) {
    final mask = KitchenUnit.bitmaskFromDays(unit.activeDays);
    if (_syncedUnitId == unit.id &&
        _syncedOpenTime == unit.openTime &&
        _syncedCloseTime == unit.closeTime &&
        _syncedDaysMask == mask) {
      return;
    }
    _syncedUnitId = unit.id;
    _syncedOpenTime = unit.openTime;
    _syncedCloseTime = unit.closeTime;
    _syncedDaysMask = mask;
    _openTime = unit.openTime;
    _closeTime = unit.closeTime;

    final normalizedDays = KitchenUnit.daysFromBitmask(mask);
    _selectedDayIndices
      ..clear()
      ..addAll([
        for (int i = 0; i < _dayNames.length; i++)
          if (normalizedDays.contains(_dayNames[i])) i,
      ]);
    if (_selectedDayIndices.isEmpty) {
      _selectedDayIndices.addAll({0, 1, 2, 3, 4});
    }
    if (unit.timerRemainingSec > 0) {
      _draftTimerSeconds = unit.timerRemainingSec;
    }
  }

  String _formatDurationMMSS(int totalSeconds) {
    final m = (totalSeconds ~/ 60).toString().padLeft(2, '0');
    final s = (totalSeconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  Future<void> _showCustomTimerInputDialog(int currentSeconds) async {
    final lang = LanguageService.instance;
    final int initialMinutes = currentSeconds ~/ 60;
    final int initialSecs = currentSeconds % 60;

    final minController = TextEditingController(text: initialMinutes.toString());
    final secController = TextEditingController(text: initialSecs.toString().padLeft(2, '0'));

    final result = await showDialog<int>(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          backgroundColor: AppColors.surface,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.primarySubtle,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.timer_outlined, color: AppColors.primary, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  lang.t('Atur Durasi Timer', 'Set Custom Timer'),
                  style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  lang.t(
                    'Masukkan durasi timer pemutusan kompor:',
                    'Enter stove cut-off timer duration:',
                  ),
                  style: const TextStyle(fontSize: 12.5, color: AppColors.textSecondary),
                ),
                const SizedBox(height: 18),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Menit
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Text(
                            lang.t('Menit', 'Minutes'),
                            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textMuted),
                          ),
                          const SizedBox(height: 6),
                          TextField(
                            controller: minController,
                            keyboardType: TextInputType.number,
                            textAlign: TextAlign.center,
                            style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: AppColors.primaryDark),
                            decoration: InputDecoration(
                              contentPadding: const EdgeInsets.symmetric(vertical: 10),
                              filled: true,
                              fillColor: AppColors.surfaceSubtle,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: const BorderSide(color: AppColors.border),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: const BorderSide(color: AppColors.primary, width: 2),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 10, vertical: 16),
                      child: Text(
                        ':',
                        style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                      ),
                    ),
                    // Detik
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Text(
                            lang.t('Detik', 'Seconds'),
                            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textMuted),
                          ),
                          const SizedBox(height: 6),
                          TextField(
                            controller: secController,
                            keyboardType: TextInputType.number,
                            textAlign: TextAlign.center,
                            style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: AppColors.primaryDark),
                            decoration: InputDecoration(
                              contentPadding: const EdgeInsets.symmetric(vertical: 10),
                              filled: true,
                              fillColor: AppColors.surfaceSubtle,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: const BorderSide(color: AppColors.border),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: const BorderSide(color: AppColors.primary, width: 2),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(null),
              child: Text(
                lang.t('Batal', 'Cancel'),
                style: const TextStyle(color: AppColors.textMuted, fontWeight: FontWeight.w600),
              ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              ),
              onPressed: () {
                final int m = int.tryParse(minController.text.trim()) ?? 0;
                final int s = int.tryParse(secController.text.trim()) ?? 0;
                final int rawTotal = (m < 0 ? 0 : m) * 60 + (s < 0 ? 0 : s);
                final int total = rawTotal < 1 ? 1 : rawTotal;
                Navigator.of(ctx).pop(total);
              },
              child: Text(
                lang.t('Terapkan', 'Apply'),
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ],
        );
      },
    );

    if (result != null) {
      setState(() {
        _draftTimerSeconds = result;
      });
      final unit = widget.service.currentUnit;
      if (unit.timerActive) {
        widget.service.startCookingTimer(result);
      } else {
        widget.service.setCookingTimerDraftSeconds(result);
      }
    }
  }

  Future<void> _pickTime({required bool isOpenTime}) async {
    final currentStr = isOpenTime ? _openTime : _closeTime;
    final parts = currentStr.split(':');
    final initialTime = TimeOfDay(
      hour: int.tryParse(parts[0]) ?? 6,
      minute: int.tryParse(parts[1]) ?? 0,
    );

    final picked = await showTimePicker(
      context: context,
      initialTime: initialTime,
      builder: (context, child) {
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(
            alwaysUse24HourFormat: !LanguageService.instance.isEnglish,
          ),
          child: Theme(
            data: Theme.of(context).copyWith(
              colorScheme: const ColorScheme.light(
                primary: AppColors.primary,
                onPrimary: Colors.white,
                surface: Colors.white,
                onSurface: AppColors.textPrimary,
                secondary: AppColors.accent,
              ),
            ),
            child: child!,
          ),
        );
      },
    );

    if (picked != null) {
      final formatted = '${picked.hour.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')}';
      setState(() {
        if (isOpenTime) {
          _openTime = formatted;
        } else {
          _closeTime = formatted;
        }
      });
    }
  }

  void _saveSchedule() {
    final selectedDays = _selectedDayIndices.map((idx) => _dayNames[idx]).toList();
    widget.service.saveOperatingHours(
      _openTime,
      _closeTime,
      selectedDays,
      enabled: widget.service.currentUnit.scheduleEnabled,
    );
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.service.hasDevices) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: const BoxDecoration(
                  color: AppColors.primarySubtle,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.calendar_month_rounded,
                  size: 48,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                LanguageService.instance.t('Belum Ada Perangkat', 'No Connected Devices'),
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                LanguageService.instance.t(
                  'Hubungkan unit pengaman gas di tab Beranda untuk mulai mengaktifkan fitur Timer Masak dan jadwal penguncian otomatis.',
                  'Connect a gas safety unit in the Home tab to enable the cooking timer and automatic gas locking schedule.',
                ),
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 13,
                  color: AppColors.textSecondary,
                  height: 1.5,
                ),
              ),
            ],
          ),
        ),
      );
    }

    final lang = LanguageService.instance;
    final unit = widget.service.currentUnit;
    _syncIfNeeded(unit);
    final schedules = widget.service.schedules;
    final int displayedSec = (unit.timerActive || unit.timerRemainingSec > 0)
        ? unit.timerRemainingSec
        : _draftTimerSeconds;
    final int targetSec = (unit.timerTargetSec > 0) ? unit.timerTargetSec : _draftTimerSeconds;
    final double progress = targetSec > 0 ? (displayedSec / targetSec).clamp(0.0, 1.0) : 0.0;

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // =================================================================
          // BAGIAN 1: SMART COOKING TIMER (SINKRON APLIKASI & UNIT SIGAS)
          // =================================================================
          Text(
            lang.t('TIMER MASAK OTOMATIS', 'AUTOMATIC COOKING TIMER'),
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.6,
              color: AppColors.textMuted,
            ),
          ),
          const SizedBox(height: 10),

          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: unit.timerExpired
                    ? AppColors.warning
                    : (unit.timerActive ? AppColors.primary : AppColors.border),
                width: (unit.timerActive || unit.timerExpired) ? 1.5 : 1.0,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.04),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header Timer Card
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: unit.timerActive
                            ? AppColors.primary.withValues(alpha: 0.15)
                            : AppColors.surfaceSubtle,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(
                        Icons.timer_rounded,
                        color: unit.timerActive ? AppColors.primaryAccent : AppColors.textSecondary,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            lang.t('Timer Cut-Off Kompor Otomatis', 'Automatic Stove Cut-Off Timer'),
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          Text(
                            unit.timerExpired
                                ? lang.t('Selesai Masak (00:00) • Aliran Gas Ditutup', 'Cooking Done (00:00) • Gas Shut Off')
                                : (unit.timerActive
                                    ? (unit.timerPaused ? lang.t('Dijeda Sementara', 'Temporarily Paused') : lang.t('Sedang Menghitung Mundur...', 'Counting Down...'))
                                    : lang.t('Tersinkronisasi dengan kontrol pada unit SIGAS', 'Synced with controls on your SIGAS unit')),
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: unit.timerExpired
                                  ? AppColors.warning
                                  : (unit.timerActive ? AppColors.primaryAccent : AppColors.textSecondary),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: unit.timerActive
                            ? AppColors.primary.withValues(alpha: 0.15)
                            : AppColors.surfaceSubtle,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        unit.timerExpired
                            ? 'CUT-OFF'
                            : (unit.timerActive ? (unit.timerPaused ? lang.t('JEDA', 'PAUSED') : lang.t('AKTIF', 'ACTIVE')) : lang.t('SIAGA', 'ARMED')),
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w900,
                          color: unit.timerExpired
                              ? AppColors.warning
                              : (unit.timerActive ? AppColors.primaryAccent : AppColors.textMuted),
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 16),

                // Digital Countdown Display + Stepper Buttons
                Container(
                  padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceSubtle,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          _buildStepButton(
                            label: '-1m',
                            onTap: () {
                              if (unit.timerActive) {
                                widget.service.adjustCookingTimerSeconds(-60);
                              } else {
                                final nextSec = (displayedSec - 60) < 1 ? 1 : (displayedSec - 60);
                                setState(() {
                                  _draftTimerSeconds = nextSec;
                                });
                                widget.service.setCookingTimerDraftSeconds(nextSec);
                              }
                            },
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: InkWell(
                              onTap: () => _showCustomTimerInputDialog(displayedSec),
                              borderRadius: BorderRadius.circular(12),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
                                child: Column(
                                  children: [
                                    FittedBox(
                                      fit: BoxFit.scaleDown,
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Text(
                                            _formatDurationMMSS(displayedSec),
                                            style: TextStyle(
                                              fontSize: 32,
                                              fontWeight: FontWeight.w900,
                                              letterSpacing: 1.2,
                                              color: unit.timerActive
                                                  ? AppColors.primaryAccent
                                                  : AppColors.textPrimary,
                                            ),
                                          ),
                                          const SizedBox(width: 4),
                                          const Icon(
                                            Icons.edit_outlined,
                                            size: 15,
                                            color: AppColors.primary,
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      unit.timerActive
                                          ? LanguageService.instance.t('Otomatis Tutup Katup saat 00:00', 'Auto Cut-Off at 00:00')
                                          : LanguageService.instance.t('Ketuk untuk ubah / Atur dari unit SIGAS', 'Tap to edit / Adjust on SIGAS unit'),
                                      textAlign: TextAlign.center,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.textMuted,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          _buildStepButton(
                            label: '+1m',
                            onTap: () {
                              if (unit.timerActive) {
                                widget.service.adjustCookingTimerSeconds(60);
                              } else {
                                final nextSec = displayedSec + 60;
                                setState(() {
                                  _draftTimerSeconds = nextSec;
                                });
                                widget.service.setCookingTimerDraftSeconds(nextSec);
                              }
                            },
                          ),
                        ],
                      ),
                      if (unit.timerActive) ...[
                        const SizedBox(height: 12),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(6),
                          child: LinearProgressIndicator(
                            value: progress,
                            minHeight: 6,
                            backgroundColor: AppColors.border,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              unit.timerPaused ? AppColors.warning : AppColors.primaryAccent,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),

                const SizedBox(height: 12),

                // Preset Durasi Cepat
                Text(
                  lang.t('Preset Cepat Dapur UMKM', 'Quick Kitchen Presets'),
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _timerPresets.map((preset) {
                    final int sec = preset['sec'] as int;
                    final bool isSelected = displayedSec == sec;
                    return InkWell(
                      borderRadius: BorderRadius.circular(10),
                      onTap: () {
                        setState(() {
                          _draftTimerSeconds = sec;
                        });
                        if (unit.timerActive) {
                          widget.service.startCookingTimer(sec);
                        } else {
                          widget.service.setCookingTimerDraftSeconds(sec);
                        }
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                        decoration: BoxDecoration(
                          color: isSelected ? AppColors.primary : AppColors.surfaceSubtle,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: isSelected ? AppColors.primary : AppColors.border,
                          ),
                        ),
                        child: Text(
                          lang.t(preset['labelId'] as String, preset['labelEn'] as String),
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: isSelected ? Colors.white : AppColors.textSecondary,
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),

                const SizedBox(height: 14),

                // Tombol Kontrol Timer (Mulai / Jeda / Batal)
                if (!unit.timerActive)
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 14),
                      ),
                      onPressed: () {
                        final startSec = unit.timerRemainingSec > 0
                            ? unit.timerRemainingSec
                            : _draftTimerSeconds;
                        widget.service.startCookingTimer(startSec);
                      },
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.play_arrow_rounded, size: 20),
                            const SizedBox(width: 6),
                            Text(
                              '${lang.t("Mulai Timer", "Start Timer")} (${_formatDurationMMSS(displayedSec)}) & ${lang.t("Buka Katup", "Open Valve")}',
                              style: const TextStyle(fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                      ),
                    ),
                  )
                else
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: unit.timerPaused ? AppColors.primary : AppColors.warning,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
                          ),
                          onPressed: () => widget.service.pauseOrResumeCookingTimer(),
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  unit.timerPaused ? Icons.play_arrow_rounded : Icons.pause_rounded,
                                  size: 18,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  unit.timerPaused ? lang.t('Lanjutkan', 'Resume') : lang.t('Jeda Timer', 'Pause Timer'),
                                  style: const TextStyle(fontWeight: FontWeight.bold),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.danger,
                            side: const BorderSide(color: AppColors.danger),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
                          ),
                          onPressed: () => widget.service.cancelCookingTimer(),
                          child: const FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.stop_circle_outlined, size: 18),
                                SizedBox(width: 6),
                                Text(
                                  'Reset 00:00',
                                  style: TextStyle(fontWeight: FontWeight.bold),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // =================================================================
          // BAGIAN 2: JADWAL OPERASIONAL BUKA & TUTUP DAPUR
          // =================================================================
          Row(
            children: [
              Expanded(
                child: Text(
                  LanguageService.instance.t('JADWAL BUKA & TUTUP DAPUR', 'KITCHEN OPERATING SCHEDULE'),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.4,
                    color: AppColors.textMuted,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                fit: FlexFit.loose,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Flexible(
                      child: Text(
                        unit.scheduleEnabled
                            ? LanguageService.instance.t('Auto-Lock Aktif', 'Auto-Lock Active')
                            : LanguageService.instance.t('Nonaktif', 'Disabled'),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: unit.scheduleEnabled ? AppColors.primaryAccent : AppColors.textMuted,
                        ),
                      ),
                    ),
                    const SizedBox(width: 2),
                    Transform.scale(
                      scale: 0.8,
                      child: Switch(
                        value: unit.scheduleEnabled,
                        activeThumbColor: AppColors.primaryAccent,
                        onChanged: (val) => widget.service.toggleScheduleEnabled(val),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 6),

          if (unit.isStaff)
            Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.warningLight,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.warning.withValues(alpha: 0.45)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.lock_person_outlined, size: 18, color: AppColors.warning),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      lang.t(
                        'Mode Karyawan — Jadwal buka & tutup hanya dapat diubah oleh Pemilik unit.',
                        'Staff Mode — Opening & closing schedules can only be edited by the unit Owner.',
                      ),
                      style: const TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                ],
              ),
            ),

          // Daftar Jadwal Aktif
          if (schedules.isEmpty)
            Container(
              padding: const EdgeInsets.all(14),
              margin: const EdgeInsets.only(bottom: 10),
              decoration: BoxDecoration(
                color: AppColors.surfaceSubtle,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                children: [
                  const Icon(Icons.schedule_outlined, size: 18, color: AppColors.textMuted),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      lang.t(
                        'Belum ada jadwal tersimpan untuk unit ini. Atur jam buka & tutup di bawah lalu tekan Simpan.',
                        'No schedules saved for this unit yet. Set opening & closing hours below and tap Save.',
                      ),
                      style: const TextStyle(fontSize: 11.5, color: AppColors.textSecondary),
                    ),
                  ),
                ],
              ),
            )
          else
            ...schedules.map((item) => _buildScheduleCard(item)),

          const SizedBox(height: 16),

          // Card: Tambah / Atur Jam Operasional Baru
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.border),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.04),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: AppColors.primaryLight,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(
                        Icons.edit_calendar_rounded,
                        color: AppColors.primaryDark,
                        size: 18,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        lang.t('Atur Jam Operasional Dapur', 'Set Kitchen Operating Hours'),
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 16),

                // Baris Time Picker
                IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(
                        child: _buildTimePickerBox(
                          label: lang.t('Jam Buka Dapur', 'Kitchen Open Time'),
                          timeValue: _openTime,
                          onTap: () => _pickTime(isOpenTime: true),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildTimePickerBox(
                          label: lang.t('Jam Tutup (Kunci Gas)', 'Closing Time (Lock Gas)'),
                          timeValue: _closeTime,
                          onTap: () => _pickTime(isOpenTime: false),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                // Pemilih Hari Operasional
                Text(
                  lang.t('Hari Operasional Kios', 'Operating Days'),
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: List.generate(_dayNames.length, (idx) {
                    final isSelected = _selectedDayIndices.contains(idx);
                    final dayDisplayNames = lang.isEnglish
                        ? ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun']
                        : _dayNames;
                    return Expanded(
                      child: Padding(
                        padding: EdgeInsets.only(right: idx == _dayNames.length - 1 ? 0 : 4),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(10),
                          onTap: () {
                            setState(() {
                              if (isSelected) {
                                if (_selectedDayIndices.length > 1) {
                                  _selectedDayIndices.remove(idx);
                                }
                              } else {
                                _selectedDayIndices.add(idx);
                              }
                            });
                          },
                          child: Container(
                            height: 40,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: isSelected ? AppColors.primary : AppColors.surfaceSubtle,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: isSelected ? AppColors.primary : AppColors.border,
                              ),
                            ),
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                dayDisplayNames[idx],
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  color: isSelected ? Colors.white : AppColors.textSecondary,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  }),
                ),

                const SizedBox(height: 18),

                // Tombol Aksi
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 14),
                    ),
                    onPressed: _saveSchedule,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.save_rounded, size: 18),
                          const SizedBox(width: 6),
                          Text(
                            lang.t('Simpan & Aktifkan Jadwal', 'Save & Activate Schedule'),
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // Bottom Info Notice Banner
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.primarySubtle,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.primaryLight),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.info_outline_rounded, color: AppColors.primaryDark, size: 20),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    lang.t(
                      'Timer Masak tersinkronisasi penuh antara aplikasi ini dan kontrol pada unit alat SIGAS di dapur. Saat hitung mundur mencapai 00:00 atau melewati jam tutup toko yang dijadwalkan, aliran gas akan diputus otomatis.',
                      'The Cooking Timer stays synced between this app and the controls on your SIGAS kitchen unit. When the countdown reaches 00:00 or passes your scheduled closing time, gas flow shuts off automatically.',
                    ),
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                      height: 1.4,
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _buildStepButton({required String label, required VoidCallback onTap}) {
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 10),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.border),
        ),
        child: Text(
          label,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w800,
            color: AppColors.textPrimary,
          ),
        ),
      ),
    );
  }

  String _formatScheduleName(String name, LanguageService lang) {
    if (!lang.isEnglish) return name;
    if (name.contains('Hari Kerja (Senin - Jumat)')) {
      return name.replaceAll('Hari Kerja (Senin - Jumat)', 'Weekdays (Mon - Fri)');
    }
    if (name.contains('Akhir Pekan (Sabtu - Minggu)')) {
      return name.replaceAll('Akhir Pekan (Sabtu - Minggu)', 'Weekend (Sat - Sun)');
    }
    if (name.contains('Jadwal Operasional')) {
      return name.replaceAll('Jadwal Operasional', 'Operating Schedule');
    }
    return name
        .replaceAll('Hari Kerja', 'Weekdays')
        .replaceAll('Akhir Pekan', 'Weekend')
        .replaceAll('Senin', 'Monday')
        .replaceAll('Selasa', 'Tuesday')
        .replaceAll('Rabu', 'Wednesday')
        .replaceAll('Kamis', 'Thursday')
        .replaceAll('Jumat', 'Friday')
        .replaceAll('Sabtu', 'Saturday')
        .replaceAll('Minggu', 'Sunday')
        .replaceAll('Sen', 'Mon')
        .replaceAll('Sel', 'Tue')
        .replaceAll('Rab', 'Wed')
        .replaceAll('Kam', 'Thu')
        .replaceAll('Jum', 'Fri')
        .replaceAll('Sab', 'Sat')
        .replaceAll('Min', 'Sun');
  }

  Widget _buildScheduleCard(ScheduleModel item) {
    final lang = LanguageService.instance;
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.surfaceSubtle,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.alarm_on_rounded, color: AppColors.primaryDark, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _formatScheduleName(item.name, lang),
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${lang.t("Buka", "Open")} ${lang.formatClock(item.openTime)} • ${lang.t("Kunci Gas", "Lock Gas")} ${lang.formatClock(item.closeTime)}',
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline_rounded, color: AppColors.danger, size: 20),
            onPressed: () => widget.service.deleteSchedule(item.id),
          ),
        ],
      ),
    );
  }

  Widget _buildTimePickerBox({
    required String label,
    required String timeValue,
    required VoidCallback onTap,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: AppColors.surfaceSubtle,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: const TextStyle(fontSize: 11, color: AppColors.textMuted, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 4),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      LanguageService.instance.formatClock(timeValue),
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w900,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 4),
                const Icon(Icons.schedule, size: 16, color: AppColors.primaryDark),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
