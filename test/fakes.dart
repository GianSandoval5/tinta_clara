import 'package:tinta_clara/features/contrast/domain/ink.dart';

Sample demo({
  String name = 'Ámbar',
  String text = '777',
  String paper = 'fff',
  Goal goal = Goal.aa,
  bool large = false,
}) => Sample(
  id: 'swatch',
  name: name,
  ink: Ink.parse(text),
  paper: Ink.parse(paper),
  goal: goal,
  large: large,
);

class FakeRepo implements SampleRepository {
  final List<Sample> data = [];
  bool fail = false;
  void check() {
    if (fail) {
      throw Exception('Sin servicio');
    }
  }

  @override
  Future<List<Sample>> list() async {
    check();
    return [...data];
  }

  @override
  Future<Sample> save(Sample value) async {
    check();
    data.removeWhere((s) => s.id == value.id);
    data.add(value);
    return value;
  }

  @override
  Future<void> remove(String id) async {
    check();
    data.removeWhere((s) => s.id == id);
  }
}
