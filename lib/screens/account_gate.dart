import 'package:expense_tracker/providers/app_providers.dart';
import 'package:expense_tracker/screens/local_auth_gate.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AccountGate extends ConsumerWidget {
  const AccountGate({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final account = ref.watch(accountControllerProvider);
    if (account.loading && account.user != null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (account.user == null) return const AccountScreen();
    return const LocalAuthGate();
  }
}

class AccountScreen extends ConsumerStatefulWidget {
  const AccountScreen({super.key});

  @override
  ConsumerState<AccountScreen> createState() => _AccountScreenState();
}

class _AccountScreenState extends ConsumerState<AccountScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _create = false;
  bool _resendingConfirmation = false;
  String? _message;
  bool _messageIsError = false;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final account = ref.watch(accountControllerProvider);
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF15172B), Color(0xFF302C65), Color(0xFF6959D9)],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(22),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 460),
                child: Card(
                  color: Colors.white.withValues(alpha: .97),
                  child: Padding(
                    padding: const EdgeInsets.all(26),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            height: 58,
                            width: 58,
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [Color(0xFF7868F5), Color(0xFF37CFA5)],
                              ),
                              borderRadius: BorderRadius.circular(19),
                            ),
                            child: const Icon(
                              Icons.account_balance_wallet_rounded,
                              color: Colors.white,
                              size: 30,
                            ),
                          ),
                          const SizedBox(height: 22),
                          Text(
                            _create
                                ? 'Make money feel clear.'
                                : 'Welcome back.',
                            style: Theme.of(context).textTheme.headlineSmall
                                ?.copyWith(
                                  fontWeight: FontWeight.w900,
                                  color: const Color(0xFF191B2C),
                                ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            _create
                                ? 'Create your private finance space.'
                                : 'Sign in to your private finance space.',
                            style: TextStyle(color: Colors.blueGrey.shade700),
                          ),
                          const SizedBox(height: 24),
                          if (_create) ...[
                            TextFormField(
                              controller: _name,
                              textCapitalization: TextCapitalization.words,
                              decoration: const InputDecoration(
                                labelText: 'Your name',
                                prefixIcon: Icon(Icons.person_outline_rounded),
                              ),
                              validator: (value) =>
                                  _create &&
                                      (value == null || value.trim().isEmpty)
                                  ? 'Enter your name'
                                  : null,
                            ),
                            const SizedBox(height: 12),
                          ],
                          TextFormField(
                            controller: _email,
                            keyboardType: TextInputType.emailAddress,
                            autofillHints: const [AutofillHints.email],
                            decoration: const InputDecoration(
                              labelText: 'Email',
                              prefixIcon: Icon(Icons.alternate_email_rounded),
                            ),
                            validator: (value) =>
                                value == null || !value.contains('@')
                                ? 'Enter a valid email'
                                : null,
                          ),
                          const SizedBox(height: 12),
                          TextFormField(
                            controller: _password,
                            obscureText: true,
                            autofillHints: _create
                                ? const [AutofillHints.newPassword]
                                : const [AutofillHints.password],
                            decoration: const InputDecoration(
                              labelText: 'Password',
                              prefixIcon: Icon(Icons.lock_outline_rounded),
                            ),
                            validator: (value) => (value?.length ?? 0) < 6
                                ? 'Use at least 6 characters'
                                : null,
                          ),
                          if (_message != null) ...[
                            const SizedBox(height: 14),
                            Text(
                              _message!,
                              style: TextStyle(
                                color: _messageIsError
                                    ? colors.error
                                    : const Color(0xFF14876A),
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                          const SizedBox(height: 20),
                          FilledButton(
                            onPressed: account.loading ? null : _submit,
                            child: account.loading
                                ? const SizedBox.square(
                                    dimension: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  )
                                : Text(_create ? 'Create account' : 'Sign in'),
                          ),
                          const SizedBox(height: 8),
                          Center(
                            child: TextButton(
                              onPressed: account.loading
                                  ? null
                                  : () => setState(() {
                                      _create = !_create;
                                      _message = null;
                                    }),
                              child: Text(
                                _create
                                    ? 'Already have an account? Sign in'
                                    : 'New here? Create an account',
                              ),
                            ),
                          ),
                          if (!_create)
                            Center(
                              child: TextButton(
                                onPressed: _resendingConfirmation
                                    ? null
                                    : _resendConfirmation,
                                child: Text(
                                  _resendingConfirmation
                                      ? 'Sending confirmation email…'
                                      : 'Resend confirmation email',
                                ),
                              ),
                            ),
                          const SizedBox(height: 2),
                          const Center(
                            child: Text(
                              'Your password is handled by Supabase Auth.',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.blueGrey,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final account = ref.read(accountControllerProvider);
    try {
      if (_create) {
        final signedIn = await account.createAccount(
          name: _name.text,
          email: _email.text,
          password: _password.text,
        );
        if (!signedIn && mounted) {
          setState(() {
            _message = 'Check your email to confirm the account, then sign in.';
            _messageIsError = false;
            _create = false;
          });
        }
      } else {
        await account.signIn(email: _email.text, password: _password.text);
      }
    } on AuthException catch (error) {
      if (mounted) {
        setState(() {
          _message = error.message;
          _messageIsError = true;
        });
      }
    } catch (error) {
      if (mounted) {
        setState(() {
          _message =
              'Could not connect to your account. Check the profile migration and try again.';
          _messageIsError = true;
        });
      }
    }
  }

  Future<void> _resendConfirmation() async {
    final email = _email.text.trim();
    if (!email.contains('@')) {
      setState(() {
        _message = 'Enter your email address first.';
        _messageIsError = true;
      });
      return;
    }

    setState(() {
      _resendingConfirmation = true;
      _message = null;
    });
    try {
      await ref.read(accountControllerProvider).resendSignupConfirmation(email);
      if (mounted) {
        setState(() {
          _message =
              'A fresh confirmation email was sent. Open its newest link.';
          _messageIsError = false;
        });
      }
    } on AuthException catch (error) {
      if (mounted) {
        setState(() {
          _message = error.message;
          _messageIsError = true;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _message =
              'Could not resend the email. Check your connection and try again.';
          _messageIsError = true;
        });
      }
    } finally {
      if (mounted) setState(() => _resendingConfirmation = false);
    }
  }
}
