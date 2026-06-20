import 'package:flutter/material.dart';
import 'package:flutkit/l10n/app_localizations.dart';
import 'package:provider/provider.dart';

import '../main.dart' show LanguageButton;
import '../providers/auth_provider.dart';
import '../theme.dart';
import '../utils/auth_error.dart';

class LockScreen extends StatefulWidget {
  const LockScreen({super.key});

  @override
  State<LockScreen> createState() => _LockScreenState();
}

class _LockScreenState extends State<LockScreen> {
  bool _busy = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    // Açılır açılmaz bir kez biyometrik sor.
    WidgetsBinding.instance.addPostFrameCallback((_) => _unlock());
  }

  Future<void> _unlock() async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    final code = await context.read<AuthProvider>().unlock();
    if (!mounted) return;
    setState(() {
      _busy = false;
      _error = code == null ? null : localizedAuthError(context, code);
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final c = AppColors.of(context);
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Align(
              alignment: Alignment.centerRight,
              child: Padding(
                padding: const EdgeInsets.only(right: 8, top: 4),
                child: const LanguageButton(),
              ),
            ),
            Expanded(
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(28),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(28),
                        child: Image.asset('assets/icons/icon.png',
                            width: 110, height: 110, fit: BoxFit.cover),
                      ),
                      const SizedBox(height: 22),
                      Text(t.unlockTitle,
                          style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              color: c.ink)),
                      if (_error != null) ...[
                        const SizedBox(height: 12),
                        Text(_error!,
                            style: const TextStyle(color: Colors.red)),
                      ],
                      const SizedBox(height: 24),
                      FilledButton.icon(
                        onPressed: _busy ? null : _unlock,
                        icon: const Icon(Icons.fingerprint),
                        label: Text(t.unlockButton),
                      ),
                      const SizedBox(height: 8),
                      TextButton(
                        onPressed: () =>
                            context.read<AuthProvider>().logout(),
                        child: Text(t.logout),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
