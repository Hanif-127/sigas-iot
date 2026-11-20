import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import '../../constants/app_colors.dart';
import '../../services/sigas_service.dart';
import '../../services/language_service.dart';
import '../widgets/wifi_setup_wizard_dialog.dart';

/// Layar Pindai QR & Verifikasi PIN Keamanan Perangkat SIGAS
class QrScannerScreen extends StatefulWidget {
  final SigasService sigasService;

  const QrScannerScreen({
    super.key,
    required this.sigasService,
  });

  /// Ekstrak ID Perangkat & PIN opsional dari berbagai format QR Code SIGAS
  @visibleForTesting
  static ({String deviceId, String? pin}) parseQrPayload(String code) {
    final trimmed = code.trim();
    String deviceId = trimmed;
    String? pin;

    try {
      if (trimmed.startsWith('{') && trimmed.endsWith('}')) {
        final data = jsonDecode(trimmed);
        if (data is Map) {
          deviceId = data['device_id']?.toString() ?? data['id']?.toString() ?? deviceId;
          pin = data['pin']?.toString() ?? data['password']?.toString();
        }
      } else if (trimmed.contains('://')) {
        final uri = Uri.tryParse(trimmed);
        if (uri != null) {
          deviceId = uri.queryParameters['device_id'] ??
              uri.queryParameters['id'] ??
              (uri.pathSegments.isNotEmpty ? uri.pathSegments.last : uri.host);
          pin = uri.queryParameters['pin'] ?? uri.queryParameters['password'];
        }
      } else if (trimmed.contains(':')) {
        final parts = trimmed.split(':');
        if (parts.length >= 3) {
          deviceId = parts[1].trim();
          pin = parts[2].trim();
        } else if (parts.length == 2) {
          deviceId = parts[0].trim();
          pin = parts[1].trim();
        }
      }
    } catch (_) {}

    return (deviceId: normalizeDeviceId(deviceId), pin: pin?.trim());
  }

  /// Normalisasi format ID (misal u01 -> U-01)
  @visibleForTesting
  static String normalizeDeviceId(String raw) {
    final upper = raw.toUpperCase().trim();
    if (upper.contains('SIGAS-TEST') || upper == 'TEST') return 'SIGAS-TEST';
    final uMatch = RegExp(r'^U-?0*(\d+)$').firstMatch(upper);
    if (uMatch != null) {
      return 'U-${uMatch.group(1)!.padLeft(2, '0')}';
    }
    final numMatch = RegExp(r'^0*(\d+)$').firstMatch(upper);
    if (numMatch != null) {
      return 'U-${numMatch.group(1)!.padLeft(2, '0')}';
    }
    return upper;
  }

  @override
  State<QrScannerScreen> createState() => _QrScannerScreenState();
}

