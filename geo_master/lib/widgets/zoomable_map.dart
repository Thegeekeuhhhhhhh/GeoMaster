import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:geo_master/l10n/app_strings.dart';
import 'package:geo_master/widgets/keep_focus.dart';

/// Where the map is drawn: a map point times [value] is a point of the frame.
class MapTransform extends TransformationController {
  static const maxZoom = 16.0;

  final Size mapSize;
  Size _frame = Size.zero;

  MapTransform(this.mapSize);

  /// The scale at which the whole map just fits in the frame.
  double get fit =>
      min(_frame.width / mapSize.width, _frame.height / mapSize.height);

  double get _scale => value.getMaxScaleOnAxis();

  /// Resizing the frame (rotated phone, keyboard) keeps the zoom and center.
  set frame(Size next) {
    if (next == _frame) return;
    final first = _frame.isEmpty;
    final zoom = first ? 1.0 : _scale / fit;
    final center = first
        ? mapSize.center(Offset.zero)
        : toScene(_frame.center(Offset.zero));
    _frame = next;
    _show(center, zoom);
  }

  void zoomBy(double factor) =>
      _show(toScene(_frame.center(Offset.zero)), _scale / fit * factor);

  void reset() => _show(mapSize.center(Offset.zero), 1);

  /// Shows the whole map if none of the [points] of the map is in the frame.
  void showOneOf(Iterable<Offset> points) {
    if (!points.any(
      (p) => _frame.contains(MatrixUtils.transformPoint(value, p)),
    )) {
      reset();
    }
  }

  void _show(Offset center, double zoom) {
    final scale = fit * zoom.clamp(1, maxZoom);
    final corner = _frame.center(Offset.zero) - center * scale;
    value = Matrix4.diagonal3Values(scale, scale, scale)
      ..setTranslationRaw(corner.dx, corner.dy, 0);
  }

  /// Every move goes through here, so the map always fills the frame, or is
  /// centered in it. The boundaries of InteractiveViewer can't do that when
  /// the map and the frame have different proportions.
  @override
  set value(Matrix4 next) {
    final scale = next.getMaxScaleOnAxis();
    final corner = next.getTranslation();
    double keep(double corner, double frame, double map) => map <= frame
        ? (frame - map) / 2
        : corner.clamp(frame - map, 0).toDouble();
    super.value = next.clone()
      ..setTranslationRaw(
        keep(corner.x, _frame.width, mapSize.width * scale),
        keep(corner.y, _frame.height, mapSize.height * scale),
        0,
      );
  }
}

/// A map to zoom and move with gestures, the mouse wheel or buttons.
class ZoomableMap extends StatefulWidget {
  final String svg;

  /// The size of the drawing in [svg].
  final Size size;
  final String semanticsLabel;
  final AppStrings l10n;

  /// Draws above the map, in pixels of the frame: marks don't grow with it.
  final CustomPainter Function(ValueListenable<Matrix4> transform)? marks;

  /// Called with the point of the map under a click, but not under a drag.
  final ValueChanged<Offset>? onTap;

  /// To move the map from outside. Its owner disposes of it.
  final MapTransform? transform;

  const ZoomableMap({
    super.key,
    required this.svg,
    required this.size,
    required this.semanticsLabel,
    required this.l10n,
    this.marks,
    this.onTap,
    this.transform,
  });

  @override
  State<ZoomableMap> createState() => _ZoomableMapState();
}

class _ZoomableMapState extends State<ZoomableMap> {
  late final _transform = widget.transform ?? MapTransform(widget.size);
  // Using the map must not take the focus away from the answer, neither in
  // the browser nor in Flutter (see TextFieldTapRegion below).
  final _releaseFocus = keepFocusOnPress();

  @override
  void dispose() {
    _releaseFocus();
    if (widget.transform == null) _transform.dispose();
    super.dispose();
  }

  Widget _button(IconData icon, String tooltip, VoidCallback onPressed) =>
      IconButton.filledTonal(
        icon: Icon(icon),
        tooltip: tooltip,
        // Never disabled: that would drop the focus of keyboard players.
        onPressed: onPressed,
        constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
      );

  @override
  Widget build(BuildContext context) {
    final l10n = widget.l10n;

    return LayoutBuilder(
      builder: (context, constraints) {
        final frame = constraints.biggest;
        if (frame.isEmpty) return const SizedBox.shrink();
        _transform.frame = frame;

        return TextFieldTapRegion(
          child: Stack(
            fit: StackFit.expand,
            children: [
              GestureDetector(
                // A screen reader can't choose where to click.
                excludeFromSemantics: true,
                onTapUp: widget.onTap == null
                    ? null
                    : (details) => widget.onTap!(
                        _transform.toScene(details.localPosition),
                      ),
                child: InteractiveViewer(
                  transformationController: _transform,
                  constrained: false,
                  boundaryMargin: const EdgeInsets.all(double.infinity),
                  minScale: _transform.fit,
                  maxScale: _transform.fit * MapTransform.maxZoom,
                  // No glide after a drag: it would undo a press on a button,
                  // and ignore reduced motion.
                  interactionEndFrictionCoefficient: 1e-300,
                  child: RepaintBoundary(
                    child: SvgPicture.string(
                      widget.svg,
                      width: widget.size.width,
                      height: widget.size.height,
                      semanticsLabel: widget.semanticsLabel,
                    ),
                  ),
                ),
              ),
              if (widget.marks != null)
                IgnorePointer(
                  child: RepaintBoundary(
                    child: CustomPaint(painter: widget.marks!(_transform)),
                  ),
                ),
              Align(
                alignment: Alignment.bottomRight,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _button(
                      Icons.zoom_in,
                      l10n.zoomIn,
                      () => _transform.zoomBy(2),
                    ),
                    _button(
                      Icons.zoom_out,
                      l10n.zoomOut,
                      () => _transform.zoomBy(1 / 2),
                    ),
                    _button(Icons.fit_screen, l10n.resetMap, _transform.reset),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
