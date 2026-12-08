import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ticketcher/ticketcher.dart';
import 'package:ticketcher/src/painters/guilloche_painter.dart';

import '../helpers/widget_pump.dart';

const _guilloche = TicketGuilloche(seed: 'TK-1964-14A', microprint: true);

Finder _clipOf<T>() =>
    find.byWidgetPredicate((w) => w is ClipPath && w.clipper is T);

GuillocheGeometry _geometry(WidgetTester tester) {
  final paint = tester.widget<CustomPaint>(
    find.descendant(
      of: find.byType(TicketGuillocheLayer),
      matching: find.byType(CustomPaint),
    ),
  );
  return (paint.painter! as TicketGuillochePainter).geometry;
}

Widget _vertical({TicketGuilloche? guilloche, VoidCallback? onTap}) {
  return VTicketcher(
    width: 300,
    decoration: TicketcherDecoration(guilloche: guilloche),
    sections: [
      Section(
        onTap: onTap,
        child: const SizedBox(height: 120, child: Text('A')),
      ),
      const Section(child: SizedBox(height: 60, child: Text('B'))),
    ],
  );
}

void main() {
  testWidgets('vertical: drawn clipped, non-interactive, behind content', (
    tester,
  ) async {
    await pumpTicket(tester, _vertical(guilloche: _guilloche));
    await tester.pump();

    final layer = find.byType(TicketGuillocheLayer);
    expect(layer, findsOneWidget);
    expect(
      find.ancestor(of: layer, matching: _clipOf<VTicketcherClipper>()),
      findsOneWidget,
    );
    expect(
      find.ancestor(of: layer, matching: find.byType(IgnorePointer)),
      findsAtLeastNWidgets(1),
    );
    // Behind content: the layer is the first child of the background stack.
    final stack = tester.widget<Stack>(
      find.ancestor(of: layer, matching: find.byType(Stack)).first,
    );
    expect(stack.children.first, isA<Positioned>());
    expect(_geometry(tester).paths, isNotEmpty);
    expect(tester.takeException(), isNull);
  });

  testWidgets('horizontal: clipped by the horizontal clipper', (tester) async {
    await pumpTicket(
      tester,
      Ticketcher.horizontal(
        height: 150,
        decoration: const TicketcherDecoration(guilloche: _guilloche),
        sections: const [
          Section(widthFactor: 2, child: Text('A')),
          Section(child: Text('B')),
        ],
      ),
    );
    await tester.pump();
    expect(
      find.ancestor(
        of: find.byType(TicketGuillocheLayer),
        matching: _clipOf<HTicketcherClipper>(),
      ),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('section taps pass through the lines', (tester) async {
    var taps = 0;
    await pumpTicket(
      tester,
      _vertical(guilloche: _guilloche, onTap: () => taps++),
    );
    await tester.tap(find.text('A'));
    expect(taps, 1);
  });

  testWidgets('no guilloche adds no layer', (tester) async {
    await pumpTicket(tester, _vertical());
    expect(find.byType(TicketGuillocheLayer), findsNothing);
  });

  testWidgets('geometry is reused when only the paint changes', (
    tester,
  ) async {
    await pumpTicket(tester, _vertical(guilloche: _guilloche));
    await tester.pump();
    final first = _geometry(tester);

    await pumpTicket(
      tester,
      _vertical(
        guilloche: _guilloche.copyWith(color: Colors.black, opacity: 0.3),
      ),
    );
    await tester.pump();
    expect(identical(_geometry(tester), first), isTrue);

    await pumpTicket(
      tester,
      _vertical(guilloche: _guilloche.copyWith(seed: 'OTHER')),
    );
    await tester.pump();
    expect(identical(_geometry(tester), first), isFalse);
  });

  testWidgets('expired status greys the lines with the ticket', (
    tester,
  ) async {
    await pumpTicket(
      tester,
      VTicketcher(
        width: 300,
        decoration: const TicketcherDecoration(
          guilloche: _guilloche,
          status: TicketStatus.expired,
        ),
        sections: const [
          Section(child: SizedBox(height: 80)),
          Section(child: SizedBox(height: 40)),
        ],
      ),
    );
    expect(
      find.ancestor(
        of: find.byType(TicketGuillocheLayer),
        matching: find.byType(ColorFiltered),
      ),
      findsOneWidget,
    );
  });
}
