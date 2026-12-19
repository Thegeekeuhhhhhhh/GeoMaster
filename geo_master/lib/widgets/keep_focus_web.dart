import 'dart:js_interop';

@JS('addEventListener')
external void _listen(String type, JSFunction listener, bool capture);

@JS('removeEventListener')
external void _unlisten(String type, JSFunction listener, bool capture);

@JS('document.activeElement')
external _Element? get _focused;

@JS('Object.defineProperty')
external void _define(JSObject object, String name, JSObject property);

extension type _Property._(JSObject _) implements JSObject {
  external factory _Property({JSAny value});
}

extension type _MouseEvent(JSObject _) implements JSObject {
  external String get type;
  external _Element get target;
  external double get clientX;
  external void preventDefault();
}

extension type _Element(JSObject _) implements JSObject {
  external String? get tagName;
}

bool _isTextField(_Element? element) =>
    const ['INPUT', 'TEXTAREA'].contains(element?.tagName);

/// Until the returned function is called, pressing something else with the
/// mouse or a finger doesn't take the focus away from a text field. Flutter
/// can't do it: the focus has moved before it hears about the press.
void Function() keepFocusOnPress() {
  final listener = (_MouseEvent event) {
    if (!_isTextField(_focused) || _isTextField(event.target)) return;
    if (event.type == 'mousedown') {
      event.preventDefault();
    } else {
      // Flutter takes a click on whole pixels for a screen reader's, and then
      // focuses the button, but Chrome only has such clicks.
      _define(
        event,
        'clientX',
        _Property(value: (event.clientX.floor() + 0.5).toJS),
      );
    }
  }.toJS;
  const types = ['mousedown', 'click'];
  for (final type in types) {
    _listen(type, listener, true);
  }
  return () {
    for (final type in types) {
      _unlisten(type, listener, true);
    }
  };
}
