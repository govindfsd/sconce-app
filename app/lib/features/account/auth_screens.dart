// Welcome, sign in, create account, reset password, check your email.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../core/util/messages.dart';
import '../../data/auth/auth_service.dart';
import '../../l10n/gen/app_localizations.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context).textTheme;
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            const Spacer(),
            Icon(Icons.shield_outlined, size: 72, color: Theme.of(context).colorScheme.primary),
            const SizedBox(height: 24),
            Text(l.welcomeTitle, style: t.headlineMedium, textAlign: TextAlign.center),
            const SizedBox(height: 12),
            Text(l.welcomeBody, style: t.bodyLarge, textAlign: TextAlign.center),
            const Spacer(flex: 2),
            FilledButton(onPressed: () => context.push('/sign-up'), child: Text(l.welcomeCreateAccount)),
            const SizedBox(height: 12),
            OutlinedButton(onPressed: () => context.push('/sign-in'), child: Text(l.welcomeSignIn)),
          ]),
        ),
      ),
    );
  }
}

/// Inline error banner: announced by screen readers, never a dead end.
class FormErrorBanner extends StatelessWidget {
  const FormErrorBanner(this.message, {super.key});
  final String message;

  @override
  Widget build(BuildContext context) {
    final s = Theme.of(context).colorScheme;
    return Semantics(
      liveRegion: true,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(color: s.errorContainer, borderRadius: BorderRadius.circular(12)),
        child: Row(children: [
          Icon(Icons.error_outline, color: s.onErrorContainer),
          const SizedBox(width: 12),
          Expanded(child: Text(message, style: TextStyle(color: s.onErrorContainer, fontSize: 15))),
        ]),
      ),
    );
  }
}

/// Sign in and create account share one form.
class AuthFormScreen extends ConsumerStatefulWidget {
  const AuthFormScreen({super.key, required this.signUp});
  final bool signUp;

  @override
  ConsumerState<AuthFormScreen> createState() => _AuthFormScreenState();
}

class _AuthFormScreenState extends ConsumerState<AuthFormScreen> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _busy = false;
  bool _hide = true;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    final auth = ref.read(authServiceProvider);
    try {
      if (widget.signUp) {
        await auth.signUp(email: _email.text, password: _password.text, displayName: _name.text);
      } else {
        await auth.signIn(email: _email.text, password: _password.text);
      }
      // The router redirects once the user is signed in.
    } catch (e) {
      if (mounted) setState(() => _error = errorMessage(AppLocalizations.of(context), e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _google() async {
    setState(() => _error = null);
    try {
      await ref.read(authServiceProvider).signInWithGoogle();
    } on AuthError catch (e) {
      if (e.code != AuthError.cancelled && mounted) setState(() => _error = errorMessage(AppLocalizations.of(context), e));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(widget.signUp ? l.authSignUpTitle : l.authSignInTitle)),
      body: SafeArea(
        child: Form(
          key: _form,
          child: ListView(padding: const EdgeInsets.all(24), children: [
            if (_error != null) ...[FormErrorBanner(_error!), const SizedBox(height: 16)],
            if (widget.signUp) ...[
              TextFormField(
                key: const Key('name'),
                controller: _name,
                textCapitalization: TextCapitalization.words,
                autofillHints: const [AutofillHints.name],
                textInputAction: TextInputAction.next,
                decoration: InputDecoration(labelText: l.authName),
                validator: (v) => (v ?? '').trim().isEmpty ? l.authErrorNameMissing : null,
              ),
              const SizedBox(height: 16),
            ],
            TextFormField(
              key: const Key('email'),
              controller: _email,
              keyboardType: TextInputType.emailAddress,
              autofillHints: const [AutofillHints.email],
              autocorrect: false,
              textInputAction: TextInputAction.next,
              decoration: InputDecoration(labelText: l.authEmail),
              validator: (v) => looksLikeEmail(v ?? '') ? null : l.authErrorInvalidEmail,
            ),
            const SizedBox(height: 16),
            TextFormField(
              key: const Key('password'),
              controller: _password,
              obscureText: _hide,
              autofillHints: [widget.signUp ? AutofillHints.newPassword : AutofillHints.password],
              textInputAction: TextInputAction.done,
              onFieldSubmitted: (_) => _submit(),
              decoration: InputDecoration(
                labelText: l.authPassword,
                helperText: widget.signUp ? l.authPasswordHint : null,
                suffixIcon: IconButton(
                  icon: Icon(_hide ? Icons.visibility_outlined : Icons.visibility_off_outlined),
                  onPressed: () => setState(() => _hide = !_hide),
                ),
              ),
              validator: (v) => widget.signUp && (v ?? '').length < 8 ? l.authErrorWeakPassword : ((v ?? '').isEmpty ? l.authErrorWeakPassword : null),
            ),
            if (!widget.signUp)
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(onPressed: () => context.push('/reset'), child: Text(l.authForgotPassword)),
              ),
            const SizedBox(height: 24),
            FilledButton(
              key: const Key('submit'),
              onPressed: _busy ? null : _submit,
              child: _busy
                  ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2.5))
                  : Text(widget.signUp ? l.authSignUpButton : l.authSignInButton),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(onPressed: _busy ? null : _google, icon: const Icon(Icons.account_circle_outlined), label: Text(l.authGoogle)),
          ]),
        ),
      ),
    );
  }
}

