import 'package:flutter/material.dart';
import 'package:geo_master/l10n/app_strings.dart';
import 'package:geo_master/models/country.dart';

/// The text field of a quiz where the player types the answer.
class TypedAnswer extends StatefulWidget {
  final String label;

  /// Every name that exists, as written by [Country.normalize]. Another one is
  /// a typing mistake, not an answer.
  final Set<String> known;
  final String unknownMessage;
  final ValueChanged<String> onSubmitted;
  final VoidCallback onSkipped;
  final AppStrings l10n;

  const TypedAnswer({
    super.key,
    required this.label,
    required this.known,
    required this.unknownMessage,
    required this.onSubmitted,
    required this.onSkipped,
    required this.l10n,
  });

  @override
  State<TypedAnswer> createState() => _TypedAnswerState();
}

class _TypedAnswerState extends State<TypedAnswer> {
  final _controller = TextEditingController();
  final _focusNode = FocusNode();
  bool _unknown = false;

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _submit() {
    final name = Country.normalize(_controller.text);
    if (widget.known.contains(name)) {
      widget.onSubmitted(_controller.text.trim());
      return;
    }
    setState(() => _unknown = name.isNotEmpty);
    _focusNode.requestFocus();
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      TextField(
        controller: _controller,
        focusNode: _focusNode,
        autofocus: true,
        autocorrect: false,
        textCapitalization: TextCapitalization.words,
        decoration: InputDecoration(
          labelText: widget.label,
          errorText: _unknown ? widget.unknownMessage : null,
          errorMaxLines: 3,
          filled: true,
          fillColor: Theme.of(context).colorScheme.surfaceContainerLow,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          suffixIcon: IconButton(
            tooltip: widget.l10n.submitAnswer,
            icon: const Icon(Icons.check),
            onPressed: _submit,
          ),
        ),
        // The default action makes the browser lose the next letters.
        textInputAction: TextInputAction.unspecified,
        onSubmitted: (_) => _submit(),
      ),
      const SizedBox(height: 8),
      TextButton(
        onPressed: widget.onSkipped,
        child: Text(widget.l10n.dontKnow),
      ),
    ],
  );
}
