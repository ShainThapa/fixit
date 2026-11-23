import 'package:fixit_core/fixit_core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../common/bottom_action.dart';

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
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _verify() async {
    if (!_formKey.currentState!.validate()) return;
    await _guard(
      () => ref.read(authRepositoryProvider).verifyEmailOtp(email: widget.email, code: _code.text),
    );
  }

  Future<void> _resend() => _guard(() async {
    await ref
        .read(authRepositoryProvider)
        .sendEmailOtp(widget.email, role: ref.read(settingsProvider).pendingRole);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l10n.codeSent)));
    }
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.verifyTitle)),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: BottomActionLayout(
            action: FilledButton(onPressed: _busy ? null : _verify, child: Text(l10n.verify)),
            body: ListView(
              padding: const EdgeInsets.all(FixitSpacing.lg),
              children: [
                Text(l10n.verifyBody(widget.email), style: Theme.of(context).textTheme.bodyLarge),
                const SizedBox(height: FixitSpacing.lg),
                TextFormField(
                  controller: _code,
                  autofocus: true,
                  keyboardType: TextInputType.number,
                  autofillHints: const [AutofillHints.oneTimeCode],
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(6),
                  ],
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(letterSpacing: 8),
                  decoration: InputDecoration(labelText: l10n.codeLabel),
                  validator: (v) => (v ?? '').length == 6 ? null : l10n.codeInvalid,
                  onFieldSubmitted: (_) => _verify(),
                ),
                const SizedBox(height: FixitSpacing.sm),
                TextButton(onPressed: _busy ? null : _resend, child: Text(l10n.resendCode)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
