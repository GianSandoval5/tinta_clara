import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tinta_clara/main.dart';
import 'package:tinta_clara/features/contrast/data/mobilelab.dart';

import '../test/fakes.dart';

void main() {
  testWidgets('Capturas del árbol real de widgets con semillas locales', (
    t,
  ) async {
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = const Size(412, 880);
    addTearDown(t.view.resetPhysicalSize);
    addTearDown(t.view.resetDevicePixelRatio);
    final repo = FakeRepo();
    await t.runAsync(() async {
      final fonts =
          '${Platform.environment["FLUTTER_ROOT"]}/bin/cache/artifacts/material_fonts';
      for (final family in ['Roboto', 'MaterialIcons']) {
        final loader = FontLoader(family);
        for (final style
            in family == 'Roboto'
                ? ['Regular.ttf', 'Bold.ttf', 'Black.ttf']
                : ['Regular.otf']) {
          loader.addFont(
            File('$fonts/$family-$style')
                .readAsBytes()
                .then((data) => ByteData.sublistView(data)),
          );
        }
        await loader.load();
      }
      final list = jsonDecode(
        await File('mobilelab/seeds/swatches.json').readAsString(),
      ) as List;
      repo.data.addAll(list.map(SampleDto.decode));
    });
    final key = GlobalKey();
    await t.pumpWidget(
      RepaintBoundary(
        key: key,
        child: TintaApp(repository: repo),
      ),
    );
    await t.pumpAndSettle();
    Future<void> save(String name) async {
      final boundary =
          key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      await t.runAsync(() async {
        final image = await boundary.toImage(pixelRatio: 2);
        final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
        await File('docs/media/$name.png')
            .writeAsBytes(bytes!.buffer.asUint8List());
        image.dispose();
      });
    }

    Future<void> tap(String text) async {
      await t.tap(find.text(text));
      await t.pumpAndSettle();
    }

    await save('taller');
    await tap('Probar ajustes');
    await save('ajustes');
    await t.tap(find.byType(BackButton));
    await t.pumpAndSettle();
    await tap('Muestras');
    await save('muestras');
    await tap('Noche de tinta');
    await save('ficha');
  });
}
