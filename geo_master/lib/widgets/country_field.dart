import 'package:flutter/material.dart';
import 'package:geo_master/enums/app_language.dart';
import 'package:geo_master/l10n/app_strings.dart';
import 'package:geo_master/models/country.dart';
import 'package:geo_master/services/country_names.dart';

/// A text field to name one of the [countries], with suggestions.
class CountryField extends StatefulWidget {
  final List<Country> countries;
  final AppLanguage language;
  final ValueChanged<Country> onSubmitted;

  /// Why the last country was refused, if it was.
  final String? error;

  const CountryField({
    super.key,
    required this.countries,
    required this.language,
    required this.onSubmitted,
    this.error,
  });

  @override
  State<CountryField> createState() => _CountryFieldState();
}

class _CountryFieldState extends State<CountryField> {
  static const _maxSuggestions = 6;

  late final l10n = AppStrings.of(widget.language);
  late final _names = CountryNames(widget.countries, widget.language);
  final _controller = TextEditingController();
  final _focusNode = FocusNode();
  bool _unknown = false;

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  /// The country with this exact name, then those that start with it, then
  /// those that contain it.
  Iterable<Country> _suggestions(String text) {
    final name = Country.normalize(text);
    if (name.isEmpty) return const [];
    String nameOf(Country c) => Country.normalize(c.nameIn(widget.language));
    return {
      ?_names.find(text),
      for (final c in widget.countries)
        if (nameOf(c).startsWith(name)) c,
      for (final c in widget.countries)
        if (nameOf(c).contains(name)) c,
    }.take(_maxSuggestions);
  }

  void _submit(Country country) {
    _controller.clear();
    setState(() => _unknown = false);
    widget.onSubmitted(country);
    _focusNode.requestFocus();
  }

  @override
  Widget build(BuildContext context) => Autocomplete<Country>(
    textEditingController: _controller,
    focusNode: _focusNode,
    displayStringForOption: (c) => c.nameIn(widget.language),
    optionsBuilder: (value) => _suggestions(value.text),
    onSelected: _submit,
    fieldViewBuilder: (context, controller, focusNode, selectSuggestion) {
      void submit({required bool withKeyboard}) {
        final suggestions = _suggestions(controller.text);
        if (suggestions.isEmpty) {
          setState(() => _unknown = controller.text.trim().isNotEmpty);
        } else if (withKeyboard) {
          selectSuggestion();
        } else {
          // Clicking the button has closed the suggestions.
          _submit(suggestions.first);
        }
      }

      return TextField(
        controller: controller,
        focusNode: focusNode,
        autocorrect: false,
        textCapitalization: TextCapitalization.words,
        decoration: InputDecoration(
          labelText: l10n.countryName,
          hintText: l10n.countryExample,
          errorText: _unknown ? l10n.unknownCountry : widget.error,
          errorMaxLines: 4,
          filled: true,
          fillColor: Theme.of(context).colorScheme.surfaceContainerLow,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          suffixIcon: IconButton(
            tooltip: l10n.submitAnswer,
            icon: const Icon(Icons.check),
            onPressed: () => submit(withKeyboard: false),
          ),
        ),
        onChanged: (_) {
          if (_unknown) setState(() => _unknown = false);
        },
        // With the default action the browser takes the focus away on Enter, and
        // the next letters are lost.
        textInputAction: TextInputAction.unspecified,
        onSubmitted: (_) => submit(withKeyboard: true),
      );
    },
  );
}