class _QrScannerScreenState extends State<QrScannerScreen> with WidgetsBindingObserver {
  late final MobileScannerController _controller;
  bool _isProcessing = false;
  String? _inlineScanError;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _controller = MobileScannerController(
      autoStart: true,
      detectionSpeed: DetectionSpeed.normal,
      detectionTimeoutMs: 1200,
      facing: CameraFacing.back,
      torchEnabled: false,
      formats: const [BarcodeFormat.qrCode],
    );
  }

  Future<void> _startCameraSafely() async {
    if (!mounted) return;
    if (_controller.value.isRunning || _controller.value.isStarting) return;
    try {
      await _controller.start();
    } catch (e) {
      debugPrint('Error starting camera: $e');
    }
  }

  Future<void> _stopCameraSafely() async {
    try {
      if (_controller.value.isRunning) {
        await _controller.stop();
      }
    } catch (e) {
      debugPrint('Error stopping camera: $e');
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    switch (state) {
      case AppLifecycleState.detached:
      case AppLifecycleState.hidden:
      case AppLifecycleState.paused:
        return;
      case AppLifecycleState.resumed:
        // Juga memulihkan kamera jika user baru memberi izin di Pengaturan HP
        if (!_controller.value.isRunning && !_controller.value.isStarting) {
          unawaited(_startCameraSafely());
        }
        break;
      case AppLifecycleState.inactive:
        // Jangan menghentikan start() yang sedang menunggu dialog izin sistem
        if (_controller.value.isRunning && !_controller.value.isStarting) {
          unawaited(_stopCameraSafely());
        }
        break;
    }
  }

  Future<void> _restartCamera() async {
    if (_controller.value.isStarting) return;
    await _stopCameraSafely();
    await Future.delayed(const Duration(milliseconds: 250));
    if (mounted) {
      await _startCameraSafely();
      if (mounted) setState(() {});
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
    unawaited(_controller.dispose());
  }

  void _handleBarcode(BarcodeCapture capture) {
    if (_isProcessing) return;

    final barcodes = capture.barcodes;
    if (barcodes.isEmpty) return;

    final rawValue = barcodes.first.rawValue;
    if (rawValue == null || rawValue.isEmpty) return;

    _processQrCode(rawValue);
  }

  Future<void> _processQrCode(String code) async {
    setState(() {
      _isProcessing = true;
      _inlineScanError = null;
    });

    final parsed = QrScannerScreen.parseQrPayload(code);
    final deviceId = parsed.deviceId;
    final pin = parsed.pin;

    // Jika di dalam QR sudah tercantum PIN resmi
    if (pin != null && pin.isNotEmpty) {
      final error = await widget.sigasService.pairDeviceWithPin(deviceId, pin);
      if (!mounted) return;

      if (error == null) {
        Future.delayed(const Duration(milliseconds: 500), () {
          if (mounted) Navigator.pop(context, deviceId);
        });
      } else {
        setState(() {
          _inlineScanError = '$deviceId: $error';
        });
        Future.delayed(const Duration(milliseconds: 1500), () {
          if (mounted) setState(() => _isProcessing = false);
        });
      }
    } else {
      // Jika QR hanya berisi ID, minta user memasukkan PIN keamanan
      if (mounted) {
        _showPinVerifyModal(deviceId);
      }
    }
  }

  /// Modal Verifikasi PIN jika QR Code hanya memuat ID Perangkat
  void _showPinVerifyModal(String deviceId) {
    final lang = LanguageService.instance;
    final pinController = TextEditingController();
    bool obscurePin = true;
    String? localError;
    bool isSubmitting = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Container(
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 20,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
          ),
          decoration: const BoxDecoration(
            color: AppColors.surfaceElevated,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppColors.primaryLight,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.lock_outline_rounded, color: AppColors.primaryDark, size: 24),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          lang.t('Verifikasi PIN Unit $deviceId', 'Verify PIN for Unit $deviceId'),
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AppColors.textPrimary),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          lang.t('Masukkan PIN keamanan fisik untuk pairing', 'Enter hardware security PIN for pairing'),
                          style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Info Help Box
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.surfaceSubtle,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.info_outline_rounded, size: 16, color: AppColors.infoDark),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        lang.t(
                          'Masukkan PIN 6 digit permanen yang tercetak pada stiker QR di bodi perangkat.',
                          'Enter the permanent 6-digit PIN printed on the unit QR sticker.',
                        ),
                        style: const TextStyle(fontSize: 11.5, color: AppColors.textSecondary),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              if (localError != null) ...[
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: AppColors.dangerLight,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppColors.dangerBorder),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.error_outline_rounded, color: AppColors.dangerDark, size: 16),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          localError!,
                          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.dangerDark),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
              ],

              // PIN Input Field
              TextField(
                controller: pinController,
                keyboardType: TextInputType.number,
                obscureText: obscurePin,
                maxLength: 6,
                autofocus: true,
                decoration: InputDecoration(
                  labelText: lang.t('PIN Keamanan (6 Digit)', 'Security PIN (6 Digits)'),
                  hintText: lang.t('Masukkan 6 angka PIN', 'Enter 6-digit PIN'),
                  filled: true,
                  fillColor: AppColors.surfaceSubtle,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                  prefixIcon: const Icon(Icons.pin_rounded, size: 20),
                  suffixIcon: IconButton(
                    icon: Icon(obscurePin ? Icons.visibility_outlined : Icons.visibility_off_outlined),
                    onPressed: () => setModalState(() => obscurePin = !obscurePin),
                  ),
                ),
              ),

              const SizedBox(height: 16),

              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  onPressed: isSubmitting
                      ? null
                      : () async {
                          final pin = pinController.text.trim();
                          if (pin.length < 6) {
                            setModalState(() => localError = lang.t('PIN keamanan harus 6 digit angka.', 'Security PIN must be 6 digits.'));
                            return;
                          }

                          setModalState(() {
                            isSubmitting = true;
                            localError = null;
                          });

                          final error = await widget.sigasService.pairDeviceWithPin(deviceId, pin);
                          if (!mounted) return;

                          if (error == null) {
                            if (ctx.mounted) Navigator.pop(ctx);
                            if (mounted) Navigator.pop(context, deviceId);
                          } else {
                            setModalState(() {
                              isSubmitting = false;
                              localError = error;
                            });
                          }
                        },
                  child: isSubmitting
                      ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                      : Text(lang.t('Verifikasi & Hubungkan', 'Verify & Connect'), style: const TextStyle(fontWeight: FontWeight.w800)),
                ),
              ),
            ],
          ),
        ),
      ),
    ).then((_) {
      if (mounted) setState(() => _isProcessing = false);
    });
  }

  /// Dialog Input Manual ID & PIN Perangkat
  void _showManualInputDialog() {
    final lang = LanguageService.instance;
    final idController = TextEditingController(text: 'U-01');
    final pinController = TextEditingController();
    bool obscurePin = true;
    String? localError;
    bool isSubmitting = false;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Row(
            children: [
              const Icon(Icons.link_rounded, color: AppColors.primary, size: 24),
              const SizedBox(width: 8),
              Text(lang.t('Hubungkan Perangkat', 'Connect Device'), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                lang.t(
                  'Masukkan ID Unit dan PIN Keamanan fisik alat untuk menghubungkan pengaman dapur ke akun Anda:',
                  'Enter Unit ID and hardware Security PIN to link the kitchen safety device to your account:',
                ),
                style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
              ),
              const SizedBox(height: 14),

              if (localError != null) ...[
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.dangerLight,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppColors.dangerBorder),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.error_outline_rounded, color: AppColors.dangerDark, size: 16),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          localError!,
                          style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.dangerDark),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
              ],

              // Input ID Unit
              TextField(
                controller: idController,
                textCapitalization: TextCapitalization.characters,
                decoration: InputDecoration(
                  labelText: lang.t('ID Perangkat', 'Device ID'),
                  hintText: lang.t('Contoh: U-01', 'e.g. U-01'),
                  filled: true,
                  fillColor: AppColors.surfaceSubtle,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
                  prefixIcon: const Icon(Icons.tag_rounded, size: 18),
                ),
              ),

              const SizedBox(height: 12),

              // Input PIN Unit
              TextField(
                controller: pinController,
                keyboardType: TextInputType.number,
                obscureText: obscurePin,
                maxLength: 6,
                decoration: InputDecoration(
                  labelText: lang.t('PIN Keamanan (6 Digit)', 'Security PIN (6 Digits)'),
                  hintText: lang.t('6 angka pada stiker alat', '6 digits on unit sticker'),
                  filled: true,
                  fillColor: AppColors.surfaceSubtle,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
                  prefixIcon: const Icon(Icons.lock_outline_rounded, size: 18),
                  suffixIcon: IconButton(
                    icon: Icon(obscurePin ? Icons.visibility_outlined : Icons.visibility_off_outlined, size: 18),
                    onPressed: () => setDialogState(() => obscurePin = !obscurePin),
                  ),
                ),
              ),

              const SizedBox(height: 4),

              // Petunjuk Letak PIN
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.info_outline, size: 14, color: AppColors.textMuted),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      lang.t(
                        'PIN permanen 6 digit tertera pada stiker QR unit atau dokumen garansi resmi.',
                        'The permanent 6-digit PIN is printed on the unit QR sticker or warranty card.',
                      ),
                      style: const TextStyle(fontSize: 11, color: AppColors.textMuted),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 12),

              // Pintasan Wizard Setup Wi-Fi Unit Baru
              InkWell(
                onTap: () => WifiSetupWizardDialog.show(ctx),
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                  decoration: BoxDecoration(
                    color: AppColors.accentLight,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppColors.accent.withValues(alpha: 0.3)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.wifi_tethering_rounded, size: 15, color: AppColors.accentDark),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          lang.t(
                            'Unit baru? Buka panduan setup Wi-Fi alat',
                            'New unit? Open unit Wi-Fi setup guide',
                          ),
                          style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold, color: AppColors.accentDark),
                        ),
                      ),
                      const Icon(Icons.arrow_forward_ios_rounded, size: 11, color: AppColors.accentDark),
                    ],
                  ),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: isSubmitting ? null : () => Navigator.pop(ctx),
              child: Text(lang.t('Batal', 'Cancel'), style: const TextStyle(color: AppColors.textMuted)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              onPressed: isSubmitting
                  ? null
                  : () async {
                      final id = idController.text.trim();
                      final pin = pinController.text.trim();

                      if (id.isEmpty) {
                        setDialogState(() => localError = lang.t('ID perangkat tidak boleh kosong.', 'Device ID cannot be empty.'));
                        return;
                      }
                      if (pin.length < 6) {
                        setDialogState(() => localError = lang.t('PIN keamanan harus 6 digit.', 'Security PIN must be 6 digits.'));
                        return;
                      }

                      setDialogState(() {
                        isSubmitting = true;
                        localError = null;
                      });

                      final error = await widget.sigasService.pairDeviceWithPin(id, pin);
                      if (!mounted) return;

                      if (error == null) {
                        if (ctx.mounted) Navigator.pop(ctx);
                        if (mounted) Navigator.pop(context, id);
                      } else {
                        setDialogState(() {
                          isSubmitting = false;
                          localError = error;
                        });
                      }
                    },
              child: isSubmitting
                  ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                  : Text(lang.t('Hubungkan', 'Connect'), style: const TextStyle(fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final lang = LanguageService.instance;

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: const Color(0xFF0B1120),
        foregroundColor: Colors.white,
        iconTheme: const IconThemeData(color: Colors.white),
        actionsIconTheme: const IconThemeData(color: Colors.white),
        systemOverlayStyle: SystemUiOverlayStyle.light,
        elevation: 0,
        title: Text(
          lang.t('Pindai QR Perangkat', 'Scan Device QR'),
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: Colors.white,
          ),
        ),
        actions: [
          ValueListenableBuilder<MobileScannerState>(
            valueListenable: _controller,
            builder: (context, state, child) {
              final isTorchOn = state.torchState == TorchState.on;
              return IconButton(
                tooltip: isTorchOn ? lang.t('Matikan Senter', 'Turn Off Flashlight') : lang.t('Nyalakan Senter', 'Turn On Flashlight'),
                icon: Icon(
                  isTorchOn ? Icons.flash_on_rounded : Icons.flash_off_rounded,
                  color: isTorchOn ? Colors.amber : Colors.white,
                ),
                onPressed: () async {
                  try {
                    await _controller.toggleTorch();
                  } catch (e) {
                    debugPrint('Torch error: $e');
                  }
                },
              );
            },
          ),
          IconButton(
            tooltip: lang.t('Putar Kamera', 'Switch Camera'),
            icon: const Icon(Icons.flip_camera_ios_rounded, color: Colors.white),
            onPressed: () async {
              try {
                if (_controller.value.isRunning) {
                  await _controller.switchCamera();
                }
              } catch (e) {
                debugPrint('Switch camera error: $e');
              }
            },
          ),
        ],
      ),
      body: Stack(
        children: [
          // Kamera Pemindai (Full Body)
          Positioned.fill(
            child: MobileScanner(
              controller: _controller,
              onDetect: _handleBarcode,
              placeholderBuilder: (context) {
                return Container(
                  color: Colors.black,
                  padding: const EdgeInsets.symmetric(horizontal: 28),
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const SizedBox(
                          width: 34,
                          height: 34,
                          child: CircularProgressIndicator(
                            strokeWidth: 3,
                            color: AppColors.primaryAccent,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          lang.t('Menghubungkan Kamera...', 'Connecting Camera...'),
                          style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          lang.t(
                            'Pastikan izin kamera sudah diaktifkan. Jika kamera tidak muncul, ketuk tombol di bawah.',
                            'Make sure camera permission is enabled. If preview does not appear, tap below.',
                          ),
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: Colors.white70, fontSize: 11.5),
                        ),
                        const SizedBox(height: 16),
                        OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.white,
                            side: const BorderSide(color: Colors.white38),
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                          ),
                          onPressed: _restartCamera,
                          icon: const Icon(Icons.refresh_rounded, size: 16),
                          label: Text(
                            lang.t('Muat Ulang Kamera', 'Reload Camera'),
                            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
              errorBuilder: (context, error) {
                final isPermissionDenied = error.errorCode == MobileScannerErrorCode.permissionDenied;
                return Container(
                  color: Colors.black,
                  padding: const EdgeInsets.symmetric(horizontal: 28),
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: Colors.amber.withValues(alpha: 0.15),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            isPermissionDenied ? Icons.no_photography_rounded : Icons.videocam_off_rounded,
                            color: Colors.amber,
                            size: 38,
                          ),
                        ),
                        const SizedBox(height: 14),
                        Text(
                          isPermissionDenied
                              ? lang.t('Izin Kamera Belum Diaktifkan', 'Camera Permission Required')
                              : lang.t('Menghubungkan Kamera...', 'Connecting Camera...'),
                          style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          isPermissionDenied
                              ? lang.t(
                                  'Aktifkan izin kamera di Pengaturan HP untuk memindai QR, atau gunakan tombol Input Manual di bawah.',
                                  'Enable camera permission in device Settings to scan QR, or use manual entry below.',
                                )
                              : lang.t(
                                  'Kamera sedang diinisialisasi atau mengalami kendala (${error.errorCode.name}). Ketuk tombol coba lagi di bawah.',
                                  'Camera initializing or encountered an issue (${error.errorCode.name}). Tap retry below.',
                                ),
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: Colors.white70, fontSize: 11.5),
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                          ),
                          onPressed: _restartCamera,
                          icon: const Icon(Icons.refresh_rounded, size: 16),
                          label: Text(
                            lang.t('Coba Lagi / Mulai Kamera', 'Retry / Start Camera'),
                            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),

          // Overlay Bingkai Pemindai + Scrim Fokus (Hanya tampil saat kamera aktif berjalan)
          ValueListenableBuilder<MobileScannerState>(
            valueListenable: _controller,
            builder: (context, scannerState, _) {
              final showScanFrame = scannerState.isInitialized && scannerState.error == null;
              return Stack(
                children: [
                  if (showScanFrame)
                    Positioned.fill(
                      child: IgnorePointer(
                        child: CustomPaint(
                          painter: _QrViewfinderPainter(
                            cutoutSize: 236,
                            borderRadius: 20,
                            cornerLength: 28,
                            bracketColor: Colors.white,
                            overlayColor: Colors.black.withValues(alpha: 0.56),
                          ),
                        ),
                      ),
                    ),
                  SafeArea(
                    child: Column(
                      children: [
                        const SizedBox(height: 16),

                        // Petunjuk Atas Ringkas
                        if (showScanFrame)
                          Center(
                            child: Container(
                              margin: const EdgeInsets.symmetric(horizontal: 24),
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                              decoration: BoxDecoration(
                                color: const Color(0xFF0F172A).withValues(alpha: 0.78),
                                borderRadius: BorderRadius.circular(99),
                                border: Border.all(color: Colors.white.withValues(alpha: 0.16)),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(Icons.qr_code_2_rounded, color: Colors.white, size: 16),
                                  const SizedBox(width: 8),
                                  Flexible(
                                    child: Text(
                                      lang.t(
                                        'Arahkan kamera ke stiker QR unit SIGAS',
                                        'Align the SIGAS unit QR sticker inside the frame',
                                      ),
                                      textAlign: TextAlign.center,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),

                        const Spacer(),

                        // Banner status pemrosesan / error inline di atas kontrol bawah
                        if (_isProcessing && _inlineScanError == null)
                          Container(
                            margin: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                            decoration: BoxDecoration(
                              color: const Color(0xFF0F172A).withValues(alpha: 0.88),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                                ),
                                const SizedBox(width: 10),
                                Text(
                                  lang.t('Memverifikasi perangkat QR...', 'Verifying QR device...'),
                                  style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600),
                                ),
                              ],
                            ),
                          )
                        else if (_inlineScanError != null)
                          Container(
                            margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                            decoration: BoxDecoration(
                              color: const Color(0xFF991B1B).withValues(alpha: 0.94),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: Colors.redAccent.shade100),
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.error_outline_rounded, color: Colors.white, size: 18),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    _inlineScanError!,
                                    style: const TextStyle(color: Colors.white, fontSize: 11.5, fontWeight: FontWeight.w600),
                                  ),
                                ),
                              ],
                            ),
                          ),

                        // Kontrol Bawah: Input Manual & Panduan Setup Wi-Fi
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.fromLTRB(20, 12, 20, 22),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Colors.transparent,
                                Colors.black.withValues(alpha: 0.72),
                              ],
                            ),
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              SizedBox(
                                width: double.infinity,
                                height: 46,
                                child: OutlinedButton.icon(
                                  style: OutlinedButton.styleFrom(
                                    backgroundColor: const Color(0xFF0F172A).withValues(alpha: 0.85),
                                    foregroundColor: Colors.white,
                                    side: BorderSide(color: Colors.white.withValues(alpha: 0.24)),
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                                  ),
                                  onPressed: _showManualInputDialog,
                                  icon: const Icon(Icons.pin_rounded, size: 18),
                                  label: Text(
                                    lang.t('Input ID & PIN Manual', 'Enter ID & PIN Manually'),
                                    style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 6),
                              TextButton.icon(
                                style: TextButton.styleFrom(
                                  foregroundColor: Colors.white.withValues(alpha: 0.88),
                                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                ),
                                onPressed: () => WifiSetupWizardDialog.show(context),
                                icon: const Icon(Icons.wifi_rounded, size: 16),
                                label: Text(
                                  lang.t('Unit baru? Panduan hubungkan Wi-Fi alat', 'New unit? View unit Wi-Fi setup guide'),
                                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _QrViewfinderPainter extends CustomPainter {
  final double cutoutSize;
  final double borderRadius;
  final double cornerLength;
  final Color bracketColor;
  final Color overlayColor;

  const _QrViewfinderPainter({
    required this.cutoutSize,
    required this.borderRadius,
    required this.cornerLength,
    required this.bracketColor,
    required this.overlayColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height * 0.45);
    final rect = Rect.fromCenter(center: center, width: cutoutSize, height: cutoutSize);
    final rrect = RRect.fromRectAndRadius(rect, Radius.circular(borderRadius));

    // Area gelap di luar kotak pemindaian
    final fullPath = Path()..addRect(Offset.zero & size);
    final holePath = Path()..addRRect(rrect);
    final scrimPath = Path.combine(PathOperation.difference, fullPath, holePath);
    canvas.drawPath(scrimPath, Paint()..color = overlayColor);

    // 4 sudut L rapi yang menyatu tepat pada radius sudut
    final bracketPaint = Paint()
      ..color = bracketColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.8
      ..strokeCap = StrokeCap.round;

    final r = borderRadius;
    final len = cornerLength;

    // Kiri Atas
    canvas.drawPath(
      Path()
        ..moveTo(rect.left, rect.top + len)
        ..lineTo(rect.left, rect.top + r)
        ..arcToPoint(Offset(rect.left + r, rect.top), radius: Radius.circular(r))
        ..lineTo(rect.left + len, rect.top),
      bracketPaint,
    );
    // Kanan Atas
    canvas.drawPath(
      Path()
        ..moveTo(rect.right - len, rect.top)
        ..lineTo(rect.right - r, rect.top)
        ..arcToPoint(Offset(rect.right, rect.top + r), radius: Radius.circular(r))
        ..lineTo(rect.right, rect.top + len),
      bracketPaint,
    );
    // Kiri Bawah
    canvas.drawPath(
      Path()
        ..moveTo(rect.left, rect.bottom - len)
        ..lineTo(rect.left, rect.bottom - r)
        ..arcToPoint(Offset(rect.left + r, rect.bottom), radius: Radius.circular(r), clockwise: false)
        ..lineTo(rect.left + len, rect.bottom),
      bracketPaint,
    );
    // Kanan Bawah
    canvas.drawPath(
      Path()
        ..moveTo(rect.right - len, rect.bottom)
        ..lineTo(rect.right - r, rect.bottom)
        ..arcToPoint(Offset(rect.right, rect.bottom - r), radius: Radius.circular(r), clockwise: false)
        ..lineTo(rect.right, rect.bottom - len),
      bracketPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _QrViewfinderPainter oldDelegate) =>
      oldDelegate.cutoutSize != cutoutSize ||
      oldDelegate.borderRadius != borderRadius ||
      oldDelegate.cornerLength != cornerLength ||
      oldDelegate.bracketColor != bracketColor ||
      oldDelegate.overlayColor != overlayColor;
}
