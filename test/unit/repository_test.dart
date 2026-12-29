import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tinta_clara/features/contrast/data/mobilelab.dart';

import '../fakes.dart';

const base = 'http://localhost:4566/';
MobileLab lab(Future<http.Response> Function(http.Request) send) => MobileLab(
  MockClient(send),
  base,
  timeout: const Duration(milliseconds: 120),
);

void main() {
  test('serialización estable y validación del contrato', () {
    final fields = SampleDto.encode(demo());
    expect(SampleDto.decode(fields).report, demo().report);
    for (final map in [
      {'large': 0},
      {'goal': 'abcd'},
      {'name': false},
      {'ink': 'no'},
    ]) {
      expect(
        () => SampleDto.decode({...fields, ...map}),
        throwsFormatException,
      );
    }
  });
  test('GET conserva caracteres UTF-8 y usa la ruta declarada', () async {
    final repo = lab((r) async {
      expect(r.method, 'GET');
      expect(r.url.toString(), '${base}api/swatches');
      return http.Response.bytes(
        utf8.encode(jsonEncode([SampleDto.encode(demo())])),
        200,
      );
    });
    expect((await repo.list()).single.name, 'Ámbar');
  });
  test('PUT estable y DELETE 204 sin cuerpo', () async {
    final repo = lab((r) async {
      expect(r.url.path, '/api/swatches/swatch');
      if (r.method == 'PUT') {
        expect(jsonDecode(utf8.decode(r.bodyBytes))['ink'], '#777777');
        return http.Response.bytes(r.bodyBytes, 201);
      }
      expect(r.method, 'DELETE');
      return http.Response('', 204);
    });
    expect((await repo.save(demo())).report, demo().report);
    await repo.remove('swatch');
    await expectLater(repo.remove('../'), throwsA(isA<LabError>()));
  });
  test('rechaza respuestas deformadas e ID inesperado', () async {
    for (final raw in ['{}', '[]@', '[null]']) {
      await expectLater(
        lab((_) async => http.Response(raw, 200)).list(),
        throwsA(isA<LabError>()),
      );
    }
    await expectLater(
      lab(
        (_) async => http.Response(
          jsonEncode({...SampleDto.encode(demo()), 'id': 'otro'}),
          200,
        ),
      ).save(demo()),
      throwsA(isA<LabError>()),
    );
  });
  test('propaga HTTP, desconexión y timeout como errores de datos', () async {
    for (final code in [401, 403, 404, 409, 503]) {
      await expectLater(
        lab((_) async => http.Response('', code)).list(),
        throwsA(predicate((e) => e.toString().contains('$code'))),
      );
    }
    await expectLater(
      lab((_) async => throw http.ClientException('offline')).list(),
      throwsA(isA<LabError>()),
    );
    await expectLater(
      lab((_) => Completer<http.Response>().future).list(),
      throwsA(predicate((e) => e.toString().contains('tiempo'))),
    );
  });
}
