import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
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
                          'PIN Keamanan 6 digit tertera pada stiker fisik di bawah casing alat (PIN default: 123456).',
                          '6-digit Security PIN is on the physical sticker under device casing (default: 123456).',
                        ),
                        style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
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
                  hintText: 'Default: 123456',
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
                        'PIN tertera pada stiker di bagian bawah alat atau dokumen garansi resmi.',
                        'PIN is printed on the sticker below device or official warranty card.',
                      ),
                      style: const TextStyle(fontSize: 11, color: AppColors.textMuted),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 12),

              // Chip Isi Cepat Unit Siap Pakai U-07
              InkWell(
                onTap: () {
                  setDialogState(() {
                    idController.text = 'U-07';
                    pinController.text = '127127';
                  });
                },
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                  decoration: BoxDecoration(
                    color: AppColors.primarySubtle,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppColors.primary.withValues(alpha: 0.25)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.kitchen_rounded, size: 15, color: AppColors.primary),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          lang.t('Isi Cepat Unit Siap Pakai (ID: U-07 • PIN: 127127)', 'Quick Fill Ready Unit (ID: U-07 • PIN: 127127)'),
                          style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold, color: AppColors.primaryDark),
                        ),
                      ),
                      const Icon(Icons.arrow_forward_ios_rounded, size: 11, color: AppColors.primary),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 8),

              // Pintasan Wizard Setup Wi-Fi Unit Baru (SIGAS-Setup / 192.168.4.1)
              InkWell(
                onTap: () => WifiSetupWizardDialog.show(ctx),
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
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
                            'Panduan Setup Wi-Fi Alat Baru (SIGAS-Setup / 192.168.4.1)',
                            'New Unit Wi-Fi Setup Guide (SIGAS-Setup / 192.168.4.1)',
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
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: Text(
          lang.t('Pindai QR Perangkat', 'Scan Device QR'),
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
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
            icon: const Icon(Icons.flip_camera_ios_rounded),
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

          // Overlay Bingkai Pemindai (Hanya tampil saat kamera aktif berjalan)
          SafeArea(
            child: ValueListenableBuilder<MobileScannerState>(
              valueListenable: _controller,
              builder: (context, scannerState, _) {
                final showScanFrame = scannerState.isInitialized && scannerState.error == null;
                return Column(
                  children: [
                    const SizedBox(height: 18),

                    // Chip Petunjuk Atas
                    if (showScanFrame)
                      Container(
                        margin: const EdgeInsets.symmetric(horizontal: 24),
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.65),
                          borderRadius: BorderRadius.circular(30),
                          border: Border.all(color: Colors.white24),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.qr_code_scanner_rounded, color: AppColors.primaryAccent, size: 18),
                            const SizedBox(width: 8),
                            Flexible(
                              child: Text(
                                lang.t('Arahkan kamera ke QR Code unit fisik SIGAS', 'Point camera at physical SIGAS QR code'),
                                style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600),
                              ),
                            ),
                          ],
                        ),
                      ),

                    // Kotak Reticle Target di Tengah Area Pandang
                    Expanded(
                      child: showScanFrame
                          ? IgnorePointer(
                              child: Center(
                                child: Container(
                                  width: 250,
                                  height: 250,
                                  decoration: BoxDecoration(
                                    border: Border.all(color: AppColors.primaryAccent, width: 2.5),
                                    borderRadius: BorderRadius.circular(24),
                                    boxShadow: [
                                      BoxShadow(
                                        color: AppColors.primaryAccent.withValues(alpha: 0.25),
                                        blurRadius: 24,
                                        spreadRadius: 2,
                                      ),
                                    ],
                                  ),
                                  child: Stack(
                                    children: [
                                      Positioned(
                                        top: 0,
                                        left: 0,
                                        child: Container(
                                          width: 28,
                                          height: 28,
                                          decoration: const BoxDecoration(
                                            border: Border(
                                              top: BorderSide(color: Colors.white, width: 4),
                                              left: BorderSide(color: Colors.white, width: 4),
                                            ),
                                            borderRadius: BorderRadius.only(topLeft: Radius.circular(22)),
                                          ),
                                        ),
                                      ),
                                      Positioned(
                                        top: 0,
                                        right: 0,
                                        child: Container(
                                          width: 28,
                                          height: 28,
                                          decoration: const BoxDecoration(
                                            border: Border(
                                              top: BorderSide(color: Colors.white, width: 4),
                                              right: BorderSide(color: Colors.white, width: 4),
                                            ),
                                            borderRadius: BorderRadius.only(topRight: Radius.circular(22)),
                                          ),
                                        ),
                                      ),
                                      Positioned(
                                        bottom: 0,
                                        left: 0,
                                        child: Container(
                                          width: 28,
                                          height: 28,
                                          decoration: const BoxDecoration(
                                            border: Border(
                                              bottom: BorderSide(color: Colors.white, width: 4),
                                              left: BorderSide(color: Colors.white, width: 4),
                                            ),
                                            borderRadius: BorderRadius.only(bottomLeft: Radius.circular(22)),
                                          ),
                                        ),
                                      ),
                                      Positioned(
                                        bottom: 0,
                                        right: 0,
                                        child: Container(
                                          width: 28,
                                          height: 28,
                                          decoration: const BoxDecoration(
                                            border: Border(
                                              bottom: BorderSide(color: Colors.white, width: 4),
                                              right: BorderSide(color: Colors.white, width: 4),
                                            ),
                                            borderRadius: BorderRadius.only(bottomRight: Radius.circular(22)),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            )
                          : const SizedBox.shrink(),
                    ),

                    // Banner status pemrosesan / error inline di atas tombol manual
                    if (_isProcessing && _inlineScanError == null)
                      Container(
                        margin: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.78),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppColors.primaryAccent.withValues(alpha: 0.7)),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.primaryAccent),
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
                        margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                        decoration: BoxDecoration(
                          color: const Color(0xFF991B1B).withValues(alpha: 0.92),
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

                    // Tombol Input Manual & Setup Wi-Fi Unit Baru di Bagian Bawah
                    Padding(
                      padding: const EdgeInsets.only(bottom: 24, left: 24, right: 24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          TextButton.icon(
                            style: TextButton.styleFrom(
                              backgroundColor: Colors.black.withValues(alpha: 0.65),
                              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                                side: const BorderSide(color: Colors.white24),
                              ),
                            ),
                            onPressed: _showManualInputDialog,
                            icon: const Icon(Icons.pin_rounded, size: 18, color: Colors.white),
                            label: Text(
                              lang.t('Input ID & PIN Keamanan Manual', 'Manual Device ID & PIN Entry'),
                              style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w700),
                            ),
                          ),
                          const SizedBox(height: 8),
                          TextButton.icon(
                            style: TextButton.styleFrom(
                              backgroundColor: AppColors.primaryDark.withValues(alpha: 0.8),
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                                side: BorderSide(color: Colors.white.withValues(alpha: 0.25)),
                              ),
                            ),
                            onPressed: () => WifiSetupWizardDialog.show(context),
                            icon: const Icon(Icons.wifi_tethering_rounded, size: 16, color: Colors.white),
                            label: Text(
                              lang.t('Setup Wi-Fi Unit Baru (192.168.4.1)', 'New Unit Wi-Fi Setup (192.168.4.1)'),
                              style: const TextStyle(color: Colors.white, fontSize: 11.5, fontWeight: FontWeight.w700),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