class ResetPasswordScreen extends ConsumerStatefulWidget {
  const ResetPasswordScreen({super.key});
  @override
  ConsumerState<ResetPasswordScreen> createState() => _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends ConsumerState<ResetPasswordScreen> {
  final _email = TextEditingController();
  bool _sent = false, _busy = false;
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final l = AppLocalizations.of(context);
    if (!looksLikeEmail(_email.text)) {
      setState(() => _error = l.authErrorInvalidEmail);
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref.read(authServiceProvider).sendPasswordReset(_email.text.trim());
      setState(() => _sent = true);
    } catch (e) {
      setState(() => _error = errorMessage(l, e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l.authResetTitle)),
      body: SafeArea(
        child: ListView(padding: const EdgeInsets.all(24), children: [
          Text(l.authResetBody, style: Theme.of(context).textTheme.bodyLarge),
          const SizedBox(height: 24),
          if (_error != null) ...[FormErrorBanner(_error!), const SizedBox(height: 16)],
          TextField(
            controller: _email,
            keyboardType: TextInputType.emailAddress,
            autocorrect: false,
            decoration: InputDecoration(labelText: l.authEmail),
          ),
          const SizedBox(height: 24),
          if (_sent)
            Semantics(liveRegion: true, child: Text(l.authResetSent, style: Theme.of(context).textTheme.titleMedium))
          else
            FilledButton(onPressed: _busy ? null : _send, child: Text(l.authResetButton)),
        ]),
      ),
    );
  }
}

class VerifyEmailScreen extends ConsumerStatefulWidget {
  const VerifyEmailScreen({super.key});
  @override
  ConsumerState<VerifyEmailScreen> createState() => _VerifyEmailScreenState();
}

class _VerifyEmailScreenState extends ConsumerState<VerifyEmailScreen> {
  String? _note;

  Future<void> _check() async {
    final u = await ref.read(authServiceProvider).reload();
    if (!mounted) return;
    if (u != null && !u.emailVerified) setState(() => _note = AppLocalizations.of(context).authVerifyStill);
    ref.invalidate(authUserProvider);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final email = ref.watch(authServiceProvider).currentUser?.email ?? '';
    return Scaffold(
      appBar: AppBar(
        title: Text(l.authVerifyTitle),
        actions: [TextButton(onPressed: () => ref.read(authServiceProvider).signOut(), child: Text(l.commonBack))],
      ),
      body: SafeArea(
        child: ListView(padding: const EdgeInsets.all(24), children: [
          Icon(Icons.mark_email_unread_outlined, size: 64, color: Theme.of(context).colorScheme.primary),
          const SizedBox(height: 16),
          Text(l.authVerifyBody(email), style: Theme.of(context).textTheme.bodyLarge, textAlign: TextAlign.center),
          if (_note != null) ...[const SizedBox(height: 16), FormErrorBanner(_note!)],
          const SizedBox(height: 32),
          FilledButton(onPressed: _check, child: Text(l.authVerifyDone)),
          const SizedBox(height: 12),
          OutlinedButton(onPressed: () => ref.read(authServiceProvider).sendEmailVerification(), child: Text(l.authVerifyResend)),
        ]),
      ),
    );
  }
}
