import 'package:flutter/material.dart';
import '../l10n/app_strings.dart';
import '../services/auth_service.dart';

/// Confirms a change to the account. Returns true once it is done; if it
/// fails, stays open and shows why.
class AccountDialog extends StatefulWidget {
  final String title;
  final Widget Function(VoidCallback submit) content;
  final String confirmLabel;
  final bool destructive;
  final Future<void> Function() onConfirm;

  const AccountDialog({
    super.key,
    required this.title,
    required this.content,
    required this.confirmLabel,
    this.destructive = false,
    required this.onConfirm,
  });

  @override
  State<AccountDialog> createState() => _AccountDialogState();
}

class _AccountDialogState extends State<AccountDialog> {
  final l10n = AppStrings.current;

  bool _loading = false;
  String? _error;

  Future<void> _submit() async {
    if (_loading) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      await widget.onConfirm();
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      debugPrint('Account change failed: $e');
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = e is AuthException ? e.message : l10n.genericError;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return PopScope(
      canPop: !_loading,
      child: AlertDialog(
        scrollable: true,
        title: Text(widget.title),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            widget.content(_submit),
            if (_error != null)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Semantics(
                  liveRegion: true,
                  child: Text(
                    _error!,
                    style: TextStyle(color: colorScheme.error),
                  ),
                ),
              ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: _loading ? null : () => Navigator.pop(context),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: _loading ? null : _submit,
            style: widget.destructive
                ? FilledButton.styleFrom(
                    backgroundColor: colorScheme.error,
                    foregroundColor: colorScheme.onError,
                  )
                : null,
            child: Text(widget.confirmLabel),
          ),
        ],
      ),
    );
  }
}
