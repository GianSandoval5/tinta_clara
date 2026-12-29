import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tinta_clara/main.dart';

import 'fakes.dart';

Future<void> mount(WidgetTester t, FakeRepo repo, {double width = 400}) async {
  t.view.physicalSize = Size(width, 864);
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.resetPhysicalSize);
  addTearDown(t.view.resetDevicePixelRatio);
  await t.pumpWidget(TintaApp(repository: repo));
  await t.pumpAndSettle();
}

Future<void> press(WidgetTester t, String text) async {
  final target = find.text(text).last;
  await t.ensureVisible(target);
  await t.pumpAndSettle();
  await t.tap(target);
  await t.pumpAndSettle();
}

void main() {
  testWidgets('ajusta AA, guarda, edita y elimina con confirmación', (t) async {
    final repo = FakeRepo();
    await mount(t, repo);
    expect(find.text('4.47:1'), findsOneWidget);
    await press(t, 'Probar ajustes');
    await press(t, 'Aplicar texto');
    expect(find.text('4.54:1'), findsOneWidget);
    await t.enterText(find.byType(TextField).last, 'Botón');
    await press(t, 'Guardar muestra');
    expect(repo.data.single.ink.hex, '#767676');
    await press(t, 'Botón');
    await press(t, 'Editar');
    await t.enterText(find.byType(TextField).last, 'Enlace');
    await press(t, 'Guardar cambios');
    expect(repo.data.single.name, 'Enlace');
    await press(t, 'Eliminar muestra');
    await press(t, 'Cancelar');
    expect(repo.data, hasLength(1));
    await press(t, 'Eliminar muestra');
    await press(t, 'Eliminar');
    expect(repo.data, isEmpty);
  });
  testWidgets('validación y meta grande en móvil estrecho', (t) async {
    await mount(t, FakeRepo(), width: 320);
    final first = find.byType(TextField).first;
    await t.enterText(first, 'G0');
    await t.pumpAndSettle();
    expect(find.text('Ej. #6F42AD'), findsOneWidget);
    await t.enterText(first, '777');
    await t.pumpAndSettle();
    await press(t, 'Grande');
    expect(find.text('Cumple'), findsOneWidget);
    await press(t, 'Guardar muestra');
    expect(find.textContaining('2 a 48'), findsOneWidget);
    expect(t.takeException(), isNull);
  });
  testWidgets('recuperación del servicio, filtro y guía en tableta', (t) async {
    final repo = FakeRepo()..fail = true;
    await mount(t, repo, width: 900);
    await press(t, 'Muestras');
    expect(find.textContaining('Sin servicio'), findsOneWidget);
    repo.fail = false;
    repo.data.add(demo(text: '000'));
    await press(t, 'Reintentar');
    expect(find.text('Ámbar'), findsOneWidget);
    await press(t, 'Por revisar');
    expect(find.textContaining('Sin combinaciones'), findsOneWidget);
    await press(t, 'Guía');
    expect(find.text('Cómo leer la escala'), findsOneWidget);
  });
}
