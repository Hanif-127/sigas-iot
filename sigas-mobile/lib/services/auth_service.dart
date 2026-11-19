import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../constants/app_config.dart';
import '../models/user_profile.dart';

/// Service Autentikasi Pengguna & Profil Usaha SIGAS
class AuthService extends ChangeNotifier {
  static const String _prefExplicitSignedOut = 'sigas_explicit_signed_out';
  static const String _prefGuestSession = 'sigas_guest_session';

  final bool enableFirebase;
  late final FirebaseAuth? _auth;
  late final GoogleSignIn? _googleSignIn;
  FirebaseDatabase? _db;
  StreamSubscription<User?>? _authSub;

  User? _currentUser;
  UserProfile? _userProfile;
  bool _isGuest = false;
  bool _isLoading = false;
  bool _isAuthReady = false;
  Future<void>? _initFuture;

  User? get currentUser => _currentUser;
  UserProfile? get userProfile => _userProfile;
  bool get isGuest => _isGuest;
  bool get isLoading => _isLoading;
  bool get isAuthReady => _isAuthReady;
  bool get isAuthenticated => _currentUser != null || _isGuest;

  bool get isEmailVerified {
    if (_isGuest) return true;
    if (_currentUser == null) return false;
    // Akun yang login via Google otomatis sudah terverifikasi emailnya
    final isGoogle = _currentUser!.providerData.any((p) => p.providerId == 'google.com');
    if (isGoogle) return true;
    return _currentUser!.emailVerified;
  }

  String get displayName {
    if (_isGuest) return _userProfile?.fullName ?? 'Pengelola Kios';
    return _userProfile?.fullName ??
        _currentUser?.displayName ??
        _currentUser?.email?.split('@').first ??
        'Pengelola Kios';
  }

  String get email {
    if (_isGuest) return 'tamu@sigas.id';
    return _currentUser?.email ?? 'Tidak ada email';
  }

  String? get photoUrl => _currentUser?.photoURL;

  AuthService({this.enableFirebase = true}) {
    if (enableFirebase) {
      final auth = FirebaseAuth.instance;
      _auth = auth;
      _googleSignIn = GoogleSignIn(
        serverClientId: '658686453379-o9b05jok7pp355nf08obln57qmdv3h2l.apps.googleusercontent.com',
      );
      _initDatabase();
      _currentUser = auth.currentUser;
      _authSub = auth.authStateChanges().listen((user) {
        _currentUser = user;
        if (user != null) {
          _isGuest = false;
          _loadUserProfile(user.uid);
        } else if (!_isGuest) {
          _userProfile = null;
        }
        notifyListeners();
      });
    } else {
      _auth = null;
      _googleSignIn = null;
    }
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
          try {
            await _loadUserProfile(_currentUser!.uid).timeout(
              const Duration(seconds: 2),
              onTimeout: () {},
            );
          } catch (_) {}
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
                await _loadUserProfile(_currentUser!.uid).timeout(
                  const Duration(seconds: 2),
                  onTimeout: () {},
                );
              }
            }
          } catch (e) {
            debugPrint('Silent Google restore skipped: $e');
          }
        }
      }
    } catch (e) {
      debugPrint('Auth initialize error: $e');
    } finally {
      _isAuthReady = true;
      notifyListeners();
    }
  }

  void _applyGuestSession() {
    _isGuest = true;
    _currentUser = null;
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
    try {
      _setLoading(true);
      final cred = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      _isGuest = false;
      _currentUser = cred.user;
      await _markSignedIn(isGuest: false);
      if (cred.user != null) {
        await _loadUserProfile(cred.user!.uid);
      }
      return null;
    } on FirebaseAuthException catch (e) {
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
    try {
      _setLoading(true);
      final cred = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      final user = cred.user;
      if (user != null) {
        // Update Firebase Auth display name
        await user.updateDisplayName(fullName.trim());

        // Buat objek UserProfile
        final newProfile = UserProfile(
          uid: user.uid,
          fullName: fullName.trim(),
          phoneNumber: phoneNumber.trim(),
          email: email.trim(),
          businessName: 'Warung Kuliner ${fullName.trim()}',
          businessCategory: 'Warung Nasi / Warteg',
          locationAddress: 'Sentra Kuliner UMKM',
          lpgType: 'LPG 3 kg (Melon)',
          lpgCount: 2,
          updatedAt: DateTime.now(),
        );

        _userProfile = newProfile;
        await _saveProfileToFirebase(newProfile);

        // Kirim link verifikasi resmi dari Firebase ke inbox pengguna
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
        await _loadUserProfile(user.uid);
        if (_userProfile == null) {
          // Buat profil default jika baru pertama kali login Google
          final newProfile = UserProfile(
            uid: user.uid,
            fullName: user.displayName ?? 'Pengelola Kios',
            phoneNumber: '',
            email: user.email ?? '',
            businessName: 'Kios Kuliner ${user.displayName ?? ""}',
            businessCategory: 'Warung Nasi / Warteg',
            locationAddress: 'Pusat Kuliner UMKM',
            lpgType: 'LPG 3 kg (Melon)',
            lpgCount: 2,
            updatedAt: DateTime.now(),
          );
          _userProfile = newProfile;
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
    if (_db == null) return;
    try {
      final snap = await _db!.ref('users/$uid/profile').get();
      if (snap.exists && snap.value != null && snap.value is Map) {
        _userProfile = UserProfile.fromMap(uid, snap.value as Map);
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Error loading user profile: $e');
    }
  }

  /// Simpan / Perbarui Profil Usaha
  Future<void> updateUserProfile(UserProfile profile) async {
    _userProfile = profile;
    notifyListeners();
    await _saveProfileToFirebase(profile);
  }

  Future<void> _saveProfileToFirebase(UserProfile profile) async {
    if (_db == null || _isGuest) return;
    try {
      await _db!.ref('users/${profile.uid}/profile').set(profile.toMap());
    } catch (e) {
      debugPrint('Error saving profile to Firebase: $e');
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
    notifyListeners();
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  String _mapAuthError(String code) {
    switch (code) {
      case 'user-not-found':
        return 'Akun tidak ditemukan. Silakan daftar terlebih dahulu.';
      case 'invalid-credential':
      case 'INVALID_LOGIN_CREDENTIALS':
      case 'wrong-password':
        return 'Email atau kata sandi salah. Silakan periksa kembali.';
      case 'email-already-in-use':
        return 'Email sudah terdaftar. Silakan login.';
      case 'invalid-email':
        return 'Format email tidak valid.';
      case 'weak-password':
        return 'Kata sandi terlalu lemah (minimal 6 karakter).';
      case 'network-request-failed':
        return 'Gagal terhubung ke jaringan. Periksa koneksi internet Anda.';
      default:
        return 'Kendala autentikasi ($code).';
    }
  }
}
