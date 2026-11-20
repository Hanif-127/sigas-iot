import 'dart:async';
import 'dart:convert';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../constants/app_config.dart';
import '../models/user_profile.dart';
import 'language_service.dart';

/// Service Autentikasi Pengguna & Profil Usaha SIGAS
class AuthService extends ChangeNotifier {
  static const String _prefExplicitSignedOut = 'sigas_explicit_signed_out';
  static const String _prefGuestSession = 'sigas_guest_session';
  static const String _prefCachedProfilePrefix = 'sigas_cached_profile_';

  final bool enableFirebase;
  final Future<String> Function(String email)? emailLookupOverride;
  late final FirebaseAuth? _auth;
  late final GoogleSignIn? _googleSignIn;
  FirebaseDatabase? _db;
  StreamSubscription<User?>? _authSub;

  User? _currentUser;
  UserProfile? _userProfile;
  bool _isGuest = false;
  bool _isLoading = false;
  bool _isAuthReady = false;
  bool _isProfileLoaded = false;
  Future<void>? _initFuture;

  @visibleForTesting
  bool? testHasPasswordProviderOverride;
  @visibleForTesting
  bool? testIsGoogleUserOverride;
  @visibleForTesting
  UserProfile? testProfileOverride;

  User? get currentUser => _currentUser;
  UserProfile? get userProfile => (!enableFirebase && testProfileOverride != null)
      ? testProfileOverride
      : _userProfile;
  bool get isGuest => _isGuest;
  bool get isLoading => _isLoading;
  bool get isAuthReady => _isAuthReady;
  bool get isProfileLoaded => _isGuest || _isProfileLoaded;
  bool get isAuthenticated => _currentUser != null || _isGuest || (!enableFirebase && testProfileOverride != null);
  bool get isProfileComplete => _isGuest || (userProfile?.isProfileComplete ?? false);

  bool get isGoogleUser {
    if (!enableFirebase && testIsGoogleUserOverride != null) {
      return testIsGoogleUserOverride!;
    }
    return _currentUser?.providerData.any((p) => p.providerId == 'google.com') ?? false;
  }

  bool get hasPasswordProvider {
    if (!enableFirebase && testHasPasswordProviderOverride != null) {
      return testHasPasswordProviderOverride!;
    }
    return _currentUser?.providerData.any((p) => p.providerId == 'password') ?? false;
  }

  bool get isEmailVerified {
    if (_isGuest) return true;
    if (_currentUser == null) return false;
    // Akun yang login via Google otomatis sudah terverifikasi emailnya
    if (isGoogleUser) return true;
    return _currentUser!.emailVerified;
  }

  String get displayName {
    if (_isGuest) return _userProfile?.fullName ?? 'Pengelola Kios';
    final profileName = userProfile?.fullName.trim() ?? '';
    if (profileName.isNotEmpty) return profileName;
    return _currentUser?.displayName ??
        _currentUser?.email?.split('@').first ??
        'Pengelola Kios';
  }

  String get email {
    if (_isGuest) return 'tamu@sigas.id';
    final profileEmail = userProfile?.email.trim() ?? '';
    if (profileEmail.isNotEmpty && _currentUser == null) return profileEmail;
    return _currentUser?.email ?? 'Tidak ada email';
  }

  String? get photoUrl => _currentUser?.photoURL;

  AuthService({this.enableFirebase = true, this.emailLookupOverride}) {
    if (enableFirebase) {
      final auth = FirebaseAuth.instance;
      _auth = auth;
      _googleSignIn = GoogleSignIn(
        serverClientId: '658686453379-o9b05jok7pp355nf08obln57qmdv3h2l.apps.googleusercontent.com',
      );
      _initDatabase();
      _currentUser = auth.currentUser;
      _authSub = auth.authStateChanges().listen((user) async {
        _currentUser = user;
        if (user != null) {
          _isGuest = false;
          await _restoreCachedProfile(user.uid);
          await _loadUserProfile(user.uid);
        } else if (!_isGuest) {
          _userProfile = null;
          _isProfileLoaded = true;
        }
        notifyListeners();
      });
    } else {
      _auth = null;
      _googleSignIn = null;
    }
  }

