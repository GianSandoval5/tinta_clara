import 'package:flutter/foundation.dart';

import '../domain/ink.dart';

class Shelf extends ChangeNotifier {
  Shelf(this.repository);
  final SampleRepository repository;
  List<Sample> _items = [];
  List<Sample> get items => List.unmodifiable(_items);
  bool busy = false;
  bool _disposed = false;
  String? error;
  Future<bool> _run(Future<void> Function() operation) async {
    if (busy || _disposed) return false;
    busy = true;
    error = null;
    notifyListeners();
    try {
      await operation();
      return true;
    } on Exception catch (e) {
      error = e.toString();
      return false;
    } finally {
      busy = false;
      if (!_disposed) notifyListeners();
    }
  }

  Future<bool> load() => _run(() async {
    _items = await repository.list();
  });
  Future<bool> save(Sample item) => _run(() async {
    final saved = await repository.save(item);
    _items = [saved, ..._items.where((x) => x.id != saved.id)];
  });
  Future<bool> remove(String id) => _run(() async {
    await repository.remove(id);
    _items.removeWhere((x) => x.id == id);
  });
  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
