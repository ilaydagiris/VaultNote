import 'package:flutter/material.dart';
import 'package:flutkit/l10n/app_localizations.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import '../providers/locale_provider.dart';
import '../providers/notes_provider.dart';
import '../providers/theme_provider.dart';
import '../theme.dart';
import '../utils/auth_error.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _bioBusy = false;

  Future<void> _toggleBiometric(bool value) async {
    if (_bioBusy) return;
    setState(() => _bioBusy = true);
    final t = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    final auth = context.read<AuthProvider>();
    if (value) {
      final err = await auth.enableBiometricForCurrent();
      if (!mounted) return;
      messenger.showSnackBar(SnackBar(
        content: Text(err == null
            ? t.biometricEnabledMsg
            : localizedAuthError(context, err)),
      ));
    } else {
      await auth.disableBiometric();
      if (!mounted) return;
      messenger.showSnackBar(SnackBar(content: Text(t.biometricDisabledMsg)));
    }
    if (mounted) setState(() => _bioBusy = false);
  }

  void _logout() {
    context.read<NotesProvider>().clear();
    context.read<AuthProvider>().logout();
    Navigator.pop(context); // ayarları kapat -> AuthGate giriş ekranını gösterir
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final c = AppColors.of(context);
    final auth = context.watch<AuthProvider>();
    final theme = context.watch<ThemeProvider>();
    final locale = context.watch<LocaleProvider>();

    return Scaffold(
      appBar: AppBar(title: Text(t.settings)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          _sectionTitle(t.appearance, c),
          _card(
            c,
            Padding(
              padding: const EdgeInsets.all(8),
              child: SegmentedButton<ThemeMode>(
                segments: [
                  ButtonSegment(
                    value: ThemeMode.light,
                    icon: const Icon(Icons.light_mode_outlined),
                    label: Text(t.themeLight),
                  ),
                  ButtonSegment(
                    value: ThemeMode.system,
                    icon: const Icon(Icons.brightness_auto_outlined),
                    label: Text(t.themeSystem),
                  ),
                  ButtonSegment(
                    value: ThemeMode.dark,
                    icon: const Icon(Icons.dark_mode_outlined),
                    label: Text(t.themeDark),
                  ),
                ],
                selected: {theme.mode},
                showSelectedIcon: false,
                onSelectionChanged: (s) =>
                    context.read<ThemeProvider>().setMode(s.first),
              ),
            ),
          ),
          const SizedBox(height: 22),
          _sectionTitle(t.language, c),
          _card(
            c,
            ListTile(
              leading: Icon(Icons.language, color: kPrimary),
              title: Text(t.language, style: TextStyle(color: c.ink)),
              trailing: SegmentedButton<String>(
                segments: const [
                  ButtonSegment(value: 'tr', label: Text('TR')),
                  ButtonSegment(value: 'en', label: Text('EN')),
                ],
                selected: {locale.locale.languageCode},
                showSelectedIcon: false,
                onSelectionChanged: (s) =>
                    context.read<LocaleProvider>().setLanguage(s.first),
              ),
            ),
          ),
          const SizedBox(height: 22),
          _sectionTitle(t.security, c),
          _card(
            c,
            auth.biometricAvailable
                ? SwitchListTile(
                    secondary: Icon(Icons.fingerprint, color: kPrimary),
                    title: Text(t.biometricLock, style: TextStyle(color: c.ink)),
                    subtitle: Text(t.biometricLockDesc,
                        style: TextStyle(color: c.inkSoft, fontSize: 13)),
                    value: auth.biometricEnabledForCurrent,
                    onChanged: _bioBusy ? null : _toggleBiometric,
                  )
                : ListTile(
                    leading: Icon(Icons.fingerprint, color: c.inkSoft),
                    title: Text(t.biometricUnavailable,
                        style: TextStyle(color: c.inkSoft)),
                  ),
          ),
          const SizedBox(height: 22),
          _sectionTitle(t.account, c),
          _card(
            c,
            Column(
              children: [
                ListTile(
                  leading: Icon(Icons.email_outlined, color: kPrimary),
                  title: Text(auth.email ?? '',
                      style: TextStyle(color: c.ink)),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.logout, color: Colors.red),
                  title: Text(t.logout,
                      style: const TextStyle(
                          color: Colors.red, fontWeight: FontWeight.w600)),
                  onTap: _logout,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(String text, AppColors c) => Padding(
        padding: const EdgeInsets.only(left: 6, bottom: 8),
        child: Text(
          text.toUpperCase(),
          style: TextStyle(
            color: c.inkSoft,
            fontSize: 12,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.6,
          ),
        ),
      );

  Widget _card(AppColors c, Widget child) => Container(
        decoration: BoxDecoration(
          color: c.surface,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: c.border.withValues(alpha: 0.6)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 18,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: child,
      );
}
