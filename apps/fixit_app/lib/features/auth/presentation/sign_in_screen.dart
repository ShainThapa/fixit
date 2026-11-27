import 'package:fixit_core/fixit_core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../common/fixit_ui.dart';

final _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

/// Email + password (demo accounts included), a create-account mode, and
/// Google when the server has it switched on.
class SignInScreen extends ConsumerStatefulWidget {
  const SignInScreen({super.key});

  @override
  ConsumerState<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends ConsumerState<SignInScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _busy = false;
  bool _creating = false;
  bool _showPassword = false;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  String? _validateEmail(String? v) => _emailPattern.hasMatch(v?.trim() ?? '') ? null : context.l10n.emailInvalid;

  /// The server's common auth errors, in the user's language.
  String _authMessage(AuthFailure e) {
    final l10n = context.l10n;
    if (e.isNetwork) return l10n.errorOffline;
    final m = e.message.toLowerCase();
    if (m.contains('email not confirmed')) return l10n.emailNotConfirmed;
    if (m.contains('invalid login credentials')) return l10n.invalidLogin;
    if (m.contains('already registered') || m.contains('already been registered')) return l10n.alreadyRegistered;
    return e.message;
  }

  Future<void> _run(Future<void> Function(AuthRepository repo) action) async {
    setState(() => _busy = true);
    try {
      await action(ref.read(authRepositoryProvider));
    } on AuthFailure catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(_authMessage(e))),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  String? _validatePassword(String? v) {
    final password = v ?? '';
    if (password.isEmpty) return context.l10n.fieldRequired;
    if (_creating && password.length < 6) return context.l10n.passwordTooShort;
    return null;
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final email = _email.text.trim();
    final password = _password.text;
    if (!_creating) {
      // On success the auth state changes and the router moves on by itself.
      await _run((repo) => repo.signInWithPassword(email: email, password: password));
      return;
    }
    final role = ref.read(settingsProvider).pendingRole;
    await _run((repo) async {
      final signedIn = await repo.signUpWithPassword(email: email, password: password, role: role);
      // Not signed in yet: the server wants the email confirmed first.
      if (!signedIn && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l10n.confirmEmailSent)));
        setState(() => _creating = false);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);

    return Scaffold(
      body: FixitBackdrop(
        child: SafeArea(
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                const FixitTopBar(),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(16, 24, 16, 24),
                    children: [
                      const Center(child: FixitLogoMark(size: 80)),
                      const SizedBox(height: 16),
                      Text(
                        _creating ? l10n.createAccountTitle : l10n.signInTitle,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.headlineMedium?.copyWith(
                          fontSize: 28,
                          height: 36 / 28,
                          fontWeight: FontWeight.w700,
                          letterSpacing: -0.56,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _creating ? l10n.createAccountSubtitle : l10n.signInSubtitle,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                      ),
                      const SizedBox(height: FixitSpacing.lg),
                      // Hidden when the server has Google switched off (e.g. the local
                      // backend), where tapping it would open a page that can't load.
                      if (ref.watch(googleSignInEnabledProvider).value ?? false) ...[
                        OutlinedButton.icon(
                          onPressed: _busy ? null : () => _run((repo) => repo.signInWithGoogle()),
                          icon: SvgPicture.asset('assets/google_g.svg', width: 20, height: 20),
                          label: Text(l10n.continueWithGoogle),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 20),
                          child: Row(
                            children: [
                              const Expanded(child: Divider()),
                              ConstrainedBox(
                                constraints: BoxConstraints(maxWidth: MediaQuery.sizeOf(context).width * 0.6),
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 12),
                                  child: Text(
                                    l10n.orContinueWithEmail,
                                    textAlign: TextAlign.center,
                                    style: theme.textTheme.labelMedium?.copyWith(
                                      color: theme.colorScheme.onSurfaceVariant,
                                    ),
                                  ),
                                ),
                              ),
                              const Expanded(child: Divider()),
                            ],
                          ),
                        ),
                      ],
                      LabeledField(
                        label: l10n.emailLabel,
                        child: TextFormField(
                          key: const ValueKey('email'),
                          controller: _email,
                          keyboardType: TextInputType.emailAddress,
                          autofillHints: const [AutofillHints.email],
                          textInputAction: TextInputAction.next,
                          decoration: const InputDecoration(
                            hintText: 'yourname@example.com',
                            prefixIcon: Icon(Icons.mail_outline, size: 20),
                          ),
                          validator: _validateEmail,
                        ),
                      ),
                      const SizedBox(height: 14),
                      LabeledField(
                        label: l10n.passwordLabel,
                        child: TextFormField(
                          key: const ValueKey('password'),
                          controller: _password,
                          obscureText: !_showPassword,
                          autofillHints: [_creating ? AutofillHints.newPassword : AutofillHints.password],
                          textInputAction: TextInputAction.done,
                          decoration: InputDecoration(
                            prefixIcon: const Icon(Icons.lock_outline, size: 20),
                            suffixIcon: IconButton(
                              icon: Icon(_showPassword ? Icons.visibility_off_outlined : Icons.visibility_outlined),
                              tooltip: _showPassword ? l10n.hidePassword : l10n.showPassword,
                              onPressed: () => setState(() => _showPassword = !_showPassword),
                            ),
                          ),
                          validator: _validatePassword,
                          onFieldSubmitted: (_) => _submit(),
                        ),
                      ),
                      const SizedBox(height: 14),
                      ActionButton(
                        key: const ValueKey('authSubmit'),
                        label: _creating ? l10n.createAccount : l10n.signIn,
                        busy: _busy,
                        onPressed: _submit,
                      ),
                      const SizedBox(height: FixitSpacing.sm),
                      Wrap(
                        alignment: WrapAlignment.center,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(
                            _creating ? l10n.haveAccountPrompt : l10n.noAccountPrompt,
                            style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                          ),
                          TextButton(
                            onPressed: _busy ? null : () => setState(() => _creating = !_creating),
                            child: Text(_creating ? l10n.signIn : l10n.createAccount),
                          ),
                        ],
                      ),
                      const SizedBox(height: FixitSpacing.lg),
                      Center(
                        child: InfoPill(
                          icon: Icons.verified_user_outlined,
                          label: l10n.secureNetwork,
                          foreground: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
