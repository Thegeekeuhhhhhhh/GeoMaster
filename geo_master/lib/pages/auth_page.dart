import 'package:flutter/material.dart';
import '../enums/sign_in_provider.dart';
import '../l10n/app_strings.dart';
import '../services/auth_service.dart';
import '../widgets/password_field.dart';
import '../widgets/provider_icon.dart';
import 'privacy_page.dart';
import 'reset_password_page.dart';

class AuthPage extends StatefulWidget {
  final bool isModal;

  const AuthPage({super.key, this.isModal = false});

  @override
  State<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> {
  final l10n = AppStrings.current;

  bool _isLogin = true;
  bool _loading = false;
  String? _error;

  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submitEmailPassword() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      if (_isLogin) {
        await AuthService.signInWithEmail(
          _emailController.text.trim(),
          _passwordController.text,
        );
      } else {
        await AuthService.signUpWithEmail(
          _emailController.text.trim(),
          _passwordController.text,
        );
      }
      if (mounted) {
        Navigator.pop(context, true);
      }
    } catch (e) {
      _showError(e);
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  /// Network errors contain internal URLs, so only show messages meant for users.
  void _showError(Object e) {
    debugPrint('Authentication failed: $e');
    if (!mounted) return;
    setState(() => _error = e is AuthException ? e.message : l10n.genericError);
  }

  Future<void> _submitOAuth(SignInProvider provider) async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      // Not signed in yet: the browser is leaving the app for the provider.
      await AuthService.signInWithProvider(provider);
    } catch (e) {
      _showError(e);
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  Widget _oauthButton(SignInProvider provider) {
    final colorScheme = Theme.of(context).colorScheme;
    return OutlinedButton.icon(
      onPressed: _loading ? null : () => _submitOAuth(provider),
      icon: ProviderIcon(provider),
      label: Text(l10n.continueWith.replaceFirst('{name}', provider.label)),
      style: OutlinedButton.styleFrom(
        foregroundColor: colorScheme.onSurface,
        side: BorderSide(color: colorScheme.outline),
        padding: const EdgeInsets.symmetric(vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    final content = SingleChildScrollView(
      padding: const EdgeInsets.all(28),
      child: AutofillGroup(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Title
            Semantics(
              header: true,
              child: Text(
                _isLogin ? l10n.signInTitle : l10n.signUpTitle,
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  color: colorScheme.primary,
                ),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              _isLogin ? l10n.signInSubtitle : l10n.signUpSubtitle,
              style: TextStyle(
                color: colorScheme.onSurfaceVariant,
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 28),

            // Email field
            TextField(
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.email],
              decoration: InputDecoration(
                labelText: l10n.email,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                prefixIcon: const Icon(Icons.email_outlined),
              ),
            ),
            const SizedBox(height: 14),

            // Password field
            PasswordField(
              controller: _passwordController,
              label: l10n.password,
              isNew: !_isLogin,
              onSubmitted: _submitEmailPassword,
            ),
            const SizedBox(height: 6),

            if (_isLogin)
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: TextButton(
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ResetPasswordPage(
                        email: _emailController.text.trim(),
                      ),
                    ),
                  ),
                  child: Text(l10n.forgotPassword),
                ),
              ),

            // Error message
            if (_error != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Semantics(
                  liveRegion: true,
                  child: Text(
                    _error!,
                    style: TextStyle(color: colorScheme.error, fontSize: 14),
                  ),
                ),
              ),

            const SizedBox(height: 20),

            // Submit button
            ElevatedButton(
              onPressed: _loading ? null : _submitEmailPassword,
              style: ElevatedButton.styleFrom(
                backgroundColor: colorScheme.primary,
                foregroundColor: colorScheme.onPrimary,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: _loading
                  ? SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                        semanticsLabel: l10n.signingIn,
                        color: colorScheme.onPrimary,
                        strokeWidth: 2,
                      ),
                    )
                  : Text(
                      _isLogin ? l10n.signIn : l10n.signUp,
                      style: const TextStyle(fontSize: 16),
                    ),
            ),

            const SizedBox(height: 20),

            // Divider
            Row(
              children: [
                const Expanded(child: Divider()),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Text(
                    l10n.or,
                    style: TextStyle(color: colorScheme.onSurfaceVariant),
                  ),
                ),
                const Expanded(child: Divider()),
              ],
            ),

            const SizedBox(height: 20),

            for (final provider in SignInProvider.values)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _oauthButton(provider),
              ),
            const SizedBox(height: 12),

            // Toggle login / signup
            Wrap(
              alignment: WrapAlignment.center,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  _isLogin ? '${l10n.noAccount} ' : '${l10n.hasAccount} ',
                  style: TextStyle(color: colorScheme.onSurfaceVariant),
                ),
                TextButton(
                  onPressed: () => setState(() {
                    _isLogin = !_isLogin;
                    _error = null;
                  }),
                  child: Text(
                    _isLogin ? l10n.signUp : l10n.signIn,
                    style: TextStyle(
                      color: colorScheme.primary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),

            TextButton(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const PrivacyPage()),
              ),
              child: Text(l10n.privacy),
            ),

            // Skip option when shown as modal
            if (widget.isModal) ...[
              const SizedBox(height: 12),
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: Text(
                  l10n.continueAsGuest,
                  style: TextStyle(color: colorScheme.onSurfaceVariant),
                ),
              ),
            ],
          ],
        ),
      ),
    );

    if (widget.isModal) {
      return content;
    }

    return Scaffold(
      backgroundColor: colorScheme.surface,
      appBar: AppBar(
        backgroundColor: colorScheme.surface,
        leading: BackButton(color: colorScheme.primary),
      ),
      body: SafeArea(child: content),
    );
  }
}
