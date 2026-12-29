import 'package:flutter_test/flutter_test.dart';
import 'package:tinta_clara/features/contrast/domain/ink.dart';

import '../fakes.dart';

void main() {
  test('normaliza HEX abreviado y rechaza alfa o caracteres extra', () {
    expect(Ink.parse(' #aB2 ').hex, '#AABB22');
    for (final bad in ['#ggg', 'ABCDE', '#AABBCCFF', '-fff', '']) {
      expect(() => Ink.parse(bad), throwsFormatException);
    }
  });
  test('valida nombres e identificadores', () {
    expect(() => demo(name: ' x  '), throwsFormatException);
    expect(() => demo(name: 'a' * 49), throwsFormatException);
    expect(
      () => Sample(
        id: '../',
        name: 'Prueba',
        ink: Ink.parse('000'),
        paper: Ink.parse('fff'),
        goal: Goal.aa,
      ),
      throwsFormatException,
    );
  });
  test('extremos y simetría de la relación', () {
    expect(demo(text: '000').ratio, closeTo(21, 1e-9));
    expect(demo(text: 'FFF').ratio, 1);
    expect(demo().ratio, demo(text: 'fff', paper: '777').ratio);
    expect(Ink.parse('f00').luminance, closeTo(.2126, 1e-7));
  });
  test('umbral sin redondear y presentación truncada', () {
    expect(demo().ratio, closeTo(4.47809, .00001));
    expect(demo().displayRatio, '4.47');
    expect(demo().passes, isFalse);
    expect(demo(text: '767676').passes, isTrue);
    expect(demo(large: true).passes, isTrue);
    expect(demo(large: true, goal: Goal.aaa).passes, isFalse);
    expect(demo(text: '666', goal: Goal.aaa).passes, isFalse);
    expect(demo(text: '666', goal: Goal.aaa, large: true).passes, isTrue);
  });
  test('la sugerencia apenas oscurece el gris y respeta un color válido', () {
    final s = demo();
    expect(s.ink.suggest(s.paper, s.threshold)?.hex, '#767676');
    expect(Ink.parse('222').suggest(s.paper, 7)?.hex, '#222222');
    expect(
      Ink.parse('222').suggest(Ink.parse('111'), 7)!.contrast(Ink.parse('111')),
      greaterThanOrEqualTo(7),
    );
  });
  test('un fondo medio puede impedir AAA cambiando solo la tinta', () {
    expect(Ink.parse('777').suggest(Ink.parse('777'), 7), isNull);
  });
}
