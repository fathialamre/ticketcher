import 'package:flutter/widgets.dart';

import '../models/ticket_guilloche.dart';
import '../painters/guilloche_painter.dart';

/// Builds the guilloché background layer for a ticket: [guilloche] lines
/// clipped by [clipper], ignoring pointers, for a [Positioned.fill] slot.
Widget buildGuillocheLayer({
  required TicketGuilloche guilloche,
  required CustomClipper<Path> clipper,
}) {
  return IgnorePointer(
    child: ClipPath(
      clipper: clipper,
      child: RepaintBoundary(child: TicketGuillocheLayer(guilloche: guilloche)),
    ),
  );
}

/// Paints a [TicketGuilloche] filling its box.
///
/// The line geometry is built once per size and pattern settings and reused
/// across rebuilds, so tickets that rebuild often stay cheap.
class TicketGuillocheLayer extends StatefulWidget {
  final TicketGuilloche guilloche;

  const TicketGuillocheLayer({super.key, required this.guilloche});

  @override
  State<TicketGuillocheLayer> createState() => _TicketGuillocheLayerState();
}

class _TicketGuillocheLayerState extends State<TicketGuillocheLayer> {
  GuillocheGeometry? _geometry;
  TicketGuilloche? _builtFor;

  /// Settings that change the geometry; color, width and opacity only
  /// change how it is painted.
  bool _sameShape(TicketGuilloche a, TicketGuilloche b) =>
      a.seed == b.seed &&
      a.patterns.length == b.patterns.length &&
      a.patterns.containsAll(b.patterns) &&
      a.rosetteAlignment == b.rosetteAlignment &&
      a.rosetteScale == b.rosetteScale &&
      a.microprint == b.microprint;

  GuillocheGeometry _geometryFor(Size size) {
    final cached = _geometry;
    final builtFor = _builtFor;
    if (cached != null &&
        builtFor != null &&
        cached.size == size &&
        _sameShape(builtFor, widget.guilloche)) {
      return cached;
    }
    _builtFor = widget.guilloche;
    return _geometry = GuillocheGeometry.build(size, widget.guilloche);
  }

  @override
  Widget build(BuildContext context) {
    final textDirection = Directionality.maybeOf(context) ?? TextDirection.ltr;
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = constraints.biggest;
        if (!size.isFinite) return const SizedBox.shrink();
        return CustomPaint(
          size: size,
          painter: TicketGuillochePainter(
            geometry: _geometryFor(size),
            guilloche: widget.guilloche,
            textDirection: textDirection,
          ),
        );
      },
    );
  }
}
