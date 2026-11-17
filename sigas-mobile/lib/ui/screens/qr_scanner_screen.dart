import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import '../../constants/app_colors.dart';
import '../../services/sigas_service.dart';

/// Layar Pindai QR & Verifikasi PIN Keamanan Perangkat SIGAS
class QrScannerScreen extends StatefulWidget {
  final SigasService sigasService;

  const QrScannerScreen({
    super.key,
    required this.sigasService,
  });

  @override
  State<QrScannerScreen> createState() => _QrScannerScreenState();
}

class _QrScannerScreenState extends State<QrScannerScreen> with WidgetsBindingObserver {
  final MobileScannerController _controller = MobileScannerController(
    detectionSpeed: DetectionSpeed.noDuplicates,
    facing: CameraFacing.back,
    torchEnabled: false,
  );

  bool _isProcessing = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _startCameraExplicitly();
    });
  }

  Future<void> _startCameraExplicitly() async {
    try {
      await _controller.start();
      if (mounted) setState(() {});
    } catch (e) {
      debugPrint('Error starting camera: $e');
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    switch (state) {
      case AppLifecycleState.resumed:
        _restartCamera();
        break;
      case AppLifecycleState.inactive:
      case AppLifecycleState.paused:
        _controller.stop();
        break;
      default:
        break;
    }
  }

  Future<void> _restartCamera() async {
    try {
      await _controller.stop();
    } catch (_) {}
    if (mounted) {
      try {
        await _controller.start();
      } catch (_) {}
      if (mounted) setState(() {});
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _controller.dispose();
    super.dispose();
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
    setState(() => _isProcessing = true);

    String deviceId = code.trim();
    String? pin;

    // 1. Coba parsing jika isi QR berupa JSON
    try {
      if (code.startsWith('{') && code.endsWith('}')) {
        final data = jsonDecode(code);
        if (data is Map) {
          deviceId = data['device_id']?.toString() ?? data['id']?.toString() ?? deviceId;
          pin = data['pin']?.toString() ?? data['password']?.toString();
        }
      } else if (code.contains(':')) {
        // Format DELIMITED: SIGAS:U-01:123456 atau U-01:123456
        final parts = code.split(':');
        if (parts.length >= 3) {
          deviceId = parts[1].trim();
          pin = parts[2].trim();
        } else if (parts.length == 2) {
          deviceId = parts[0].trim();
          pin = parts[1].trim();
        }
      }
    } catch (_) {}

    // Normalisasi format ID (misal U01 -> U-01)
    deviceId = _normalizeDeviceId(deviceId);

    // Jika di dalam QR sudah tercantum PIN resmi
    if (pin != null && pin.isNotEmpty) {
      final error = await widget.sigasService.pairDeviceWithPin(deviceId, pin);
      if (!mounted) return;

      if (error == null) {
        Future.delayed(const Duration(milliseconds: 600), () {
          if (mounted) Navigator.pop(context, deviceId);
        });
      } else {
        widget.sigasService.showToast('Gagal Pairing', error, type: 'danger');
        setState(() => _isProcessing = false);
      }
    } else {
      // Jika QR hanya berisi ID, minta user memasukkan PIN keamanan
      if (mounted) {
        _showPinVerifyModal(deviceId);
      }
    }
  }

  String _normalizeDeviceId(String raw) {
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

  /// Modal Verifikasi PIN jika QR Code hanya memuat ID Perangkat
  void _showPinVerifyModal(String deviceId) {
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
                          'Verifikasi PIN Unit $deviceId',
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AppColors.textPrimary),
                        ),
                        const SizedBox(height: 2),
                        const Text(
                          'Masukkan PIN keamanan fisik untuk pairing',
                          style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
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
                child: const Row(
                  children: [
                    Icon(Icons.info_outline_rounded, size: 16, color: AppColors.infoDark),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'PIN Keamanan 6 digit tertera pada stiker fisik di bawah casing alat (PIN default: 123456).',
                        style: TextStyle(fontSize: 11, color: AppColors.textSecondary),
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
                  labelText: 'PIN Keamanan (6 Digit)',
                  hintText: 'Masukkan 6 angka PIN',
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
                            setModalState(() => localError = 'PIN keamanan harus 6 digit angka.');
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
                      : const Text('Verifikasi & Hubungkan', style: TextStyle(fontWeight: FontWeight.w800)),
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
          title: const Row(
            children: [
              Icon(Icons.link_rounded, color: AppColors.primary, size: 24),
              SizedBox(width: 8),
              Text('Hubungkan Perangkat', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Masukkan ID Unit dan PIN Keamanan fisik alat untuk menghubungkan pengaman dapur ke akun Anda:',
                style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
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
                  labelText: 'ID Perangkat',
                  hintText: 'Contoh: U-01',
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
                  labelText: 'PIN Keamanan (6 Digit)',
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
              const Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.info_outline, size: 14, color: AppColors.textMuted),
                  SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      'PIN tertera pada stiker di bagian bawah alat atau dokumen garansi resmi.',
                      style: TextStyle(fontSize: 11, color: AppColors.textMuted),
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
                  child: const Row(
                    children: [
                      Icon(Icons.kitchen_rounded, size: 15, color: AppColors.primary),
                      SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Isi Cepat Unit Siap Pakai (ID: U-07 • PIN: 127127)',
                          style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold, color: AppColors.primaryDark),
                        ),
                      ),
                      Icon(Icons.arrow_forward_ios_rounded, size: 11, color: AppColors.primary),
                    ],
                  ),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: isSubmitting ? null : () => Navigator.pop(ctx),
              child: const Text('Batal', style: TextStyle(color: AppColors.textMuted)),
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
                        setDialogState(() => localError = 'ID perangkat tidak boleh kosong.');
                        return;
                      }
                      if (pin.length < 6) {
                        setDialogState(() => localError = 'PIN keamanan harus 6 digit.');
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
                  : const Text('Hubungkan', style: TextStyle(fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: const Text(
          'Pindai QR Perangkat',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        ),
        actions: [
          ValueListenableBuilder<MobileScannerState>(
            valueListenable: _controller,
            builder: (context, state, child) {
              final isTorchOn = state.torchState == TorchState.on;
              return IconButton(
                tooltip: isTorchOn ? 'Matikan Senter' : 'Nyalakan Senter',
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
            tooltip: 'Putar Kamera',
            icon: const Icon(Icons.flip_camera_ios_rounded),
            onPressed: () => _controller.switchCamera(),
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
              errorBuilder: (context, error, child) {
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
                          isPermissionDenied ? 'Izin Kamera Belum Diaktifkan' : 'Menghubungkan Kamera...',
                          style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          isPermissionDenied
                              ? 'Aktifkan izin kamera di Pengaturan HP untuk memindai QR, atau gunakan tombol Input Manual di bawah.'
                              : 'Kamera sedang diinisialisasi atau mengalami kendala (${error.errorCode.name}). Ketuk tombol coba lagi di bawah.',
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
                          label: const Text('Coba Lagi / Mulai Kamera', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),

          // Overlay Bingkai Pemindai (Tepat di Tengah Layar)
          SafeArea(
            child: Column(
              children: [
                const SizedBox(height: 18),

                // Chip Petunjuk Atas
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 24),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.65),
                    borderRadius: BorderRadius.circular(30),
                    border: Border.all(color: Colors.white24),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.qr_code_scanner_rounded, color: AppColors.primaryAccent, size: 18),
                      SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          'Arahkan kamera ke QR Code unit fisik SIGAS',
                          style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600),
                        ),
                      ),
                    ],
                  ),
                ),

                // Kotak Reticle Target di Tengah Area Pandang
                Expanded(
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
                ),

                // Tombol Input Manual di Bagian Bawah
                Padding(
                  padding: const EdgeInsets.only(bottom: 24, left: 24, right: 24),
                  child: TextButton.icon(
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
                    label: const Text(
                      'Input ID & PIN Keamanan Manual',
                      style: TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w700),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
