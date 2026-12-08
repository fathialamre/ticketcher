import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';

import '../models/ticket_guilloche.dart';

/// The paths of one [TicketGuilloche] laid out for one size.
///
/// Building the paths is the expensive part (thousands of points), so a
/// geometry is built once per size and seed and reused across repaints.
@immutable
class GuillocheGeometry {
  final Size size;
  final List<Path> paths;

  /// Baseline of the microprint line, or null when it is not drawn.
  final double? microprintY;

  const GuillocheGeometry._(this.size, this.paths, this.microprintY);

  /// Lays out [guilloche] inside [size]. Same inputs, same paths.
  factory GuillocheGeometry.build(Size size, TicketGuilloche guilloche) {
    final paths = <Path>[];
    final patterns = guilloche.patterns;
    double? microprintY;
    if (size.isEmpty) return GuillocheGeometry._(size, paths, null);

    // One generator per pattern, each seeded from the same seed plus its
    // name, so adding a pattern never reshuffles the others.
    GuillocheRandom rng(String name) =>
        GuillocheRandom('${guilloche.seed}#$name');

    if (patterns.contains(GuillochePattern.mesh)) {
      paths.addAll(_mesh(size, rng('mesh')));
    }
    if (patterns.contains(GuillochePattern.waves)) {
      final bandHeight = math.min(92.0, size.height * 0.2);
      paths.addAll(_waves(size, bandHeight, rng('waves')));
      microprintY = bandHeight + 10;
    }
    if (patterns.contains(GuillochePattern.rosette)) {
      final diameter = size.shortestSide * guilloche.rosetteScale;
      final center = guilloche.rosetteAlignment.withinRect(Offset.zero & size);
      paths.addAll(_rosette(center, diameter / 2, rng('rosette')));
    }
    if (patterns.contains(GuillochePattern.border)) {
      paths.addAll(_border(size, rng('border')));
    }
    if (guilloche.microprint) {
      microprintY ??= 18;
    }
    return GuillocheGeometry._(size, paths, microprintY);
  }

  /// Spirograph layers plus an interlaced ring.
  ///
  /// Lobes L and turns T are coprime, with R = L·k and r = T·k, so each layer
  /// shows L petals and closes after T turns: a few distinct lines instead of
  /// a solid band.
  static List<Path> _rosette(Offset c, double radius, GuillocheRandom r) {
    final lobes = r.pick(const [7, 9, 11, 13, 15, 17, 19, 23]);
    var turns = r.pick(const [2, 3, 4, 5]);
    while (_gcd(lobes, turns) != 1) {
      turns++;
    }
    final layers = r.pick(const [3, 4]);
    final dr = r.range(0.9, 1.9);
    final petals = r.pick(const [18, 24, 30, 36, 42]);
    final ringCount = r.pick(const [5, 6, 7]);
    final ringAmp = r.range(0.05, 0.1);

    const k = 10.0;
    final bigR = lobes * k;
    final smallR = turns * k;
    final reach = (bigR - smallR) + smallR * dr;
    final scale = radius * 0.66 / reach;
    final paths = <Path>[];

    final steps = 96 * lobes;
    for (var j = 0; j < layers; j++) {
      final d = smallR * dr * (1 - 0.13 * j);
      final rot = j * math.pi / lobes / layers;
      final cosR = math.cos(rot), sinR = math.sin(rot);
      final path = Path();
      for (var i = 0; i <= steps; i++) {
        final t = 2 * math.pi * turns * i / steps;
        final x =
            (bigR - smallR) * math.cos(t) +
            d * math.cos((bigR - smallR) / smallR * t);
        final y =
            (bigR - smallR) * math.sin(t) -
            d * math.sin((bigR - smallR) / smallR * t);
        final px = c.dx + (x * cosR - y * sinR) * scale;
        final py = c.dy + (x * sinR + y * cosR) * scale;
        i == 0 ? path.moveTo(px, py) : path.lineTo(px, py);
      }
      paths.add(path..close());
    }

    final base = radius * 0.84;
    final amp = radius * ringAmp;
    final ringSteps = petals * 24;
    for (var j = 0; j < ringCount; j++) {
      final phase = 2 * math.pi * j / ringCount;
      final path = Path();
      for (var i = 0; i <= ringSteps; i++) {
        final th = 2 * math.pi * i / ringSteps;
        final rr = base + amp * math.sin(petals * th + phase);
        final px = c.dx + rr * math.cos(th);
        final py = c.dy + rr * math.sin(th);
        i == 0 ? path.moveTo(px, py) : path.lineTo(px, py);
      }
      paths.add(path..close());
    }
    return paths;
  }

