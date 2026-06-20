import 'package:flutter/foundation.dart';

import '../services/auth_service.dart';
import '../services/biometric_service.dart';

class AuthProvider extends ChangeNotifier {
  final AuthService _authService = AuthService();
  final BiometricService _biometricService = BiometricService();

  bool _loading = true;
  bool _biometricAvailable = false;
  String? _biometricEmail;
  bool _hasCreds = false;
  bool _unlocked = false; // bu açılışta biyometrik kilit geçildi mi

  bool get loading => _loading;
  String? get email => _authService.currentEmail;
  String? get uid => _authService.currentUid;
  bool get isLoggedIn => _authService.currentUser != null;
  bool get emailVerified => _authService.emailVerified;

  bool get biometricAvailable => _biometricAvailable;

  // Giriş ekranında Face ID ile giriş sunulabilir mi
  bool get canBiometricLogin =>
      _biometricAvailable && _hasCreds && _biometricEmail != null;

  // Biyometrik, şu an girişli olan hesap için açık mı
  bool get biometricEnabledForCurrent =>
      isLoggedIn &&
      _biometricEmail != null &&
      _biometricEmail == _authService.currentEmail;

  // Girişliyi ama biyometrik kilit henüz açılmadıysa kilit ekranı gösterilir
  bool get locked => biometricEnabledForCurrent && !_unlocked;

  AuthProvider() {
    _init();
  }

  Future<void> _init() async {
    _biometricAvailable = await _biometricService.isAvailable();
    _biometricEmail = await _authService.biometricEmail();
    _hasCreds = await _authService.hasCredentials();
    await _authService.waitAuthReady();
    _loading = false;
    notifyListeners();
  }

  Future<String?> register(String email, String password) async {
    final err = await _authService.register(email, password);
    if (err == null) {
      await _authService.saveCredentials(email, password);
      _hasCreds = true;
      _unlocked = true;
      notifyListeners();
    }
    return err;
  }

  Future<String?> login(String email, String password) async {
    final err = await _authService.login(email, password);
    if (err == null) {
      await _authService.saveCredentials(email, password);
      _hasCreds = true;
      _unlocked = true;
      notifyListeners();
    }
    return err;
  }

  Future<void> logout() async {
    await _authService.signOut();
    _unlocked = false;
    notifyListeners();
  }

  Future<void> resendVerification() => _authService.resendVerification();

  Future<String?> resetPassword(String email) =>
      _authService.sendPasswordReset(email);

  // Giriş ekranında Face ID ile giriş yapar
  Future<String?> biometricLogin() async {
    final ok = await _biometricService.authenticate();
    if (!ok) return 'biometricFailed';
    final creds = await _authService.readCredentials();
    if (creds == null) return 'biometricNoCreds';
    return login(creds['email']!, creds['password']!);
  }

  // biyometrik kilit
  Future<String?> enableBiometricForCurrent() async {
    final email = _authService.currentEmail;
    if (email == null) return 'biometricNoUser';
    final ok = await _biometricService.authenticate();
    if (!ok) return 'biometricFailed';
    await _authService.enableBiometric(email);
    _biometricEmail = email;
    notifyListeners();
    return null;
  }

  Future<void> disableBiometric() async {
    await _authService.disableBiometric();
    await _authService.clearCredentials();
    _biometricEmail = null;
    _hasCreds = false;
    notifyListeners();
  }

  // Kilit ekranında Face ID ile uygulamayı açar
  Future<String?> unlock() async {
    final ok = await _biometricService.authenticate();
    if (!ok) return 'biometricFailed';
    _unlocked = true;
    notifyListeners();
    return null;
  }
}
