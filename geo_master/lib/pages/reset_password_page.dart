import 'package:flutter/material.dart';
import '../l10n/app_strings.dart';
import '../services/auth_service.dart';
import '../widgets/password_field.dart';
import 'auth_page.dart';

/// Asks for a reset link or, when opened from that link, for a new password.
class ResetPasswordPage extends StatefulWidget {
  /// From the reset link: null to ask for one, empty if it no longer works.
  final String? token;
  final String email;

  const ResetPasswordPage({super.key, this.token, this.email = ''});

  @override
  State<ResetPasswordPage> createState() => _ResetPasswordPageState();
}

class _ResetPasswordPageState extends State<ResetPasswordPage> {
  final l10n = AppStrings.current;

  late String _token = widget.token ?? '';
  late String? _error = widget.token == '' ? l10n.linkExpired : null;
  bool _loading = false;
  bool _sent = false;

  late final _emailController = TextEditingController(text: widget.email);
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_loading) return;
    setState(() {
      _loading = true;
      _sent = false;
      _error = null;
    });
    try {
      if (_token.isEmpty) {
        await AuthService.requestPasswordReset(_emailController.text.trim());
        if (mounted) setState(() => _sent = true);
      } else {
        await AuthService.resetPassword(_token, _passwordController.text);
        if (mounted) _finish();
      }
    } catch (e) {
      debugPrint('Password reset failed: $e');
      if (!mounted) return;
      setState(() {
        _error = e is AuthException ? e.message : l10n.genericError;
        // Back to the email form, to ask for another link.
        if (e is AuthException && e.code == 'INVALID_TOKEN') _token = '';
      });
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _finish() {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(l10n.passwordChanged)));
    if (AuthService.isLoggedIn) {
      Navigator.pop(context);
    } else {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const AuthPage()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final askEmail = _token.isEmpty;
    final message = _sent ? l10n.linkSent : _error;

    return Scaffold(
      backgroundColor: colorScheme.surface,
      appBar: AppBar(
        backgroundColor: colorScheme.surface,
        leading: BackButton(color: colorScheme.primary),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Semantics(
                header: true,
                child: Text(
                  askEmail ? l10n.forgotPassword : l10n.newPassword,
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                    color: colorScheme.primary,
                  ),
                ),
              ),
              const SizedBox(height: 28),
              if (askEmail) ...[
                Text(
                  l10n.resetSubtitle,
                  style: TextStyle(color: colorScheme.onSurfaceVariant),
                ),
                const SizedBox(height: 20),
                TextField(
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  autofillHints: const [AutofillHints.email],
                  decoration: InputDecoration(
                    labelText: l10n.email,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    prefixIcon: const Icon(Icons.email_outlined),
                  ),
                  onSubmitted: (_) => _submit(),
                ),
              ] else
                PasswordField(
                  controller: _passwordController,
                  label: l10n.newPassword,
                  isNew: true,
                  onSubmitted: _submit,
                ),
              if (message != null)
                Padding(
                  padding: const EdgeInsets.only(top: 14),
                  child: Semantics(
                    liveRegion: true,
                    child: Text(
                      message,
                      style: TextStyle(
                        color: _sent
                            ? colorScheme.onSurface
                            : colorScheme.error,
                      ),
                    ),
                  ),
                ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: _loading ? null : _submit,
                style: ElevatedButton.styleFrom(
                  backgroundColor: colorScheme.primary,
                  foregroundColor: colorScheme.onPrimary,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(
                  askEmail ? l10n.sendLink : l10n.save,
                  style: const TextStyle(fontSize: 16),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
