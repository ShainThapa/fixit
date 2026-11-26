import 'package:fixit_core/fixit_core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../common/fixit_ui.dart';

/// Enter the 6-digit email code. On success the auth state changes and the
/// router moves on by itself (to profile setup or home).
class VerifyCodeScreen extends ConsumerStatefulWidget {
  const VerifyCodeScreen({super.key, required this.email});
  final String email;

  @override
  ConsumerState<VerifyCodeScreen> createState() => _VerifyCodeScreenState();
}

class _VerifyCodeScreenState extends ConsumerState<VerifyCodeScreen> {
  final _formKey = GlobalKey<FormState>();
  final _code = TextEditingController();
  bool _busy = false;

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  Future<void> _guard(Future<void> Function() action) async {
    setState(() => _busy = true);
    try {
      await action();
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

  Future<void> _verify() async {
    if (!_formKey.currentState!.validate()) return;
    await _guard(() => ref.read(authRepositoryProvider).verifyEmailOtp(email: widget.email, code: _code.text));
  }

  Future<void> _resend() => _guard(() async {
    await ref.read(authRepositoryProvider).sendEmailOtp(widget.email, role: ref.read(settingsProvider).pendingRole);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l10n.codeSent)));
    }
  });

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
                      Center(
                        child: Container(
                          width: 80,
                          height: 80,
                          decoration: BoxDecoration(
                            color: theme.colorScheme.surfaceContainerLowest,
                            borderRadius: BorderRadius.circular(FixitRadius.card),
                            border: Border.all(color: FixitColors.outlineSoft),
                          ),
                          child: Icon(Icons.mark_email_read_outlined, size: 36, color: theme.colorScheme.primary),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        l10n.verifyTitle,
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
                        l10n.verifyBody(widget.email),
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                      ),
                      const SizedBox(height: FixitSpacing.lg),
                      LabeledField(
                        label: l10n.codeLabel,
                        child: TextFormField(
                          controller: _code,
                          autofocus: true,
                          keyboardType: TextInputType.number,
                          autofillHints: const [AutofillHints.oneTimeCode],
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                            LengthLimitingTextInputFormatter(6),
                          ],
                          textAlign: TextAlign.center,
                          style: theme.textTheme.headlineSmall?.copyWith(letterSpacing: 8, fontWeight: FontWeight.w600),
                          decoration: const InputDecoration(hintText: '••••••'),
                          validator: (v) => (v ?? '').length == 6 ? null : l10n.codeInvalid,
                          onFieldSubmitted: (_) => _verify(),
                        ),
                      ),
                      const SizedBox(height: 14),
                      ActionButton(label: l10n.verify, busy: _busy, onPressed: _verify),
                      const SizedBox(height: FixitSpacing.sm),
                      Center(
                        child: TextButton(onPressed: _busy ? null : _resend, child: Text(l10n.resendCode)),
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
