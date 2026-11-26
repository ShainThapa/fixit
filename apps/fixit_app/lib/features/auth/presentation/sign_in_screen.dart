import 'package:fixit_core/fixit_core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';

import '../../../common/fixit_ui.dart';
import '../../../router/app_stage.dart';

final _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

/// Email OTP (main path), Google, and a demo password login for testers.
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
  bool _demoTried = false;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  String? _validateEmail(String? v) => _emailPattern.hasMatch(v?.trim() ?? '') ? null : context.l10n.emailInvalid;

  Future<void> _run(Future<void> Function(AuthRepository repo) action) async {
    setState(() => _busy = true);
    try {
      await action(ref.read(authRepositoryProvider));
    } on AuthFailure catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.isNetwork ? context.l10n.errorOffline : e.message)),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _sendCode() async {
    _demoTried = false;
    if (!_formKey.currentState!.validate()) return;
    final email = _email.text.trim();
    final role = ref.read(settingsProvider).pendingRole;
    await _run((repo) async {
      await repo.sendEmailOtp(email, role: role);
      if (mounted) {
        context.push(Uri(path: Routes.verify, queryParameters: {'email': email}).toString());
      }
    });
  }

  Future<void> _demoSignIn() async {
    _demoTried = true;
    if (!_formKey.currentState!.validate()) return;
    await _run((repo) => repo.signInWithPassword(email: _email.text.trim(), password: _password.text));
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
                        l10n.signInTitle,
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
                        l10n.signInSubtitle,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                      ),
                      const SizedBox(height: FixitSpacing.lg),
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
                      LabeledField(
                        label: l10n.emailLabel,
                        child: TextFormField(
                          key: const ValueKey('email'),
                          controller: _email,
                          keyboardType: TextInputType.emailAddress,
                          autofillHints: const [AutofillHints.email],
                          textInputAction: TextInputAction.done,
                          decoration: const InputDecoration(
                            hintText: 'yourname@example.com',
                            prefixIcon: Icon(Icons.mail_outline, size: 20),
                          ),
                          validator: _validateEmail,
                          onFieldSubmitted: (_) => _sendCode(),
                        ),
                      ),
                      const SizedBox(height: 14),
                      ActionButton(label: l10n.sendCode, busy: _busy, onPressed: _sendCode),
                      const SizedBox(height: FixitSpacing.lg),
                      Center(
                        child: InfoPill(
                          icon: Icons.verified_user_outlined,
                          label: l10n.secureNetwork,
                          foreground: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: FixitSpacing.lg),
                      // Demo accounts (seeded, password login) so testers and markers
                      // don't need an inbox. Uses the same email field above.
                      ExpansionTile(
                        tilePadding: EdgeInsets.zero,
                        shape: const Border(),
                        collapsedShape: const Border(),
                        leading: const Icon(Icons.science_outlined),
                        title: Text(l10n.demoLoginTitle, style: theme.textTheme.bodyMedium),
                        children: [
                          TextFormField(
                            controller: _password,
                            obscureText: true,
                            decoration: InputDecoration(
                              labelText: l10n.passwordLabel,
                              prefixIcon: const Icon(Icons.lock_outline, size: 20),
                            ),
                            // Required only for the demo button, not for "Send code".
                            validator: (v) => _demoTried && (v ?? '').isEmpty ? l10n.fieldRequired : null,
                            onFieldSubmitted: (_) => _demoSignIn(),
                          ),
                          const SizedBox(height: FixitSpacing.sm),
                          SizedBox(
                            width: double.infinity,
                            child: OutlinedButton(onPressed: _busy ? null : _demoSignIn, child: Text(l10n.signIn)),
                          ),
                        ],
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
