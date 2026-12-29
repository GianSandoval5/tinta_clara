import 'dart:math' as math;

enum Goal {
  aa('AA', 4.5, 3),
  aaa('AAA', 7, 4.5);

  const Goal(this.label, this.normal, this.large);
  final String label;
  final double normal, large;
}

class Ink {
  const Ink._(this.rgb);
  factory Ink.parse(String raw) {
    final value = raw.trim().toUpperCase();
    if (!RegExp(r'^#?([0-9A-F]{3}|[0-9A-F]{6})$').hasMatch(value)) {
      throw const FormatException('Usa 3 o 6 dígitos hexadecimales.');
    }
    final digits = value.replaceFirst('#', '');
    return Ink._(
      int.parse(
        digits.length == 3 ? digits.split('').map((x) => x + x).join() : digits,
        radix: 16,
      ),
    );
  }
  final int rgb;
  String get hex => '#${rgb.toRadixString(16).padLeft(6, "0").toUpperCase()}';
  int _channel(int shift) => (rgb >> shift) & 255;
  double _linear(int shift) {
    final x = _channel(shift) / 255;
    return x <= 0.04045
        ? x / 12.92
        : math.pow((x + 0.055) / 1.055, 2.4).toDouble();
  }

  double get luminance =>
      0.2126 * _linear(16) + 0.7152 * _linear(8) + 0.0722 * _linear(0);
  double contrast(Ink other) {
    final a = luminance, b = other.luminance;
    return (math.max(a, b) + 0.05) / (math.min(a, b) + 0.05);
  }

  Ink _blend(int end, int step) {
    int mix(int shift) =>
        ((_channel(shift) * (255 - step) + end * step) / 255).round();
    return Ink._((mix(16) << 16) | (mix(8) << 8) | mix(0));
  }

  // Explore both rays in sRGB. The first passing step uses the least
  // mixing along these rays, not necessarily the smallest perceptual change.
  Ink? suggest(Ink paper, double threshold) {
    for (var step = 0; step <= 255; step++) {
      for (final end in [0, 255]) {
        final trial = _blend(end, step);
        if (trial.contrast(paper) >= threshold) return trial;
      }
    }
    return null;
  }
}

class Sample {
  Sample({
    required this.id,
    required String name,
    required this.ink,
    required this.paper,
    required this.goal,
    this.large = false,
  }) : name = name.trim() {
    if (!RegExp(r'^[a-zA-Z0-9_-]{1,80}$').hasMatch(id) ||
        this.name.length < 2 ||
        this.name.length > 48 ||
        this.name.contains(RegExp(r'[\r\n]'))) {
      throw const FormatException('Usa un nombre de 2 a 48 caracteres.');
    }
  }
  final String id, name;
  final Ink ink, paper;
  final Goal goal;
  final bool large;
  double get ratio => ink.contrast(paper);
  double get threshold => large ? goal.large : goal.normal;
  bool get passes => ratio >= threshold;
  String get target => '${goal.label} · ${large ? "Grande" : "Normal"}';
  String get result => passes ? 'Cumple' : 'Revisar';
  String get displayRatio => ((ratio * 100).floor() / 100).toStringAsFixed(2);
  Sample recolor(Ink text, Ink background) => Sample(
    id: id,
    name: name,
    ink: text,
    paper: background,
    goal: goal,
    large: large,
  );
  String get report =>
      '$name\nTexto ${ink.hex} · Fondo ${paper.hex}\n$displayRatio:1 · $target · $result (mínimo $threshold:1)';
}

abstract interface class SampleRepository {
  Future<List<Sample>> list();
  Future<Sample> save(Sample value);
  Future<void> remove(String id);
}
