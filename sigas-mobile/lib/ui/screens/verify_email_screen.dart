import 'dart:async';
import 'package:flutter/material.dart';
import '../../constants/app_colors.dart';
import '../../services/auth_service.dart';

/// Layar Verifikasi Email Asli (Firebase Email Verification)
/// Memastikan akun yang didaftarkan nyata dan dimiliki oleh pelaku usaha kuliner
class VerifyEmailScreen extends StatefulWidget {
  final AuthService authService;
  final VoidCallback onVerified;

  const VerifyEmailScreen({
    super.key,
    required this.authService,
    required this.onVerified,
  });

  @override
  State<VerifyEmailScreen> createState() => _VerifyEmailScreenState();
}

class _VerifyEmailScreenState extends State<VerifyEmailScreen> {
  Timer? _timer;
  bool _isChecking = false;
  bool _isSending = false;
  String? _statusMessage;
  bool _isError = false;

  // Cooldown timer untuk resend email
  int _cooldownSeconds = 30;
  Timer? _cooldownTimer;

  @override
  void initState() {
    super.initState();
    _startCooldown();
    // Otomatis cek status verifikasi setiap 3.5 detik
    _timer = Timer.periodic(const Duration(milliseconds: 3500), (_) {
      _autoCheckVerification();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _cooldownTimer?.cancel();
    super.dispose();
  }

  void _startCooldown() {
    setState(() => _cooldownSeconds = 30);
    _cooldownTimer?.cancel();
    _cooldownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_cooldownSeconds > 0) {
        setState(() => _cooldownSeconds--);
      } else {
        timer.cancel();
      }
    });
  }

  Future<void> _autoCheckVerification() async {
    final verified = await widget.authService.checkEmailVerified();
    if (verified && mounted) {
      _timer?.cancel();
      _cooldownTimer?.cancel();
      widget.onVerified();
    }
  }

  Future<void> _manualCheck() async {
    setState(() {
      _isChecking = true;
      _statusMessage = null;
    });

    final verified = await widget.authService.checkEmailVerified();
    if (!mounted) return;

    if (verified) {
      _timer?.cancel();
      _cooldownTimer?.cancel();
      widget.onVerified();
    } else {
      setState(() {
        _isChecking = false;
        _isError = true;
        _statusMessage = 'Email belum terverifikasi. Pastikan Anda sudah membuka tautan di inbox atau spam email.';
      });
    }
  }

  Future<void> _resendVerificationEmail() async {
    if (_cooldownSeconds > 0 || _isSending) return;

    setState(() {
      _isSending = true;
      _statusMessage = null;
      _isError = false;
    });

    final error = await widget.authService.sendEmailVerification();
    if (!mounted) return;

    setState(() {
      _isSending = false;
      if (error == null) {
        _isError = false;
        _statusMessage = 'Link verifikasi baru telah dikirimkan ke email Anda!';
        _startCooldown();
      } else {
        _isError = true;
        _statusMessage = error;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final email = widget.authService.currentUser?.email ?? 'email Anda';

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Badge Keamanan Akun
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppColors.primarySubtle,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: AppColors.primaryLight),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.mark_email_read_rounded, size: 16, color: AppColors.primary),
                        SizedBox(width: 6),
                        Text(
                          'Verifikasi Akun Pengelola Usaha',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: AppColors.primaryDark,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Icon Amplop Surat Besar dengan Efek Gradient Reassuring
                  Container(
                    width: 100,
                    height: 100,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFFE8F5E9), Color(0xFFC8E6C9)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primary.withValues(alpha: 0.15),
                          blurRadius: 20,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: const Center(
                      child: Icon(
                        Icons.forward_to_inbox_rounded,
                        size: 50,
                        color: AppColors.primaryDark,
                      ),
                    ),
                  ),

                  const SizedBox(height: 24),

                  const Text(
                    'Periksa Kotak Masuk Email',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w900,
                      letterSpacing: -0.5,
                      color: AppColors.textPrimary,
                    ),
                  ),

                  const SizedBox(height: 8),

                  const Text(
                    'Kami telah mengirimkan tautan aktivasi resmi ke alamat email berikut:',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 13,
                      color: AppColors.textSecondary,
                      height: 1.4,
                    ),
                  ),

                  const SizedBox(height: 12),

                  // Email Pill Highlight
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.primaryLight),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.email_outlined, size: 16, color: AppColors.primary),
                        const SizedBox(width: 8),
                        Flexible(
                          child: Text(
                            email,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Status Message Banner (Success / Error)
                  if (_statusMessage != null) ...[
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      decoration: BoxDecoration(
                        color: _isError ? AppColors.dangerLight : AppColors.primaryLight,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: _isError ? AppColors.dangerBorder : const Color(0xFFA7F3D0),
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            _isError ? Icons.error_outline_rounded : Icons.check_circle_outline_rounded,
                            size: 18,
                            color: _isError ? AppColors.dangerDark : AppColors.primaryDark,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              _statusMessage!,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: _isError ? AppColors.dangerDark : AppColors.primaryDark,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),
                  ],

                  // Petunjuk Kotak Masuk
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.info_outline_rounded, size: 16, color: AppColors.infoDark),
                            SizedBox(width: 8),
                            Text(
                              'Panduan Verifikasi:',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 10),
                        Text(
                          '1. Buka aplikasi Gmail atau email di perangkat Anda.\n'
                          '2. Cari email masuk dari "Firebase / SIGAS".\n'
                          '3. Klik tautan verifikasi yang tercantum di dalam email.\n'
                          '4. Jika tidak ada di Kotak Masuk, mohon periksa folder Spam / Promosi.',
                          style: TextStyle(fontSize: 12, color: AppColors.textSecondary, height: 1.5),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Tombol Cek Manual
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      onPressed: _isChecking ? null : _manualCheck,
                      icon: _isChecking
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                            )
                          : const Icon(Icons.refresh_rounded, size: 20),
                      label: Text(
                        _isChecking ? 'Memeriksa Verifikasi...' : 'Saya Sudah Klik Link di Email',
                        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800),
                      ),
                    ),
                  ),

                  const SizedBox(height: 12),

                  // Tombol Kirim Ulang Email
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.textPrimary,
                        side: const BorderSide(color: AppColors.border, width: 1.5),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      onPressed: (_cooldownSeconds == 0 && !_isSending)
                          ? _resendVerificationEmail
                          : null,
                      icon: _isSending
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.primary),
                            )
                          : const Icon(Icons.send_rounded, size: 16, color: AppColors.primaryDark),
                      label: Text(
                        _cooldownSeconds > 0
                            ? 'Kirim Ulang Email ($_cooldownSeconds dtk)'
                            : 'Kirim Ulang Email Verifikasi',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: _cooldownSeconds > 0 ? AppColors.textMuted : AppColors.textPrimary,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Tombol Logout / Ganti Akun
                  TextButton.icon(
                    style: TextButton.styleFrom(foregroundColor: AppColors.textMuted),
                    onPressed: () async {
                      _timer?.cancel();
                      _cooldownTimer?.cancel();
                      await widget.authService.signOut();
                    },
                    icon: const Icon(Icons.arrow_back_rounded, size: 16),
                    label: const Text(
                      'Kembali ke Halaman Masuk / Ganti Akun',
                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
