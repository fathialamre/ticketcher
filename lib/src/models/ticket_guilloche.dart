import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';

/// The line patterns a [TicketGuilloche] can combine.
enum GuillochePattern {
  /// A spirograph rosette inside an interlaced ring, like a banknote seal.
  rosette,

  /// A band of interfering sine waves across the top of the ticket.
  waves,

  /// A moiré mesh of two crossing wave families over the whole ticket.
  mesh,

  /// Wavy lines running just inside the ticket's outline.
  border,
}

/// Banknote-style guilloché line art generated from a [seed].
///
/// Set on `TicketcherDecoration.guilloche`. The pattern is computed
/// deterministically from [seed] (typically a booking reference): the same
/// seed always draws the same pattern on every platform, and a different
/// seed draws a visibly different one. That makes each ticket unique and
/// hard to fake convincingly.
///
/// The lines are painted above the ticket's background and section fills,
/// below the section content, and clipped to the ticket outline. They never
/// receive pointer events.
///
/// ```dart
/// TicketcherDecoration(
///   guilloche: TicketGuilloche(
///     seed: booking.reference,
///     patterns: {GuillochePattern.rosette, GuillochePattern.border},
///     microprint: true,
///   ),
/// )
/// ```
@immutable
class TicketGuilloche {
  /// Drives every random choice in the pattern. Same seed, same pattern.
  final String seed;

  /// Which patterns to draw. An empty set draws nothing.
  final Set<GuillochePattern> patterns;

  /// Line color.
  final Color color;

  /// Stroke width of every line, in logical pixels. Must be > 0.
  final double lineWidth;

  /// Opacity applied to all lines, 0.0–1.0.
  final double opacity;

  /// Where the rosette's center sits inside the ticket.
  final Alignment rosetteAlignment;

  /// Rosette diameter as a fraction of the ticket's shorter side. Must be > 0.
  final double rosetteScale;

  /// Draws a line of tiny repeated text, like the microprint on banknotes.
  final bool microprint;

  /// Text repeated in the microprint line. Defaults to `TICKETCHER · <seed>`.
  final String? microprintText;

  const TicketGuilloche({
    required this.seed,
    this.patterns = const {
      GuillochePattern.rosette,
      GuillochePattern.waves,
      GuillochePattern.border,
    },
    this.color = const Color(0xFF2F5BFF),
    this.lineWidth = 0.5,
    this.opacity = 0.6,
    this.rosetteAlignment = const Alignment(0.5, -0.2),
    this.rosetteScale = 0.8,
    this.microprint = false,
    this.microprintText,
  }) : assert(lineWidth > 0, 'lineWidth must be greater than 0'),
       assert(
         opacity >= 0.0 && opacity <= 1.0,
         'opacity must be between 0.0 and 1.0',
       ),
       assert(rosetteScale > 0, 'rosetteScale must be greater than 0');

  /// The text the microprint line repeats.
  String get effectiveMicroprintText =>
      microprintText ?? 'TICKETCHER · $seed · ';

  TicketGuilloche copyWith({
    String? seed,
    Set<GuillochePattern>? patterns,
    Color? color,
    double? lineWidth,
    double? opacity,
    Alignment? rosetteAlignment,
    double? rosetteScale,
    bool? microprint,
    String? microprintText,
  }) {
    return TicketGuilloche(
      seed: seed ?? this.seed,
      patterns: patterns ?? this.patterns,
      color: color ?? this.color,
      lineWidth: lineWidth ?? this.lineWidth,
      opacity: opacity ?? this.opacity,
      rosetteAlignment: rosetteAlignment ?? this.rosetteAlignment,
      rosetteScale: rosetteScale ?? this.rosetteScale,
      microprint: microprint ?? this.microprint,
      microprintText: microprintText ?? this.microprintText,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is TicketGuilloche &&
        other.seed == seed &&
        setEquals(other.patterns, patterns) &&
        other.color == color &&
        other.lineWidth == lineWidth &&
        other.opacity == opacity &&
        other.rosetteAlignment == rosetteAlignment &&
        other.rosetteScale == rosetteScale &&
        other.microprint == microprint &&
        other.microprintText == microprintText;
  }

  @override
  int get hashCode => Object.hash(
    seed,
    Object.hashAllUnordered(patterns),
    color,
    lineWidth,
    opacity,
    rosetteAlignment,
    rosetteScale,
    microprint,
    microprintText,
  );
}

/// Deterministic pseudo-random numbers from a string seed.
///
/// FNV-1a over the seed's UTF-8 bytes, finished with MurmurHash3's fmix32 so
/// seeds that differ by one character land far apart, then mulberry32. All
/// arithmetic stays within 32 bits, so results match on the VM and the web.
class GuillocheRandom {
  GuillocheRandom(String seed) : _state = _hash(seed);

  int _state;

  static int _hash(String seed) {
    var h = 0x811C9DC5;
    for (final byte in utf8.encode(seed)) {
      h ^= byte;
      h = _imul(h, 0x01000193);
    }
    h ^= h >> 16;
    h = _imul(h, 0x85EBCA6B);
    h ^= h >> 13;
    h = _imul(h, 0xC2B2AE35);
    h ^= h >> 16;
    return h;
  }

  /// 32-bit wrapping multiply that is exact on the web, where ints are doubles.
  static int _imul(int a, int b) {
    final aHi = (a >> 16) & 0xFFFF;
    final aLo = a & 0xFFFF;
    final bHi = (b >> 16) & 0xFFFF;
    final bLo = b & 0xFFFF;
    final mid = ((aHi * bLo + aLo * bHi) & 0xFFFF) * 0x10000;
    return (aLo * bLo + mid) & 0xFFFFFFFF;
  }

  /// Next value in 0 .. 2^32 - 1.
  int nextUint32() {
    _state = (_state + 0x6D2B79F5) & 0xFFFFFFFF;
    var t = _state;
    t = _imul(t ^ (t >> 15), t | 1);
    t = (t ^ ((t + _imul(t ^ (t >> 7), t | 61)) & 0xFFFFFFFF)) & 0xFFFFFFFF;
    return (t ^ (t >> 14)) & 0xFFFFFFFF;
  }

  /// Next value in [0, 1).
  double nextDouble() => nextUint32() / 4294967296.0;

  /// Next value in [min, max).
  double range(double min, double max) => min + (max - min) * nextDouble();

  /// One element of [options].
  T pick<T>(List<T> options) => options[nextUint32() % options.length];
}
