import 'dart:convert';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Firebase Auth sarmalayıcısı. E-posta/şifre + e-posta doğrulama. 

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  static const _biometricKey = 'biometric_email';
  static const _credEmailKey = 'cred_email';
  static const _credPassKey = 'cred_pass';

  User? get currentUser => _auth.currentUser;
  String? get currentEmail => _auth.currentUser?.email;
  String? get currentUid => _auth.currentUser?.uid;
  bool get emailVerified => _auth.currentUser?.emailVerified ?? false;

  // Firebase'in kalıcı oturumu geri yüklemesini bekler.
  Future<void> waitAuthReady() => _auth.authStateChanges().first;

  // Kayıt için hesap oluştur ve doğrulama maili gönder.
  Future<String?> register(String email, String password) async {
    try {
      final cred = await _auth.createUserWithEmailAndPassword(
          email: email.trim(), password: password);
      await cred.user?.sendEmailVerification();
      return null;
    } on FirebaseAuthException catch (e) {
      return e.code;
    } catch (_) {
      return 'unknown';
    }
  }

  Future<String?> login(String email, String password) async {
    try {
      await _auth.signInWithEmailAndPassword(
          email: email.trim(), password: password);
      return null;
    } on FirebaseAuthException catch (e) {
      return e.code;
    } catch (_) {
      return 'unknown';
    }
  }

  Future<void> resendVerification() async {
    await _auth.currentUser?.sendEmailVerification();
  }

  Future<String?> sendPasswordReset(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email.trim());
      return null;
    } on FirebaseAuthException catch (e) {
      return e.code;
    } catch (_) {
      return 'unknown';
    }
  }

  Future<void> signOut() => _auth.signOut();

  // biyometrik
  Future<void> enableBiometric(String email) async {
    final p = await SharedPreferences.getInstance();
    await p.setString(_biometricKey, email.trim().toLowerCase());
  }

  Future<void> disableBiometric() async {
    final p = await SharedPreferences.getInstance();
    await p.remove(_biometricKey);
  }

  Future<String?> biometricEmail() async {
    final p = await SharedPreferences.getInstance();
    return p.getString(_biometricKey);
  }

  // Face ID ile giriş için kimlik bilgileri
  Future<void> saveCredentials(String email, String password) async {
    final p = await SharedPreferences.getInstance();
    await p.setString(_credEmailKey, email.trim());
    await p.setString(_credPassKey, base64Encode(utf8.encode(password)));
  }

  Future<bool> hasCredentials() async {
    final p = await SharedPreferences.getInstance();
    return p.containsKey(_credEmailKey) && p.containsKey(_credPassKey);
  }

  Future<Map<String, String>?> readCredentials() async {
    final p = await SharedPreferences.getInstance();
    final e = p.getString(_credEmailKey);
    final pw = p.getString(_credPassKey);
    if (e == null || pw == null) return null;
    try {
      return {'email': e, 'password': utf8.decode(base64Decode(pw))};
    } catch (_) {
      return null;
    }
  }

  Future<void> clearCredentials() async {
    final p = await SharedPreferences.getInstance();
    await p.remove(_credEmailKey);
    await p.remove(_credPassKey);
  }
}
