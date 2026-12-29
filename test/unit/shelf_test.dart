import 'package:flutter_test/flutter_test.dart';
import 'package:tinta_clara/features/contrast/presentation/shelf.dart';

import '../fakes.dart';

void main() {
  test('una operación a la vez y reemplazo por ID', () async {
    final repo = FakeRepo();
    final shelf = Shelf(repo);
    final states = <bool>[];
    shelf.addListener(() => states.add(shelf.busy));
    final saving = shelf.save(demo());
    expect(await shelf.remove('swatch'), false);
    expect(await saving, true);
    expect(states, [true, false]);
    await shelf.save(demo(name: 'Otro'));
    expect(shelf.items.single.name, 'Otro');
    await shelf.remove('swatch');
    expect(shelf.items, isEmpty);
  });
  test(
    'preserva la lista ante error y limpia el aviso al reintentar',
    () async {
      final repo = FakeRepo();
      final shelf = Shelf(repo);
      await shelf.save(demo());
      repo.fail = true;
      expect(await shelf.remove('swatch'), false);
      expect(shelf.error, contains('Sin servicio'));
      expect(shelf.items, hasLength(1));
      repo.fail = false;
      expect(await shelf.load(), true);
      expect(shelf.error, isNull);
    },
  );
}