  /// A band of phase-shifted sine waves across the top.
  static List<Path> _waves(Size size, double h, GuillocheRandom r) {
    final lines = r.pick(const [14, 16, 18, 20]);
    final lam = r.range(52, 80);
    final lam2 = r.range(140, 220);
    final a = h * 0.22, b = h * 0.12;
    final paths = <Path>[];
    for (var i = 0; i < lines; i++) {
      final ph = i * 2 * math.pi / lines;
      final path = Path();
      for (var x = 0.0; x <= size.width; x += 1.5) {
        final y =
            h * 0.5 +
            a * math.sin(2 * math.pi * x / lam + ph) +
            b * math.sin(2 * math.pi * x / lam2 - ph * 0.5);
        x == 0 ? path.moveTo(x, y) : path.lineTo(x, y);
      }
      paths.add(path);
    }
    return paths;
  }

  /// Two crossing families of gentle waves; their overlap makes the moiré.
  static List<Path> _mesh(Size size, GuillocheRandom r) {
    final spacing = r.range(9, 13);
    final slope = math.tan(r.range(0.25, 0.45));
    final lam = r.range(38, 56);
    final paths = <Path>[];
    final rise = size.width * slope;
    for (var family = 0; family < 2; family++) {
      final tilt = family == 0 ? 0.0 : slope;
      final start = family == 0 ? -spacing : -rise - spacing;
      for (var base = start; base <= size.height + spacing; base += spacing) {
        final path = Path();
        for (var x = 0.0; x <= size.width; x += 3) {
          final y =
              base +
              x * tilt +
              4 * math.sin(2 * math.pi * x / lam + base * 0.05 + family);
          x == 0 ? path.moveTo(x, y) : path.lineTo(x, y);
        }
        paths.add(path);
      }
    }
    return paths;
  }

  /// Wavy lines following a rounded rectangle just inside the edge.
  static List<Path> _border(Size size, GuillocheRandom r) {
    const inset = 8.0;
    final period = r.range(9, 13);
    final rect = (Offset.zero & size).deflate(inset);
    if (rect.width <= 0 || rect.height <= 0) return const [];
    final radius = math.min(16.0, rect.shortestSide / 2);
    final outline =
        Path()
          ..addRRect(RRect.fromRectAndRadius(rect, Radius.circular(radius)));
    final metric = outline.computeMetrics().first;
    final length = metric.length;
    final waves = (length / period).round();
    final paths = <Path>[];
    for (var k = 0; k < 3; k++) {
      final phase = k * 2 * math.pi / 3;
      final path = Path();
      final steps = (length / 1.5).ceil();
      for (var i = 0; i <= steps; i++) {
        final dist = length * i / steps;
        final tangent = metric.getTangentForOffset(dist)!;
        // Inward normal for a clockwise outline.
        final normal = Offset(-tangent.vector.dy, tangent.vector.dx);
        final off = 5 + 2.6 * math.sin(2 * math.pi * waves * i / steps + phase);
        final p = tangent.position + normal * off;
        i == 0 ? path.moveTo(p.dx, p.dy) : path.lineTo(p.dx, p.dy);
      }
      paths.add(path..close());
    }
    return paths;
  }

  static int _gcd(int a, int b) => b == 0 ? a : _gcd(b, a % b);
}

/// Paints a prebuilt [GuillocheGeometry] and the optional microprint line.
class TicketGuillochePainter extends CustomPainter {
  final GuillocheGeometry geometry;
  final TicketGuilloche guilloche;
  final TextDirection textDirection;

  TicketGuillochePainter({
    required this.geometry,
    required this.guilloche,
    required this.textDirection,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (guilloche.opacity == 0) return;
    final color = guilloche.color.withValues(
      alpha: guilloche.color.a * guilloche.opacity,
    );
    final paint =
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = guilloche.lineWidth
          ..color = color
          ..isAntiAlias = true;
    for (final path in geometry.paths) {
      canvas.drawPath(path, paint);
    }

    final y = geometry.microprintY;
    if (guilloche.microprint && y != null) {
      _paintMicroprint(canvas, size, y, color);
    }
  }

  void _paintMicroprint(Canvas canvas, Size size, double y, Color color) {
    final unit = guilloche.effectiveMicroprintText;
    if (unit.isEmpty) return;
    const inset = 18.0;
    final width = size.width - inset * 2;
    if (width <= 0) return;
    final style = TextStyle(
      fontSize: 4.6,
      letterSpacing: 0.4,
      color: color,
      height: 1,
    );
    final probe = TextPainter(
      text: TextSpan(text: unit, style: style),
      textDirection: textDirection,
      maxLines: 1,
    )..layout();
    final repeats = (width / math.max(probe.width, 1)).ceil() + 1;
    probe.dispose();

    final line = TextPainter(
      text: TextSpan(text: unit * repeats, style: style),
      textDirection: textDirection,
      maxLines: 1,
      ellipsis: null,
    )..layout();
    canvas.save();
    canvas.clipRect(Rect.fromLTWH(inset, y - 2, width, line.height + 4));
    line.paint(canvas, Offset(inset, y));
    canvas.restore();
    line.dispose();
  }

  @override
  bool shouldRepaint(TicketGuillochePainter oldDelegate) =>
      !identical(oldDelegate.geometry, geometry) ||
      oldDelegate.guilloche != guilloche ||
      oldDelegate.textDirection != textDirection;
}
