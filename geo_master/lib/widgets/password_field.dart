import 'package:flutter/material.dart';
import '../l10n/app_strings.dart';

/// A password input with a button to show what is typed.
class PasswordField extends StatefulWidget {
  final TextEditingController controller;
  final String label;

  /// Lets password managers offer to save it instead of filling it in.
  final bool isNew;
  final VoidCallback onSubmitted;

  const PasswordField({
    super.key,
    required this.controller,
    required this.label,
    required this.isNew,
    required this.onSubmitted,
  });

  @override
  State<PasswordField> createState() => _PasswordFieldState();
}

class _PasswordFieldState extends State<PasswordField> {
  bool _visible = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppStrings.current;
    return TextField(
      controller: widget.controller,
      obscureText: !_visible,
      // Once visible, the password must not reach the keyboard's dictionary.
      autocorrect: false,
      enableSuggestions: false,
      autofillHints: [
        widget.isNew ? AutofillHints.newPassword : AutofillHints.password,
      ],
      decoration: InputDecoration(
        labelText: widget.label,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        prefixIcon: const Icon(Icons.lock_outline),
        suffixIcon: IconButton(
          onPressed: () => setState(() => _visible = !_visible),
          tooltip: _visible ? l10n.hidePassword : l10n.showPassword,
          icon: Icon(_visible ? Icons.visibility_off : Icons.visibility),
        ),
      ),
      onSubmitted: (_) => widget.onSubmitted(),
    );
  }
}
