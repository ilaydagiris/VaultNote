import 'package:flutter/widgets.dart';

import 'package:flutkit/l10n/app_localizations.dart';

// Firebase Auth (ve biyometrik) hata kodlarını okunabilir metne çevirir.
String localizedAuthError(BuildContext context, String code) {
  final t = AppLocalizations.of(context)!;
  switch (code) {
    case 'email-already-in-use':
      return t.errEmailTaken;
    case 'invalid-email':
      return t.invalidEmail;
    case 'weak-password':
      return t.errWeakPassword;
    case 'user-not-found':
    case 'wrong-password':
    case 'invalid-credential':
      return t.errWrongPassword;
    case 'network-request-failed':
      return t.errNetwork;
    case 'too-many-requests':
      return t.errTooMany;
    case 'biometricNoUser':
      return t.errBiometricNoUser;
    case 'biometricFailed':
      return t.errBiometricFailed;
    case 'biometricNoCreds':
      return t.errNoCreds;
    default:
      return t.errGeneric;
  }
}
