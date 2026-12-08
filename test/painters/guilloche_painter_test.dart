import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ticketcher/ticketcher.dart';
import 'package:ticketcher/src/painters/guilloche_painter.dart';

const _size = Size(320, 480);

List<Rect> _bounds(GuillocheGeometry g) =>
    g.paths.map((p) => p.getBounds()).toList();

void main() {
  test('same seed builds the same geometry', () {
    const g = TicketGuilloche(seed: 'TK-1964-14A');
    final a = GuillocheGeometry.build(_size, g);
    final b = GuillocheGeometry.build(_size, g);
    expect(a.paths.length, b.paths.length);
    expect(_bounds(a), _bounds(b));
  });

  test('a different seed builds a different geometry', () {
    final a = GuillocheGeometry.build(
      _size,
      const TicketGuilloche(seed: 'TK-1964-14A'),
    );
    final b = GuillocheGeometry.build(
      _size,
      const TicketGuilloche(seed: 'TK-1964-14B'),
    );
    expect(_bounds(a), isNot(_bounds(b)));
  });

  test('each pattern adds paths; none and empty size add nothing', () {
    for (final p in GuillochePattern.values) {
      final g = GuillocheGeometry.build(
        _size,
        TicketGuilloche(seed: 'S', patterns: {p}),
      );
      expect(g.paths, isNotEmpty, reason: '$p');
    }
    expect(
      GuillocheGeometry.build(
        _size,
        const TicketGuilloche(seed: 'S', patterns: {}),
      ).paths,
      isEmpty,
    );
    expect(
      GuillocheGeometry.build(
        Size.zero,
        const TicketGuilloche(seed: 'S'),
      ).paths,
      isEmpty,
    );
  });

  test('adding a pattern does not reshuffle the others', () {
    final rosetteOnly = GuillocheGeometry.build(
      _size,
      const TicketGuilloche(seed: 'S', patterns: {GuillochePattern.rosette}),
    );
    final withMesh = GuillocheGeometry.build(
      _size,
      const TicketGuilloche(
        seed: 'S',
        patterns: {GuillochePattern.rosette, GuillochePattern.mesh},
      ),
    );
    final rosetteBounds = _bounds(rosetteOnly).toSet();
    expect(_bounds(withMesh).toSet().containsAll(rosetteBounds), isTrue);
  });

  test('rosette stays centered on its alignment', () {
    const g = TicketGuilloche(
      seed: 'S',
      patterns: {GuillochePattern.rosette},
      rosetteAlignment: Alignment.center,
    );
    final geometry = GuillocheGeometry.build(_size, g);
    final union = _bounds(geometry).reduce((a, b) => a.expandToInclude(b));
    expect(union.center.dx, closeTo(_size.width / 2, 2));
    expect(union.center.dy, closeTo(_size.height / 2, 2));
  });

  test('paints every pattern with microprint, in both directions', () {
    for (final dir in TextDirection.values) {
      final g = TicketGuilloche(
        seed: 'TK',
        patterns: GuillochePattern.values.toSet(),
        microprint: true,
      );
      final painter = TicketGuillochePainter(
        geometry: GuillocheGeometry.build(_size, g),
        guilloche: g,
        textDirection: dir,
      );
      final recorder = ui.PictureRecorder();
      painter.paint(Canvas(recorder), _size);
      recorder.endRecording().dispose();
    }
  });

  test('shouldRepaint compares geometry identity and settings', () {
    const g = TicketGuilloche(seed: 'S');
    final geometry = GuillocheGeometry.build(_size, g);
    TicketGuillochePainter p(GuillocheGeometry geo, TicketGuilloche t) =>
        TicketGuillochePainter(
          geometry: geo,
          guilloche: t,
          textDirection: TextDirection.ltr,
        );
    expect(p(geometry, g).shouldRepaint(p(geometry, g)), isFalse);
    expect(
      p(geometry, g).shouldRepaint(p(geometry, g.copyWith(opacity: 0.2))),
      isTrue,
    );
    expect(
      p(geometry, g).shouldRepaint(p(GuillocheGeometry.build(_size, g), g)),
      isTrue,
    );
  });
}
