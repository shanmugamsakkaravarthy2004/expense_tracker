import 'package:expense_tracker/providers/app_providers.dart';
import 'package:expense_tracker/screens/app_shell.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:local_auth/local_auth.dart';

class LocalAuthGate extends ConsumerStatefulWidget {
  const LocalAuthGate({super.key});

  @override
  ConsumerState<LocalAuthGate> createState() => _LocalAuthGateState();
}

class _LocalAuthGateState extends ConsumerState<LocalAuthGate> {
  bool _authenticated = false;
  bool _authenticating = false;
  bool _attempted = false;

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(settingsControllerProvider);
    if (!settings.initialized) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (!settings.biometricEnabled || _authenticated) {
      return const AppShell();
    }
    if (!_attempted) {
      _attempted = true;
      WidgetsBinding.instance.addPostFrameCallback((_) => _authenticate());
    }
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(22),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.primaryContainer,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.fingerprint_rounded,
                    size: 54,
                    color: Theme.of(context).colorScheme.onPrimaryContainer,
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  'AI Expense Tracker is locked',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Authenticate to access your financial data.',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                FilledButton.icon(
                  onPressed: _authenticating ? null : _authenticate,
                  icon: _authenticating
                      ? const SizedBox.square(
                          dimension: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.lock_open_rounded),
                  label: Text(_authenticating ? 'Authenticating...' : 'Unlock'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _authenticate() async {
    if (_authenticating || !mounted) return;
    setState(() => _authenticating = true);
    try {
      final authenticated = await LocalAuthentication().authenticate(
        localizedReason: 'Unlock AI Expense Tracker',
      );
      if (mounted) setState(() => _authenticated = authenticated);
    } catch (_) {
      // The unlock button remains available if the platform prompt fails.
    } finally {
      if (mounted) setState(() => _authenticating = false);
    }
  }
}
