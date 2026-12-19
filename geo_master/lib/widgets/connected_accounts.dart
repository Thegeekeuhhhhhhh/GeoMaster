import 'package:flutter/material.dart';
import 'package:geo_master/enums/sign_in_provider.dart';
import 'package:geo_master/l10n/app_strings.dart';
import 'package:geo_master/services/auth_service.dart';
import 'package:geo_master/widgets/account_dialog.dart';
import 'package:geo_master/widgets/provider_icon.dart';

/// Lets the signed-in player add or remove ways to sign in.
class ConnectedAccounts extends StatefulWidget {
  const ConnectedAccounts({super.key});

  @override
  State<ConnectedAccounts> createState() => _ConnectedAccountsState();
}

class _ConnectedAccountsState extends State<ConnectedAccounts> {
  final l10n = AppStrings.current;

  /// Null until they are loaded.
  List<LinkedAccount>? _accounts;
  bool _busy = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _run(_load);
  }

  Future<void> _load() async {
    final accounts = await AuthService.linkedAccounts();
    if (mounted) setState(() => _accounts = accounts);
  }

  Future<void> _run(Future<void> Function() action) async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await action();
    } catch (e) {
      debugPrint('Connected accounts: $e');
      if (!mounted) return;
      _error = e is AuthException ? e.message : l10n.genericError;
    }
    if (mounted) setState(() => _busy = false);
  }

  Future<void> _connect(SignInProvider provider) async {
    try {
      await AuthService.linkProvider(provider);
    } on AuthException catch (e) {
      if (e.code != 'EMAIL_NOT_VERIFIED') rethrow;
      if (await _confirmEmail()) await AuthService.linkProvider(provider);
    }
  }

  Future<bool> _confirmEmail() async {
    await AuthService.sendEmailCode();
    if (!mounted) return false;
    var code = '';
    final done = await showDialog<bool>(
      context: context,
      builder: (_) => AccountDialog(
        title: l10n.verifyEmail,
        content: (submit) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.verifyEmailHelp.replaceFirst(
                '{email}',
                AuthService.currentUser!.email,
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              autofocus: true,
              keyboardType: TextInputType.number,
              autofillHints: const [AutofillHints.oneTimeCode],
              decoration: InputDecoration(labelText: l10n.verificationCode),
              onChanged: (value) => code = value,
              onFieldSubmitted: (_) => submit(),
            ),
          ],
        ),
        confirmLabel: l10n.continueButton,
        onConfirm: () => AuthService.verifyEmail(code),
      ),
    );
    return done == true;
  }

  Future<void> _disconnect(
    SignInProvider provider,
    LinkedAccount account,
  ) async {
    final done = await showDialog<bool>(
      context: context,
      builder: (_) => AccountDialog(
        title: l10n.disconnectQuestion.replaceFirst('{name}', provider.label),
        content: (_) =>
            Text(l10n.disconnectWarning.replaceFirst('{name}', provider.label)),
        confirmLabel: l10n.disconnect,
        destructive: true,
        onConfirm: () => AuthService.unlink(account),
      ),
    );
    if (done == true && mounted) await _run(_load);
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          header: true,
          child: Text(
            l10n.connectedAccounts,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: colorScheme.onSurface,
            ),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          l10n.connectedAccountsHelp,
          style: TextStyle(color: colorScheme.onSurfaceVariant),
        ),
        const SizedBox(height: 8),
        if (_accounts case final accounts?)
          for (final provider in SignInProvider.values)
            _row(
              provider,
              accounts.where((a) => a.provider == provider.name).firstOrNull,
              isOnly: accounts.length == 1,
            )
        else if (_busy)
          const Center(child: CircularProgressIndicator())
        else
          TextButton(onPressed: () => _run(_load), child: Text(l10n.retry)),
        Semantics(
          liveRegion: true,
          child: Text(_error ?? '', style: TextStyle(color: colorScheme.error)),
        ),
      ],
    );
  }

  Widget _row(
    SignInProvider provider,
    LinkedAccount? account, {
    required bool isOnly,
  }) {
    final label = account == null ? l10n.connect : l10n.disconnect;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 12,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(width: 24, child: Center(child: ProviderIcon(provider))),
              const SizedBox(width: 12),
              Text(provider.label, style: const TextStyle(fontSize: 16)),
            ],
          ),
          if (account != null && isOnly)
            Text(
              l10n.onlySignIn,
              style: TextStyle(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            )
          else
            OutlinedButton(
              onPressed: _busy
                  ? null
                  : account == null
                  ? () => _run(() => _connect(provider))
                  : () => _disconnect(provider, account),
              child: Text(label, semanticsLabel: '$label ${provider.label}'),
            ),
        ],
      ),
    );
  }
}
