import 'package:fixit_core/fixit_core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';

import '../../../common/bottom_action.dart';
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

  String? _validateEmail(String? v) =>
      _emailPattern.hasMatch(v?.trim() ?? '') ? null : context.l10n.emailInvalid;

  Future<void> _run(Future<void> Function(AuthRepository repo) action) async {
    setState(() => _busy = true);
    try {
      await action(ref.read(authRepositoryProvider));
    } on AuthFailure catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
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
    await _run(
      (repo) => repo.signInWithPassword(email: _email.text.trim(), password: _password.text),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.signInTitle)),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: BottomActionLayout(
            action: FilledButton(
              onPressed: _busy ? null : _sendCode,
              child: _busy
                  ? const SizedBox.square(
                      dimension: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(l10n.sendCode),
            ),
            body: ListView(
              padding: const EdgeInsets.all(FixitSpacing.lg),
              children: [
                Text(
                  l10n.signInSubtitle,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: FixitSpacing.lg),
                TextFormField(
                  controller: _email,
                  keyboardType: TextInputType.emailAddress,
                  autofillHints: const [AutofillHints.email],
                  textInputAction: TextInputAction.done,
                  decoration: InputDecoration(labelText: l10n.emailLabel),
                  validator: _validateEmail,
                  onFieldSubmitted: (_) => _sendCode(),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: FixitSpacing.md),
                  child: Row(
                    children: [
                      const Expanded(child: Divider()),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: FixitSpacing.sm),
                        child: Text(l10n.or),
                      ),
                      const Expanded(child: Divider()),
                    ],
                  ),
                ),
                OutlinedButton.icon(
                  onPressed: _busy ? null : () => _run((repo) => repo.signInWithGoogle()),
                  icon: SvgPicture.asset('assets/google_g.svg', width: 20, height: 20),
                  label: Text(l10n.continueWithGoogle),
                ),
                const SizedBox(height: FixitSpacing.lg),
                // Demo accounts (seeded, password login) so testers and markers
                // don't need an inbox. Uses the same email field above.
                ExpansionTile(
                  tilePadding: EdgeInsets.zero,
                  leading: const Icon(Icons.science_outlined),
                  title: Text(l10n.demoLoginTitle),
                  children: [
                    TextFormField(
                      controller: _password,
                      obscureText: true,
                      decoration: InputDecoration(labelText: l10n.passwordLabel),
                      // Required only for the demo button, not for "Send code".
                      validator: (v) => _demoTried && (v ?? '').isEmpty ? l10n.fieldRequired : null,
                      onFieldSubmitted: (_) => _demoSignIn(),
                    ),
                    const SizedBox(height: FixitSpacing.sm),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton(
                        onPressed: _busy ? null : _demoSignIn,
                        child: Text(l10n.signIn),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
