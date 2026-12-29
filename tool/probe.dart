import 'package:http/http.dart' as http;
import 'package:tinta_clara/features/contrast/domain/ink.dart';
import 'package:tinta_clara/features/contrast/data/mobilelab.dart';

Future<void> main(List<String> args) async {
  final client = http.Client();
  try {
    final repo = MobileLab(client, args.first);
    const id = 'probe';
    final values = await repo.list();
    if (!values.any((s) => s.id == 'demo-noche')) {
      throw StateError('Faltan semillas');
    }
    final found = values.where((v) => v.id == id);
    switch (args.last) {
      case 'write':
        final sample = Sample(
          id: id,
          name: 'Prueba ámbar',
          ink: Ink.parse('777'),
          paper: Ink.parse('FFF'),
          goal: Goal.aa,
        );
        await repo.save(sample);
        if ((await repo.list()).firstWhere((s) => s.id == id).passes) {
          throw StateError('Creación');
        }
        await repo.save(sample.recolor(Ink.parse('767676'), sample.paper));
      case 'restart':
        if (found.single.ink.hex != '#767676' ||
            !found.single.passes ||
            found.single.name != 'Prueba ámbar') {
          throw StateError('Reemplazo o persistencia');
        }
        await repo.remove(id);
      case 'deleted':
        if (found.isNotEmpty) throw StateError('Borrado');
      default:
        throw ArgumentError('Fase inválida');
    }
  } finally {
    client.close();
  }
}
