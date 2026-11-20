import 'package:flutter/material.dart';
import '../../constants/app_colors.dart';
import '../../constants/app_config.dart';
import '../../services/auth_service.dart';
import '../../services/language_service.dart';

class LoginScreen extends StatefulWidget {
  final AuthService authService;
  final VoidCallback onLoginSuccess;

  const LoginScreen({
    super.key,
    required this.authService,
    required this.onLoginSuccess,
  });

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _fullNameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  bool _isRegisterMode = false;
  bool _obscurePassword = true;
  String? _errorMessage;

  @override
  void dispose() {
    _fullNameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleAuth() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _errorMessage = null);

    final email = _emailController.text.trim();
    final password = _passwordController.text;

    final String? error;
    if (_isRegisterMode) {
      error = await widget.authService.registerWithFullProfile(
        fullName: _fullNameController.text.trim(),
        phoneNumber: _phoneController.text.trim(),
        email: email,
        password: password,
      );
    } else {
      error = await widget.authService.signInWithEmail(email, password);
    }

    if (error == null) {
      widget.onLoginSuccess();
    } else {
      setState(() => _errorMessage = error);
    }
  }

  Future<void> _handleGoogleAuth() async {
    setState(() => _errorMessage = null);
    final error = await widget.authService.signInWithGoogle();
    if (error == null) {
      widget.onLoginSuccess();
    } else if (error != 'Login Google dibatalkan') {
      setState(() => _errorMessage = error);
    }
  }

  void _handleGuestAuth() {
    widget.authService.signInAsGuest();
    widget.onLoginSuccess();
  }

  Future<void> _showForgotPasswordDialog() async {
    final lang = LanguageService.instance;
    final resetEmailController = TextEditingController(text: _emailController.text.trim());
    String? localError;
    bool isSubmitting = false;

    final sentToEmail = await showDialog<String>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
          title: Row(
            children: [
              const Icon(Icons.lock_reset_rounded, color: AppColors.primary),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  lang.t('Reset Kata Sandi', 'Reset Password'),
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                ),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                lang.t(
                  'Masukkan alamat email akun Anda. Kami akan mengirimkan tautan untuk membuat kata sandi baru.',
                  'Enter your account email address. We will send a link to create a new password.',
                ),
                style: const TextStyle(fontSize: 12.5, color: AppColors.textSecondary, height: 1.4),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: resetEmailController,
                keyboardType: TextInputType.emailAddress,
                decoration: InputDecoration(
                  labelText: lang.t('Alamat Email', 'Email Address'),
                  hintText: 'nama@umkm.id',
                  prefixIcon: const Icon(Icons.email_outlined, size: 18),
                  filled: true,
                  fillColor: AppColors.surfaceSubtle,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              if (localError != null) ...[
                const SizedBox(height: 10),
                Text(
                  localError!,
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                    color: AppColors.dangerDark,
                  ),
                ),
              ],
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
                      final targetEmail = resetEmailController.text.trim();
                      if (targetEmail.isEmpty || !targetEmail.contains('@')) {
                        setDialogState(() {
                          localError = lang.t('Masukkan alamat email yang valid.', 'Enter a valid email address.');
                        });
                        return;
                      }
                      setDialogState(() {
                        isSubmitting = true;
                        localError = null;
                      });
                      final err = await widget.authService.sendPasswordResetEmail(targetEmail);
                      if (!ctx.mounted) return;
                      if (err == null) {
                        Navigator.pop(ctx, targetEmail);
                      } else {
                        setDialogState(() {
                          isSubmitting = false;
                          localError = err;
                        });
                      }
                    },
              child: isSubmitting
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                    )
                  : Text(lang.t('Kirim Tautan', 'Send Link'), style: const TextStyle(fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
    );

    resetEmailController.dispose();

    if (sentToEmail != null && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: AppColors.accentDark,
          content: Text(
            lang.t(
              'Tautan reset kata sandi telah dikirim ke $sentToEmail. Periksa kotak masuk atau folder spam.',
              'Password reset link sent to $sentToEmail. Please check your inbox or spam folder.',
            ),
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final lang = LanguageService.instance;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Tombol Pilihan Bahasa (ID / EN)
                  Align(
                    alignment: Alignment.topRight,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(20),
                      onTap: () => setState(() => LanguageService.instance.toggle()),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceSubtle,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.language_rounded, size: 14, color: AppColors.primary),
                            const SizedBox(width: 5),
                            Text(
                              LanguageService.instance.isEnglish ? 'EN (English)' : 'ID (Indonesia)',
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
                  const SizedBox(height: 10),

                  // Logo & Brand Header
                  ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: Image.asset(
                      'assets/images/sigas_logo.png',
                      width: 80,
                      height: 80,
                      fit: BoxFit.contain,
                      errorBuilder: (context, error, stackTrace) => Container(
                        width: 80,
                        height: 80,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [AppColors.primary, AppColors.primaryDark],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Center(
                          child: Icon(Icons.shield_outlined, size: 38, color: Colors.white),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    AppConfig.appName,
                    style: const TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                      letterSpacing: -0.5,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    LanguageService.instance.t(
                      'Pusat Pemantauan & Keselamatan Dapur UMKM',
                      'SME Kitchen Gas Safety & Monitoring Platform',
                    ),
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Card Form Autentikasi
                  Container(
                    padding: const EdgeInsets.all(22),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: AppColors.glassBorder),
                    ),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // Tab Pilihan: Masuk / Daftar
                          Container(
                            padding: const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              color: AppColors.surfaceSubtle,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: GestureDetector(
                                    onTap: () => setState(() {
                                      _isRegisterMode = false;
                                      _errorMessage = null;
                                    }),
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(vertical: 9),
                                      decoration: BoxDecoration(
                                        color: !_isRegisterMode ? AppColors.surfaceElevated : Colors.transparent,
                                        borderRadius: BorderRadius.circular(9),
                                        boxShadow: !_isRegisterMode
                                            ? [
                                                BoxShadow(
                                                  color: Colors.black.withValues(alpha: 0.15),
                                                  blurRadius: 4,
                                                )
                                              ]
                                            : null,
                                      ),
                                      child: Center(
                                        child: Text(
                                          LanguageService.instance.t('Masuk Akun', 'Sign In'),
                                          style: TextStyle(
                                            fontSize: 13,
                                            fontWeight: !_isRegisterMode
                                                ? FontWeight.w700
                                                : FontWeight.w500,
                                            color: !_isRegisterMode
                                                ? AppColors.primaryAccent
                                                : AppColors.textMuted,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                Expanded(
                                  child: GestureDetector(
                                    onTap: () => setState(() {
                                      _isRegisterMode = true;
                                      _errorMessage = null;
                                    }),
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(vertical: 9),
                                      decoration: BoxDecoration(
                                        color: _isRegisterMode ? AppColors.surfaceElevated : Colors.transparent,
                                        borderRadius: BorderRadius.circular(9),
                                        boxShadow: _isRegisterMode
                                            ? [
                                                BoxShadow(
                                                  color: Colors.black.withValues(alpha: 0.15),
                                                  blurRadius: 4,
                                                )
                                              ]
                                            : null,
                                      ),
                                      child: Center(
                                        child: Text(
                                          LanguageService.instance.t('Daftar Baru', 'Register'),
                                          style: TextStyle(
                                            fontSize: 13,
                                            fontWeight: _isRegisterMode
                                                ? FontWeight.w700
                                                : FontWeight.w500,
                                            color: _isRegisterMode
                                                ? AppColors.primaryAccent
                                                : AppColors.textMuted,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 18),

                          // Pesan Error jika ada
                          if (_errorMessage != null) ...[
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: AppColors.dangerSubtle,
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(color: AppColors.dangerBorder),
                              ),
                              child: Row(
                                children: [
                                  const Icon(Icons.error_outline_rounded,
                                      size: 18, color: AppColors.danger),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      _errorMessage!,
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: AppColors.dangerDark,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 14),
                          ],

                          // Field Nama Lengkap (Khusus Mode Daftar)
                          if (_isRegisterMode) ...[
                            TextFormField(
                              controller: _fullNameController,
                              keyboardType: TextInputType.name,
                              decoration: InputDecoration(
                                labelText: lang.t('Nama Lengkap Pemilik', 'Full Name'),
                                hintText: lang.t('Contoh: Budi Santoso', 'e.g. John Doe'),
                                prefixIcon: const Icon(Icons.person_outline_rounded, size: 20),
                                filled: true,
                                fillColor: AppColors.surfaceSubtle,
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: BorderSide.none,
                                ),
                                contentPadding:
                                    const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
                              ),
                              validator: (v) {
                                if (!_isRegisterMode) return null;
                                if (v == null || v.trim().isEmpty) return lang.t('Nama lengkap wajib diisi', 'Full name is required');
                                return null;
                              },
                            ),
                            const SizedBox(height: 12),

                            // Field Nomor WhatsApp
                            TextFormField(
                              controller: _phoneController,
                              keyboardType: TextInputType.phone,
                              decoration: InputDecoration(
                                labelText: lang.t('Nomor WhatsApp / HP', 'WhatsApp / Phone Number'),
                                hintText: '0812-3456-7890',
                                prefixIcon: const Icon(Icons.phone_outlined, size: 20),
                                filled: true,
                                fillColor: AppColors.surfaceSubtle,
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: BorderSide.none,
                                ),
                                contentPadding:
                                    const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
                              ),
                              validator: (v) {
                                if (!_isRegisterMode) return null;
                                if (v == null || v.trim().isEmpty) return lang.t('Nomor WhatsApp wajib diisi', 'WhatsApp number is required');
                                if (v.trim().length < 9) return lang.t('Nomor HP minimal 9 digit', 'Phone number must be at least 9 digits');
                                return null;
                              },
                            ),
                            const SizedBox(height: 12),
                          ],

                          // Field Email
                          TextFormField(
                            controller: _emailController,
                            keyboardType: TextInputType.emailAddress,
                            decoration: InputDecoration(
                              labelText: lang.t('Alamat Email', 'Email Address'),
                              hintText: 'nama@umkm.id',
                              prefixIcon: const Icon(Icons.email_outlined, size: 20),
                              filled: true,
                              fillColor: AppColors.surfaceSubtle,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide.none,
                              ),
                              contentPadding:
                                  const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
                            ),
                            validator: (v) {
                              if (v == null || v.isEmpty) return lang.t('Email wajib diisi', 'Email is required');
                              if (!v.contains('@')) return lang.t('Format email tidak valid', 'Invalid email address');
                              return null;
                            },
                          ),
                          const SizedBox(height: 12),

                          // Field Password
                          TextFormField(
                            controller: _passwordController,
                            obscureText: _obscurePassword,
                            decoration: InputDecoration(
                              labelText: lang.t('Kata Sandi', 'Password'),
                              prefixIcon: const Icon(Icons.lock_outline_rounded, size: 20),
                              suffixIcon: IconButton(
                                icon: Icon(
                                  _obscurePassword
                                      ? Icons.visibility_outlined
                                      : Icons.visibility_off_outlined,
                                  size: 20,
                                ),
                                onPressed: () =>
                                    setState(() => _obscurePassword = !_obscurePassword),
                              ),
                              filled: true,
                              fillColor: AppColors.surfaceSubtle,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide.none,
                              ),
                              contentPadding:
                                  const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
                            ),
                            validator: (v) {
                              if (v == null || v.isEmpty) return lang.t('Kata sandi wajib diisi', 'Password is required');
                              if (v.length < 6) return lang.t('Minimal 6 karakter', 'Minimum 6 characters');
                              return null;
                            },
                          ),
                          if (!_isRegisterMode)
                            Align(
                              alignment: Alignment.centerRight,
                              child: TextButton(
                                style: TextButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                                  minimumSize: Size.zero,
                                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                ),
                                onPressed: widget.authService.isLoading ? null : _showForgotPasswordDialog,
                                child: Text(
                                  lang.t('Lupa Kata Sandi?', 'Forgot Password?'),
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.primaryAccent,
                                  ),
                                ),
                              ),
                            ),
                          const SizedBox(height: 16),

                          // Tombol Aksi Masuk / Daftar
                          SizedBox(
                            height: 48,
                            child: ElevatedButton(
                              onPressed: widget.authService.isLoading ? null : _handleAuth,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.primary,
                                foregroundColor: Colors.white,
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              child: widget.authService.isLoading
                                  ? const SizedBox(
                                      width: 22,
                                      height: 22,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2.5,
                                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                      ),
                                    )
                                  : Text(
                                      _isRegisterMode
                                          ? LanguageService.instance.t('Daftar Akun Pengelola', 'Create Business Account')
                                          : LanguageService.instance.t('Masuk ke Sistem', 'Sign In to System'),
                                      style: const TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                            ),
                          ),
                          if (_isRegisterMode) ...[
                            const SizedBox(height: 8),
                            Text(
                              LanguageService.instance.t(
                                '📧 Tautan verifikasi resmi Google akan dikirimkan ke email Anda untuk aktivasi akun nyata.',
                                '📧 Official verification link will be sent to your email to activate your account.',
                              ),
                              textAlign: TextAlign.center,
                              style: const TextStyle(fontSize: 11, color: AppColors.textMuted),
                            ),
                          ],
                          const SizedBox(height: 16),

                          // Pemisah Atau
                          Row(
                            children: [
                              const Expanded(child: Divider(color: AppColors.border)),
                              Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 12),
                                child: Text(
                                  LanguageService.instance.t('ATAU', 'OR'),
                                  style: const TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.textMuted,
                                  ),
                                ),
                              ),
                              const Expanded(child: Divider(color: AppColors.border)),
                            ],
                          ),
                          const SizedBox(height: 16),

                          // Tombol Masuk dengan Google
                          SizedBox(
                            height: 48,
                            child: OutlinedButton(
                              onPressed: widget.authService.isLoading ? null : _handleGoogleAuth,
                              style: OutlinedButton.styleFrom(
                                side: const BorderSide(color: AppColors.glassBorder),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                backgroundColor: AppColors.surfaceSubtle,
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Image.asset(
                                    'assets/images/google_logo.png',
                                    width: 22,
                                    height: 22,
                                    errorBuilder: (context, error, stackTrace) => const Icon(
                                      Icons.g_mobiledata_rounded,
                                      size: 28,
                                      color: Color(0xFFEA4335),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Flexible(
                                    child: Text(
                                      LanguageService.instance.t('Lanjutkan dengan Akun Google', 'Continue with Google Account'),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.textPrimary,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),

                  // Tombol Masuk Mode Tamu
                  TextButton.icon(
                    onPressed: _handleGuestAuth,
                    icon: const Icon(Icons.storefront_outlined, size: 16, color: AppColors.primary),
                    label: Text(
                      LanguageService.instance.t('Masuk Sebagai Tamu (Tanpa Akun)', 'Continue as Guest (No Account)'),
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textSecondary,
                      ),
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
