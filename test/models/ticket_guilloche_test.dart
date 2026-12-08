import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ticketcher/src/models/ticket_guilloche.dart';

void main() {
  group('TicketGuilloche', () {
    test('equality ignores pattern order', () {
      const a = TicketGuilloche(
        seed: 'A',
        patterns: {GuillochePattern.rosette, GuillochePattern.border},
      );
      const b = TicketGuilloche(
        seed: 'A',
        patterns: {GuillochePattern.border, GuillochePattern.rosette},
      );
      expect(a, b);
      expect(a.hashCode, b.hashCode);
      expect(a, isNot(a.copyWith(seed: 'B')));
      expect(a, isNot(a.copyWith(patterns: {GuillochePattern.mesh})));
    });

    test('copyWith keeps unspecified fields', () {
      const g = TicketGuilloche(seed: 'A', microprint: true, lineWidth: 0.8);
      final c = g.copyWith(color: Colors.black);
      expect(c.seed, 'A');
      expect(c.microprint, isTrue);
      expect(c.lineWidth, 0.8);
      expect(c.color, Colors.black);
    });

    test('microprint text defaults to the seed', () {
      expect(
        const TicketGuilloche(seed: 'TK-1').effectiveMicroprintText,
        contains('TK-1'),
      );
      expect(
        const TicketGuilloche(seed: 'TK-1', microprintText: 'VALID ')
            .effectiveMicroprintText,
        'VALID ',
      );
    });

    test('asserts on invalid values', () {
      expect(
        () => TicketGuilloche(seed: 'A', lineWidth: 0),
        throwsAssertionError,
      );
      expect(
        () => TicketGuilloche(seed: 'A', opacity: 1.5),
        throwsAssertionError,
      );
      expect(
        () => TicketGuilloche(seed: 'A', rosetteScale: 0),
        throwsAssertionError,
      );
    });
  });

  group('GuillocheRandom', () {
    test('is pinned: same values on every platform and release', () {
      // Changing these changes every published ticket's pattern.
      final r = GuillocheRandom('TK-1964-14A');
      expect(
        [r.nextUint32(), r.nextUint32(), r.nextUint32()],
        [560418581, 1416387826, 402981864],
      );
    });

    test('seeds one character apart diverge', () {
      final a = GuillocheRandom('TK-1964-14A');
      final b = GuillocheRandom('TK-1964-14B');
      expect(a.nextUint32(), isNot(b.nextUint32()));
    });

    test('doubles stay in [0, 1) and picks stay in range', () {
      final r = GuillocheRandom('range');
      for (var i = 0; i < 2000; i++) {
        final d = r.nextDouble();
        expect(d, inInclusiveRange(0, 1));
        expect(d, lessThan(1));
        expect(const [1, 2, 3].contains(r.pick(const [1, 2, 3])), isTrue);
        final v = r.range(5, 7);
        expect(v >= 5 && v < 7, isTrue);
      }
    });
  });
}
