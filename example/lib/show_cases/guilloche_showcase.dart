import 'package:flutter/material.dart';
import 'package:ticketcher/ticketcher.dart';

import '../theme/gallery_mono.dart';

class GuillocheShowcase extends StatefulWidget {
  const GuillocheShowcase({super.key});

  @override
  State<GuillocheShowcase> createState() => _GuillocheShowcaseState();
}

class _GuillocheShowcaseState extends State<GuillocheShowcase> {
  final _seed = TextEditingController(text: 'TK-1964-14A');

  @override
  void dispose() {
    _seed.dispose();
    super.dispose();
  }

  String get _seedText => _seed.text.isEmpty ? ' ' : _seed.text;

  Widget _match() => VTicketcher(
    width: 320,
    decoration: TicketcherDecoration(
      backgroundColor: Mono.white,
      borderRadius: const TicketRadius(radius: 18),
      divider: TicketDivider.dashed(color: Mono.line),
      guilloche: TicketGuilloche(seed: _seedText, microprint: true),
    ),
    sections: [
      Section(
        padding: const EdgeInsets.fromLTRB(24, 104, 24, 24),
        child: SizedBox(
          width: double.infinity,
          height: 190,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'CUP FINAL · NATIONAL STADIUM',
                style: Mono.eyebrow.copyWith(color: Mono.blue),
              ),
              const SizedBox(height: 8),
              const Text(
                'CITY FC\nvs ROVERS',
                style: TextStyle(
                  fontSize: 40,
                  height: 0.98,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.8,
                  color: Mono.ink,
                ),
              ),
              const SizedBox(height: 8),
              const Text('SAT 19 DEC · KICK-OFF 18:00', style: Mono.caption),
              const Spacer(),
              Text('seed: $_seedText', style: Mono.caption),
            ],
          ),
        ),
      ),
      const Section(
        color: Mono.blueTint,
        padding: EdgeInsets.all(24),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('EAST STAND', style: Mono.eyebrow),
                Text(
                  'BLOCK B · 14',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: Mono.ink,
                  ),
                ),
              ],
            ),
            Icon(Icons.qr_code_2, size: 64, color: Mono.ink),
          ],
        ),
      ),
    ],
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Guilloché')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          TextField(
            controller: _seed,
            onChanged: (_) => setState(() {}),
            decoration: const InputDecoration(
              labelText: 'Booking reference (seed)',
              helperText:
                  'Same reference, same pattern. Try changing one letter.',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 24),
          Center(child: _match()),
          const SizedBox(height: 32),
          const Text('Every booking gets its own seal', style: Mono.body),
          const SizedBox(height: 12),
          Row(
            children: [
              for (final seed in ['TK-1964-14A', 'TK-1964-14B', 'BK-0042'])
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Column(
                      children: [
                        AspectRatio(
                          aspectRatio: 1,
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              color: Mono.white,
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: TicketGuillocheLayer(
                              guilloche: TicketGuilloche(
                                seed: seed,
                                patterns: const {GuillochePattern.rosette},
                                rosetteAlignment: Alignment.center,
                                rosetteScale: 0.95,
                                opacity: 0.9,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(seed, style: Mono.caption),
                      ],
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 32),
          const Text('Mesh and border on a dark pass', style: Mono.body),
          const SizedBox(height: 12),
          Center(
            child: VTicketcher(
              width: 320,
              decoration: TicketcherDecoration(
                backgroundColor: Mono.black,
                borderRadius: const TicketRadius(radius: 18),
                divider: TicketDivider.dashed(color: Mono.graphite),
                guilloche: const TicketGuilloche(
                  seed: 'MEMBER-0007',
                  patterns: {GuillochePattern.mesh, GuillochePattern.border},
                  color: Mono.blueLight,
                  opacity: 0.35,
                ),
              ),
              sections: const [
                Section(
                  padding: EdgeInsets.all(24),
                  child: SizedBox(
                    width: double.infinity,
                    height: 150,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'MEMBERSHIP',
                          style: TextStyle(
                            fontSize: 11,
                            letterSpacing: 1.8,
                            fontWeight: FontWeight.w600,
                            color: Mono.blueLight,
                          ),
                        ),
                        SizedBox(height: 8),
                        Text(
                          'BLACK\nCARD',
                          style: TextStyle(
                            fontSize: 36,
                            height: 0.98,
                            fontWeight: FontWeight.w800,
                            color: Mono.onDark,
                          ),
                        ),
                        Spacer(),
                        Text(
                          'No. 0007',
                          style: TextStyle(color: Mono.onDarkMuted),
                        ),
                      ],
                    ),
                  ),
                ),
                Section(
                  padding: EdgeInsets.all(24),
                  child: SizedBox(
                    height: 40,
                    child: Center(
                      child: Text(
                        'Valid through 2027',
                        style: TextStyle(color: Mono.onDarkMuted),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 32),
          const Text('Waves on a boarding pass', style: Mono.body),
          const SizedBox(height: 12),
          Ticketcher.horizontal(
            height: 150,
            decoration: TicketcherDecoration(
              backgroundColor: Mono.white,
              borderRadius: const TicketRadius(radius: 16),
              divider: TicketDivider.dashed(color: Mono.line),
              guilloche: const TicketGuilloche(
                seed: 'TK1964',
                patterns: {GuillochePattern.waves, GuillochePattern.border},
                opacity: 0.45,
              ),
            ),
            sections: const [
              Section(
                widthFactor: 2.4,
                padding: EdgeInsets.fromLTRB(20, 60, 20, 16),
                child: Align(
                  alignment: Alignment.bottomLeft,
                  child: Text(
                    'IST → TIP',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w800,
                      color: Mono.ink,
                    ),
                  ),
                ),
              ),
              Section(
                padding: EdgeInsets.all(12),
                child: Center(
                  child: Text(
                    'B4',
                    style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.w800,
                      color: Mono.blue,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