  @visibleForTesting
  static String emailLookupKey(String email) {
    final bytes = utf8.encode(email.trim().toLowerCase());
    int h1 = 0x811c9dc5;
    int h2 = 5381;
    for (final b in bytes) {
      h1 ^= b;
      h1 = (h1 * 0x01000193) & 0xFFFFFFFF;
      h2 = ((h2 << 5) + h2 + b) & 0xFFFFFFFF;
    }
    return '${h1.toRadixString(16).padLeft(8, '0')}_${h2.toRadixString(16).padLeft(8, '0')}_${bytes.length}';
  }

  /// Pulihkan sesi login tersimpan (Firebase Email / Google / Mode Tamu) saat app dibuka ulang
  Future<void> initialize() {
    if (_isAuthReady) return Future.value();
    return _initFuture ??= _performInitialize();
  }

  Future<void> _performInitialize() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final explicitSignedOut = prefs.getBool(_prefExplicitSignedOut) ?? false;
      final wasGuest = prefs.getBool(_prefGuestSession) ?? false;

      if (!enableFirebase) {
        if (!explicitSignedOut && wasGuest) {
          _applyGuestSession();
        } else {
          _isProfileLoaded = true;
        }
        return;
      }

      if (!explicitSignedOut) {
        // Pastikan persistensi FirebaseAuth sudah termuat penuh saat cold-start
        if (_currentUser == null) {
          try {
            final restoredUser = await _auth!.authStateChanges().first.timeout(
              const Duration(seconds: 3),
              onTimeout: () => _auth.currentUser,
            );
            _currentUser = restoredUser ?? _auth.currentUser;
          } catch (_) {
            _currentUser = _auth?.currentUser;
          }
        }

        if (_currentUser != null) {
          _isGuest = false;
          await _restoreCachedProfile(_currentUser!.uid);
          try {
            await _loadUserProfile(_currentUser!.uid).timeout(
              const Duration(seconds: 2),
              onTimeout: () {},
            );
          } catch (_) {}
          _isProfileLoaded = true;
        } else if (wasGuest) {
          _applyGuestSession();
        } else {
          // Fallback diam-diam untuk akun Google jika token Firebase perlu penyegaran lokal
          try {
            final googleUser = await _googleSignIn!.signInSilently().timeout(
              const Duration(seconds: 3),
              onTimeout: () => null,
            );
            if (googleUser != null) {
              final googleAuth = await googleUser.authentication;
              final credential = GoogleAuthProvider.credential(
                accessToken: googleAuth.accessToken,
                idToken: googleAuth.idToken,
              );
              final userCred = await _auth!.signInWithCredential(credential);
              _currentUser = userCred.user;
              if (_currentUser != null) {
                _isGuest = false;
                await _markSignedIn(isGuest: false);
                await _restoreCachedProfile(_currentUser!.uid);
                await _loadUserProfile(_currentUser!.uid).timeout(
                  const Duration(seconds: 2),
                  onTimeout: () {},
                );
              }
            }
          } catch (e) {
            debugPrint('Silent Google restore skipped: $e');
          }
          _isProfileLoaded = true;
        }
      } else {
        _isProfileLoaded = true;
      }
    } catch (e) {
      debugPrint('Auth initialize error: $e');
      _isProfileLoaded = true;
    } finally {
      _isAuthReady = true;
      notifyListeners();
    }
  }

  void _applyGuestSession() {
    _isGuest = true;
    _currentUser = null;
    _isProfileLoaded = true;
    _userProfile = UserProfile(
      uid: 'guest_demo',
      fullName: 'Budi Santoso',
      phoneNumber: '0812-3456-7890',
      email: 'budi.santoso@gmail.com',
      businessName: 'Warung Rames Barokah',
      businessCategory: 'Warung Nasi / Warteg',
      locationAddress: 'Sentra Kuliner Purwokerto Selatan, Kios No. 03',
      lpgType: 'LPG 3 kg (Melon)',
      lpgCount: 2,
      emergencyPhone: '0811-9876-5432',
      isProfileComplete: true,
      updatedAt: DateTime.now(),
    );
  }

  Future<void> _markSignedIn({required bool isGuest}) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_prefExplicitSignedOut, false);
      await prefs.setBool(_prefGuestSession, isGuest);
    } catch (e) {
      debugPrint('Persist auth state error: $e');
    }
  }

  Future<void> _saveCachedProfile(UserProfile profile) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        '$_prefCachedProfilePrefix${profile.uid}',
        jsonEncode(profile.toMap()),
      );
    } catch (e) {
      debugPrint('Save cached profile error: $e');
    }
  }

  Future<void> _restoreCachedProfile(String uid) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString('$_prefCachedProfilePrefix$uid');
      if (raw != null && raw.isNotEmpty) {
        final decoded = jsonDecode(raw);
        if (decoded is Map) {
          _userProfile ??= UserProfile.fromMap(uid, decoded);
          _isProfileLoaded = true;
        }
      }
    } catch (e) {
      debugPrint('Restore cached profile error: $e');
    }
  }

  Future<void> _recordRegisteredEmail(
    String email, {
    required String provider,
    String? uid,
  }) async {
    final cleanEmail = email.trim().toLowerCase();
    final resolvedUid = (uid ?? _currentUser?.uid)?.trim();
    if (_db == null || cleanEmail.isEmpty || resolvedUid == null || resolvedUid.isEmpty) {
      return;
    }
    try {
      await _db!.ref('registered_emails/${emailLookupKey(cleanEmail)}').set({
        'uid': resolvedUid,
        'provider': provider,
        'updated_at': ServerValue.timestamp,
      });
    } catch (e) {
      debugPrint('Record registered email error: $e');
    }
  }

  /// Cari status email di Firebase RTDB ('not_found' | 'password' | 'google' | 'unknown')
  Future<String> _lookupAccountStatusByEmail(String email) async {
    final cleanEmail = email.trim().toLowerCase();
    if (emailLookupOverride != null) {
      return emailLookupOverride!(cleanEmail);
    }
    if (_db == null || cleanEmail.isEmpty) return 'unknown';

    try {
      final regSnap = await _db!
          .ref('registered_emails/${emailLookupKey(cleanEmail)}')
          .get()
          .timeout(const Duration(seconds: 3));
      if (regSnap.exists && regSnap.value != null) {
        return regSnap.child('provider').value?.toString() ?? 'password';
      }

      // Fallback untuk akun lama yang terdaftar sebelum indeks registered_emails dibuat
      final usersSnap = await _db!.ref('users').get().timeout(const Duration(seconds: 3));
      if (usersSnap.exists && usersSnap.value is Map) {
        final usersMap = usersSnap.value as Map;
        for (final entry in usersMap.values) {
          if (entry is Map && entry['profile'] is Map) {
            final profEmail = entry['profile']['email']?.toString().trim().toLowerCase();
            if (profEmail == cleanEmail) {
              final currentUid = _currentUser?.uid;
              if (currentUid != null) {
                unawaited(_recordRegisteredEmail(cleanEmail, provider: 'password', uid: currentUid));
              }
              return 'password';
            }
          }
        }
      }
      return 'not_found';
    } catch (e) {
      debugPrint('Email status lookup error: $e');
      return 'unknown';
    }
  }

  /// Pesan error akurat saat Firebase mengembalikan invalid-credential (Email Enumeration Protection)
  @visibleForTesting
  Future<String> resolveCredentialErrorMessage(String email) async {
    final lang = LanguageService.instance;
    final status = await _lookupAccountStatusByEmail(email);
    switch (status) {
      case 'not_found':
        return lang.t(
          'Akun ini belum terdaftar. Silakan pilih tab "Daftar Baru" untuk membuat akun terlebih dahulu.',
          'This account is not registered yet. Please select "Register" to create an account first.',
        );
      case 'google':
        return lang.t(
          'Email ini terdaftar melalui Akun Google. Silakan tekan tombol "Lanjutkan dengan Akun Google".',
          'This email is registered with Google. Please tap "Continue with Google Account".',
        );
      case 'password':
        return lang.t(
          'Kata sandi yang Anda masukkan salah. Silakan periksa kembali atau ketuk "Lupa Kata Sandi?".',
          'Incorrect password. Please check again or tap "Forgot Password?".',
        );
      default:
        return lang.t(
          'Akun belum terdaftar atau kata sandi salah. Silakan periksa kembali atau daftar akun baru.',
          'Account not registered or wrong password. Please check your credentials or register.',
        );
    }
  }

  @override
  void dispose() {
    _authSub?.cancel();
    super.dispose();
  }

  void _initDatabase() {
    try {
      if (AppConfig.firebaseRtdbBaseUrl.isNotEmpty) {
        _db = FirebaseDatabase.instanceFor(
          app: FirebaseDatabase.instance.app,
          databaseURL: AppConfig.firebaseRtdbBaseUrl,
        );
      }
    } catch (e) {
      debugPrint('Auth database init error: $e');
    }
  }

  /// Masuk dengan Email & Password
  Future<String?> signInWithEmail(String email, String password) async {
    if (_auth == null) return 'Autentikasi Firebase nonaktif.';
    final cleanEmail = email.trim();
    try {
      _setLoading(true);
      final cred = await _auth.signInWithEmailAndPassword(
        email: cleanEmail,
        password: password,
      );
      _isGuest = false;
      _currentUser = cred.user;
      await _markSignedIn(isGuest: false);
      unawaited(_recordRegisteredEmail(cleanEmail, provider: 'password', uid: cred.user?.uid));
      if (cred.user != null) {
        await _restoreCachedProfile(cred.user!.uid);
        await _loadUserProfile(cred.user!.uid);
      }
      return null;
    } on FirebaseAuthException catch (e) {
      if (e.code == 'invalid-credential' || e.code == 'INVALID_LOGIN_CREDENTIALS') {
        return resolveCredentialErrorMessage(cleanEmail);
      }
      return _mapAuthError(e.code);
    } catch (e) {
      return 'Terjadi kesalahan: $e';
    } finally {
      _setLoading(false);
    }
  }

  /// Daftar Akun Baru Lengkap (Nama Lengkap, No WhatsApp, Email, Password)
  Future<String?> registerWithFullProfile({
    required String fullName,
    required String phoneNumber,
    required String email,
    required String password,
  }) async {
    if (_auth == null) return 'Autentikasi Firebase nonaktif.';
    final cleanEmail = email.trim();
    try {
      _setLoading(true);
      final cred = await _auth.createUserWithEmailAndPassword(
        email: cleanEmail,
        password: password,
      );

      final user = cred.user;
      if (user != null) {
        await user.updateDisplayName(fullName.trim());

        // Buat objek UserProfile awal -> lengkapi detail usaha pada halaman CompleteProfileScreen
        final newProfile = UserProfile(
          uid: user.uid,
          fullName: fullName.trim(),
          phoneNumber: phoneNumber.trim(),
          email: cleanEmail,
          businessName: '',
          businessCategory: 'Warung Nasi / Warteg',
          locationAddress: '',
          lpgType: 'LPG 3 kg (Melon)',
          lpgCount: 2,
          isProfileComplete: false,
          updatedAt: DateTime.now(),
        );

        _userProfile = newProfile;
        _isProfileLoaded = true;
        await _saveCachedProfile(newProfile);
        await _saveProfileToFirebase(newProfile);
        unawaited(_recordRegisteredEmail(cleanEmail, provider: 'password', uid: user.uid));

        try {
          await user.sendEmailVerification();
        } catch (e) {
          debugPrint('Error sending initial email verification: $e');
        }
      }

      _isGuest = false;
      _currentUser = user;
      await _markSignedIn(isGuest: false);
      return null;
    } on FirebaseAuthException catch (e) {
      return _mapAuthError(e.code);
    } catch (e) {
      return 'Pendaftaran gagal: $e';
    } finally {
      _setLoading(false);
    }
  }

  /// Kirim Ulang Link Verifikasi Email
  Future<String?> sendEmailVerification() async {
    try {
      if (_currentUser != null) {
        await _currentUser!.sendEmailVerification();
        return null;
      }
      return 'Pengguna tidak ditemukan.';
    } on FirebaseAuthException catch (e) {
      if (e.code == 'too-many-requests') {
        return 'Terlalu banyak permintaan. Silakan tunggu beberapa saat sebelum mencoba lagi.';
      }
      return _mapAuthError(e.code);
    } catch (e) {
      return 'Gagal mengirim email: $e';
    }
  }

  /// Cek Apakah Pengguna Sudah Memverifikasi Link di Email
  Future<bool> checkEmailVerified() async {
    try {
      if (_currentUser != null && _auth != null) {
        await _currentUser!.reload();
        _currentUser = _auth.currentUser;
        notifyListeners();
        return _currentUser?.emailVerified ?? false;
      }
    } catch (e) {
      debugPrint('Error checking email verification: $e');
    }
    return false;
  }

  /// Masuk dengan Akun Google
  Future<String?> signInWithGoogle() async {
    if (_auth == null || _googleSignIn == null) return 'Autentikasi Google nonaktif.';
    try {
      _setLoading(true);
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
      if (googleUser == null) {
        return 'Login Google dibatalkan';
      }

      final GoogleSignInAuthentication googleAuth = await googleUser.authentication;
      final AuthCredential credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      final userCred = await _auth.signInWithCredential(credential);
      final user = userCred.user;
      if (user != null) {
        await _restoreCachedProfile(user.uid);
        await _loadUserProfile(user.uid);
        final userEmail = user.email ?? googleUser.email;
        unawaited(_recordRegisteredEmail(userEmail, provider: 'google', uid: user.uid));

        if (_userProfile == null) {
          // Pengguna Google baru: kosongkan nama & usaha agar diisi sendiri di CompleteProfileScreen
          final newProfile = UserProfile(
            uid: user.uid,
            fullName: '',
            phoneNumber: '',
            email: userEmail,
            businessName: '',
            businessCategory: 'Warung Nasi / Warteg',
            locationAddress: '',
            lpgType: 'LPG 3 kg (Melon)',
            lpgCount: 2,
            isProfileComplete: false,
            updatedAt: DateTime.now(),
          );
          _userProfile = newProfile;
          _isProfileLoaded = true;
          await _saveCachedProfile(newProfile);
          await _saveProfileToFirebase(newProfile);
        }
      }

      _isGuest = false;
      _currentUser = user;
      await _markSignedIn(isGuest: false);
      return null;
    } on FirebaseAuthException catch (e) {
      return _mapAuthError(e.code);
    } catch (e) {
      final errStr = e.toString();
      if (errStr.contains('10') || errStr.contains('sign_in_failed')) {
        return 'Sertifikat SHA-1 belum terdaftar di Firebase Console (Error 10).\nSilakan daftarkan SHA-1 atau gunakan Masuk dengan Email / Mode Tamu.';
      }
      return 'Gagal login Google: $e';
    } finally {
      _setLoading(false);
    }
  }

  /// Mode Tamu / Pratinjau Cepat
  void signInAsGuest() {
    _applyGuestSession();
    _isAuthReady = true;
    unawaited(_markSignedIn(isGuest: true));
    notifyListeners();
  }

  /// Muat Profil Pengguna dari Firebase Realtime Database
  Future<void> _loadUserProfile(String uid) async {
    if (_db == null) {
      _isProfileLoaded = true;
      return;
    }
    try {
      final snap = await _db!.ref('users/$uid/profile').get();
      if (snap.exists && snap.value != null && snap.value is Map) {
        final loaded = UserProfile.fromMap(uid, snap.value as Map);
        _userProfile = loaded;
        await _saveCachedProfile(loaded);
      }
    } catch (e) {
      debugPrint('Error loading user profile: $e');
    } finally {
      _isProfileLoaded = true;
      notifyListeners();
    }
  }

  /// Selesaikan Pengisian Profil Pengguna Baru (dari CompleteProfileScreen)
  Future<void> completeUserProfile(UserProfile profile) async {
    final completed = profile.copyWith(
      isProfileComplete: true,
      updatedAt: DateTime.now(),
    );
    _userProfile = completed;
    _isProfileLoaded = true;
    if (_currentUser != null && completed.fullName.trim().isNotEmpty) {
      try {
        await _currentUser!.updateDisplayName(completed.fullName.trim());
      } catch (_) {}
    }
    if (!_isGuest) {
      await _saveCachedProfile(completed);
    }
    await _saveProfileToFirebase(completed);
    notifyListeners();
  }

  /// Simpan / Perbarui Profil Usaha
  Future<void> updateUserProfile(UserProfile profile) async {
    final normalized = profile.copyWith(
      isProfileComplete: true,
      updatedAt: DateTime.now(),
    );
    _userProfile = normalized;
    _isProfileLoaded = true;
    if (!_isGuest) {
      await _saveCachedProfile(normalized);
    }
    notifyListeners();
    await _saveProfileToFirebase(normalized);
  }

  Future<void> _saveProfileToFirebase(UserProfile profile) async {
    if (_db == null || _isGuest) return;
    try {
      await _db!.ref('users/${profile.uid}/profile').set(profile.toMap());
    } catch (e) {
      debugPrint('Error saving profile to Firebase: $e');
    }
  }

  /// Kirim Tautan Reset Kata Sandi ke Email Pengguna
  Future<String?> sendPasswordResetEmail(String email) async {
    final cleanEmail = email.trim();
    if (cleanEmail.isEmpty || !cleanEmail.contains('@')) {
      return 'Masukkan alamat email yang valid.';
    }
    if (_auth == null) return 'Autentikasi Firebase nonaktif.';
    try {
      await _auth.sendPasswordResetEmail(email: cleanEmail);
      return null;
    } on FirebaseAuthException catch (e) {
      if (e.code == 'too-many-requests') {
        return 'Terlalu banyak permintaan. Silakan tunggu beberapa saat sebelum mencoba lagi.';
      }
      return _mapAuthError(e.code);
    } catch (e) {
      return 'Gagal mengirim tautan reset kata sandi: $e';
    }
  }

  /// Validasi input penggantian kata sandi (bisa diuji secara terpisah)
  static String? validatePasswordChangeInputs({
    required String currentPassword,
    required String newPassword,
    String? confirmPassword,
  }) {
    final lang = LanguageService.instance;
    if (currentPassword.isEmpty) {
      return lang.t('Masukkan kata sandi saat ini.', 'Enter your current password.');
    }
    if (newPassword.length < 6) {
      return lang.t('Kata sandi baru minimal 6 karakter.', 'New password must be at least 6 characters.');
    }
    if (newPassword == currentPassword) {
      return lang.t(
        'Kata sandi baru harus berbeda dari kata sandi saat ini.',
        'New password must be different from your current password.',
      );
    }
    if (confirmPassword != null && newPassword != confirmPassword) {
      return lang.t('Konfirmasi kata sandi tidak cocok.', 'Password confirmation does not match.');
    }
    return null;
  }

  /// Validasi input pengaturan kata sandi baru (untuk akun Google yang belum ingat sandi lama)
  static String? validateNewPasswordOnly({
    required String newPassword,
    String? confirmPassword,
  }) {
    final lang = LanguageService.instance;
    if (newPassword.length < 6) {
      return lang.t('Kata sandi baru minimal 6 karakter.', 'New password must be at least 6 characters.');
    }
    if (confirmPassword != null && newPassword != confirmPassword) {
      return lang.t('Konfirmasi kata sandi tidak cocok.', 'Password confirmation does not match.');
    }
    return null;
  }

  Future<String?> _reauthenticateWithGoogle(User user) async {
    final lang = LanguageService.instance;
    if (_googleSignIn == null) {
      return lang.t('Autentikasi Google nonaktif.', 'Google authentication is disabled.');
    }
    GoogleSignInAccount? googleUser = _googleSignIn.currentUser;
    googleUser ??= await _googleSignIn.signInSilently();
    googleUser ??= await _googleSignIn.signIn();
    if (googleUser == null) {
      return lang.t('Verifikasi Google dibatalkan.', 'Google verification cancelled.');
    }
    final googleAuth = await googleUser.authentication;
    final cred = GoogleAuthProvider.credential(
      accessToken: googleAuth.accessToken,
      idToken: googleAuth.idToken,
    );
    await user.reauthenticateWithCredential(cred);
    return null;
  }

  /// Atur Ulang / Setel Kata Sandi Baru untuk Akun Google tanpa meminta sandi lama
  /// (Re-autentikasi 1 ketuk memakai kredensial Google).
  Future<String?> setPasswordWithGoogleReauth({
    required String newPassword,
  }) async {
    final lang = LanguageService.instance;
    if (_isGuest || _currentUser == null) {
      return lang.t(
        'Fitur atur kata sandi hanya tersedia untuk akun terdaftar.',
        'Reset password is only available for registered accounts.',
      );
    }
    if (!isGoogleUser) {
      return lang.t(
        'Gunakan menu Ganti Kata Sandi dengan kata sandi saat ini.',
        'Please use Change Password with your current password.',
      );
    }
    final validationError = validateNewPasswordOnly(newPassword: newPassword);
    if (validationError != null) return validationError;
    if (_auth == null) {
      return lang.t('Autentikasi Firebase nonaktif.', 'Firebase authentication is disabled.');
    }

    try {
      final reauthErr = await _reauthenticateWithGoogle(_currentUser!);
      if (reauthErr != null) return reauthErr;
      await _currentUser!.updatePassword(newPassword);
      return null;
    } on FirebaseAuthException catch (e) {
      return _mapAuthError(e.code);
    } catch (e) {
      return lang.t('Gagal menyetel kata sandi baru: $e', 'Failed to set new password: $e');
    }
  }

  /// Ubah Kata Sandi untuk Akun Email/Password yang Sedang Masuk
  Future<String?> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    final lang = LanguageService.instance;
    if (_isGuest || _currentUser == null) {
      return lang.t(
        'Fitur ganti kata sandi hanya tersedia untuk akun terdaftar.',
        'Change password is only available for registered accounts.',
      );
    }
    if (!hasPasswordProvider) {
      return lang.t(
        'Akun Google tidak menggunakan kata sandi terpisah. Kelola keamanan lewat Akun Google Anda.',
        'Google accounts do not use a separate password. Manage security in your Google Account.',
      );
    }
    final validationError = validatePasswordChangeInputs(
      currentPassword: currentPassword,
      newPassword: newPassword,
    );
    if (validationError != null) return validationError;
    if (_auth == null) {
      return lang.t('Autentikasi Firebase nonaktif.', 'Firebase authentication is disabled.');
    }

    final user = _currentUser!;
    final emailAddr = (user.email ?? '').trim();
    if (emailAddr.isEmpty) {
      return lang.t('Email akun tidak ditemukan.', 'Account email not found.');
    }

    try {
      final cred = EmailAuthProvider.credential(email: emailAddr, password: currentPassword);
      await user.reauthenticateWithCredential(cred);
      await user.updatePassword(newPassword);
      return null;
    } on FirebaseAuthException catch (e) {
      if (e.code == 'wrong-password' ||
          e.code == 'invalid-credential' ||
          e.code == 'INVALID_LOGIN_CREDENTIALS') {
        return lang.t(
          'Kata sandi saat ini salah. Silakan periksa kembali.',
          'Current password is incorrect. Please check and try again.',
        );
      }
      if (e.code == 'requires-recent-login') {
        return lang.t(
          'Sesi terlalu lama. Silakan keluar lalu masuk ulang sebelum mengganti kata sandi.',
          'Session expired. Please sign out and sign back in before changing password.',
        );
      }
      return _mapAuthError(e.code);
    } catch (e) {
      return lang.t('Gagal mengubah kata sandi: $e', 'Failed to update password: $e');
    }
  }

  /// Hapus Permanen Akun Pengguna & Bersihkan Data RTDB + Cache Lokal (Kepatuhan Play Store)
  Future<String?> deleteAccount({
    String? currentPassword,
    Future<void> Function(String uid)? beforeDeleteCleanup,
  }) async {
    final lang = LanguageService.instance;
    if (_isGuest || _currentUser == null) {
      return lang.t(
        'Akun tamu tidak tersimpan di server. Gunakan Keluar untuk menutup sesi.',
        'Guest sessions have no cloud account. Use Sign Out to exit demo mode.',
      );
    }
    if (_auth == null) {
      return lang.t('Autentikasi Firebase nonaktif.', 'Firebase authentication is disabled.');
    }

    final user = _currentUser!;
    final uid = user.uid;
    final userEmail = (user.email ?? _userProfile?.email ?? '').trim().toLowerCase();

    try {
      // 1. Wajib re-autentikasi sebelum operasi sensitif delete() agar Firebase mengizinkan penghapusan.
      // Prioritaskan Google Sign-In jika pengguna masuk dengan Google (termasuk akun gabungan google+password)
      // agar tidak dipaksa memasukkan kata sandi yang tidak pernah dibuat saat login Google.
      if (isGoogleUser) {
        final reauthErr = await _reauthenticateWithGoogle(user);
        if (reauthErr != null) {
          return lang.t(
            'Verifikasi Google dibatalkan. Penghapusan akun dihentikan.',
            'Google verification cancelled. Account deletion aborted.',
          );
        }
      } else if (hasPasswordProvider) {
        final pass = currentPassword ?? '';
        if (pass.isEmpty) {
          return lang.t(
            'Masukkan kata sandi untuk mengonfirmasi penghapusan akun.',
            'Enter your password to confirm account deletion.',
          );
        }
        final emailAddr = (user.email ?? '').trim();
        if (emailAddr.isEmpty) {
          return lang.t('Email akun tidak ditemukan.', 'Account email not found.');
        }
        final cred = EmailAuthProvider.credential(email: emailAddr, password: pass);
        await user.reauthenticateWithCredential(cred);
      }

      // 2. Bersihkan keterkaitan perangkat, token FCM, profil RTDB, indeks email, dan cache lokal selagi auth aktif
      if (beforeDeleteCleanup != null) {
        await beforeDeleteCleanup(uid);
      }
      if (_db != null) {
        try {
          await _db!.ref('users/$uid').remove();
        } catch (e) {
          debugPrint('Delete RTDB users node note: $e');
        }
        if (userEmail.isNotEmpty) {
          try {
            final idxRef = _db!.ref('registered_emails/${emailLookupKey(userEmail)}');
            final idxSnap = await idxRef.get().timeout(const Duration(seconds: 3));
            if (idxSnap.exists && idxSnap.child('uid').value?.toString() == uid) {
              await idxRef.remove();
            }
          } catch (e) {
            debugPrint('Delete registered_emails index note: $e');
          }
        }
      }

      // 3. Hapus akun autentikasi Firebase secara permanen
      await user.delete();

      // 4. Hapus seluruh sisa sesi lokal & kembali ke layar Login
      try {
        final prefs = await SharedPreferences.getInstance();
        await prefs.remove('$_prefCachedProfilePrefix$uid');
        await prefs.setBool(_prefExplicitSignedOut, true);
        await prefs.setBool(_prefGuestSession, false);
      } catch (_) {}
      try {
        await _googleSignIn?.signOut();
      } catch (_) {}

      _isGuest = false;
      _currentUser = null;
      _userProfile = null;
      _isProfileLoaded = true;
      notifyListeners();
      return null;
    } on FirebaseAuthException catch (e) {
      if (e.code == 'wrong-password' ||
          e.code == 'invalid-credential' ||
          e.code == 'INVALID_LOGIN_CREDENTIALS') {
        return lang.t(
          'Kata sandi salah. Penghapusan akun dibatalkan.',
          'Incorrect password. Account deletion cancelled.',
        );
      }
      if (e.code == 'requires-recent-login') {
        return lang.t(
          'Demi keamanan, silakan keluar lalu masuk kembali sebelum menghapus akun.',
          'For security, please sign out and sign back in before deleting your account.',
        );
      }
      return _mapAuthError(e.code);
    } catch (e) {
      return lang.t('Gagal menghapus akun: $e', 'Failed to delete account: $e');
    }
  }

  /// Keluar / Logout
  Future<void> signOut() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_prefExplicitSignedOut, true);
      await prefs.setBool(_prefGuestSession, false);
    } catch (_) {}
    try {
      await _googleSignIn?.signOut();
      await _auth?.signOut();
    } catch (_) {}
    _isGuest = false;
    _currentUser = null;
    _userProfile = null;
    _isProfileLoaded = true;
    notifyListeners();
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  String _mapAuthError(String code) {
    final lang = LanguageService.instance;
    switch (code) {
      case 'user-not-found':
        return lang.t(
          'Akun ini belum terdaftar. Silakan pilih tab "Daftar Baru" terlebih dahulu.',
          'This account is not registered yet. Please select "Register" first.',
        );
      case 'wrong-password':
        return lang.t(
          'Kata sandi yang Anda masukkan salah. Silakan periksa kembali.',
          'Incorrect password. Please check and try again.',
        );
      case 'invalid-credential':
      case 'INVALID_LOGIN_CREDENTIALS':
        return lang.t(
          'Akun belum terdaftar atau kata sandi salah. Silakan periksa kembali.',
          'Account not registered or incorrect password. Please verify and try again.',
        );
      case 'email-already-in-use':
        return lang.t('Email sudah terdaftar. Silakan login.', 'Email already registered. Please sign in.');
      case 'invalid-email':
        return lang.t('Format email tidak valid.', 'Invalid email address.');
      case 'weak-password':
        return lang.t('Kata sandi terlalu lemah (minimal 6 karakter).', 'Password too weak (min 6 characters).');
      case 'network-request-failed':
        return lang.t(
          'Gagal terhubung ke jaringan. Periksa koneksi internet Anda.',
          'Network error. Please check your internet connection.',
        );
      default:
        return lang.t('Kendala autentikasi ($code).', 'Authentication issue ($code).');
    }
  }
}
