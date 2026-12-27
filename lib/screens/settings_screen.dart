import 'package:expense_tracker/providers/app_providers.dart';
import 'package:expense_tracker/widgets/app_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:local_auth/local_auth.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsControllerProvider);
    final account = ref.watch(accountControllerProvider);
    final ai = ref.watch(openAiServiceProvider);
    return SafeArea(
      bottom: false,
      child: PageContainer(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 100),
          children: [
            Text(
              'Settings',
              style: Theme.of(
                context,
              ).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w900),
            ),
            const SizedBox(height: 22),
            const SectionTitle(title: 'Profile & display'),
            const SizedBox(height: 10),
            Card(
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(Icons.person_rounded),
                    title: const Text('Display name'),
                    subtitle: Text(account.displayName),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => _editName(context, account),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.palette_rounded),
                    title: const Text('Theme'),
                    subtitle: Text(_themeLabel(settings.themeMode)),
                    trailing: DropdownButton<ThemeMode>(
                      value: settings.themeMode,
                      underline: const SizedBox.shrink(),
                      items: const [
                        DropdownMenuItem(
                          value: ThemeMode.system,
                          child: Text('System'),
                        ),
                        DropdownMenuItem(
                          value: ThemeMode.light,
                          child: Text('Light'),
                        ),
                        DropdownMenuItem(
                          value: ThemeMode.dark,
                          child: Text('Dark'),
                        ),
                      ],
                      onChanged: (value) {
                        if (value != null) settings.updateTheme(value);
                      },
                    ),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.currency_exchange_rounded),
                    title: const Text('Currency'),
                    trailing: DropdownButton<String>(
                      value: settings.currency,
                      underline: const SizedBox.shrink(),
                      items: const ['₹', '\$', '€', '£']
                          .map(
                            (value) => DropdownMenuItem(
                              value: value,
                              child: Text(value),
                            ),
                          )
                          .toList(),
                      onChanged: (value) {
                        if (value != null) settings.updateCurrency(value);
                      },
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            Card(
              child: ListTile(
                leading: const Icon(Icons.verified_user_rounded),
                title: Text(
                  account.email.isEmpty ? 'Signed in' : account.email,
                ),
                subtitle: const Text(
                  'Your profile and finance data sync through Supabase',
                ),
                trailing: TextButton(
                  onPressed: account.signOut,
                  child: const Text('Sign out'),
                ),
              ),
            ),
            const SizedBox(height: 26),
            const SectionTitle(title: 'Privacy & reminders'),
            const SizedBox(height: 10),
            Card(
              child: Column(
                children: [
                  if (!kIsWeb)
                    SwitchListTile(
                      secondary: const Icon(Icons.fingerprint_rounded),
                      title: const Text('Biometric lock'),
                      subtitle: const Text('Protect app access on this device'),
                      value: settings.biometricEnabled,
                      onChanged: (value) =>
                          _toggleBiometrics(context, settings, value),
                    ),
                  if (!kIsWeb) const Divider(height: 1),
                  SwitchListTile(
                    secondary: const Icon(Icons.notifications_active_rounded),
                    title: const Text('Expense reminders'),
                    subtitle: const Text(
                      'Daily logging and monthly budget nudges',
                    ),
                    value: settings.remindersEnabled,
                    onChanged: settings.updateReminders,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 26),
            const SectionTitle(title: 'AI & data'),
            const SizedBox(height: 10),
            Card(
              child: Column(
                children: [
                  ListTile(
                    leading: Icon(
                      Icons.auto_awesome_rounded,
                      color: ai.isConfigured ? Colors.green : Colors.orange,
                    ),
                    title: const Text('OpenAI integration'),
                    subtitle: Text(
                      ai.isConfigured
                          ? 'Configured through environment'
                          : 'Offline estimates are active',
                    ),
                    trailing: Text(
                      ai.isConfigured ? 'Connected' : 'No API key',
                      style: TextStyle(
                        color: ai.isConfigured ? Colors.green : Colors.orange,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.shield_outlined),
                    title: const Text('Supabase cloud sync'),
                    subtitle: const Text(
                      'Finance records are stored in your account and protected by row level security.',
                    ),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.sync_rounded),
                    title: const Text('Live sync'),
                    subtitle: const Text(
                      'Changes from your other signed-in sessions update automatically.',
                    ),
                    trailing: const Icon(
                      Icons.bolt_rounded,
                      color: Color(0xFF23B5D3),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 28),
            Center(
              child: Text(
                'AI Expense Tracker • Version 1.0.0',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _themeLabel(ThemeMode mode) => switch (mode) {
    ThemeMode.system => 'Follow device settings',
    ThemeMode.light => 'Always light',
    ThemeMode.dark => 'Always dark',
  };

  Future<void> _editName(
    BuildContext context,
    AccountController account,
  ) async {
    final controller = TextEditingController(text: account.displayName);
    final value = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Display name'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(labelText: 'Your name'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, controller.text),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    if (value != null) {
      try {
        await account.saveDisplayName(value);
      } catch (error) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Could not update your profile: $error')),
          );
        }
      }
    }
  }

  Future<void> _toggleBiometrics(
    BuildContext context,
    SettingsController settings,
    bool value,
  ) async {
    if (!value) {
      await settings.updateBiometrics(false);
      return;
    }
    try {
      final auth = LocalAuthentication();
      final supported = await auth.isDeviceSupported();
      final authenticated =
          supported &&
          await auth.authenticate(
            localizedReason: 'Enable biometric protection for your finances',
          );
      if (authenticated) await settings.updateBiometrics(true);
      if (!authenticated && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Biometric authentication was not enabled.'),
          ),
        );
      }
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Biometrics are not available on this device.'),
          ),
        );
      }
    }
  }
}
