import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../domain/ink.dart';

class SampleDto {
  static Map<String, Object> encode(Sample s) => {
    'id': s.id,
    'name': s.name,
    'ink': s.ink.hex,
    'paper': s.paper.hex,
    'goal': s.goal.name,
    'large': s.large,
  };
  static Sample decode(Object? data) {
    if (data case {
      'id': String id,
      'name': String name,
      'ink': String ink,
      'paper': String paper,
      'goal': String goal,
      'large': bool large,
    }) {
      if (Goal.values.any((g) => g.name == goal)) {
        return Sample(
          id: id,
          name: name,
          ink: Ink.parse(ink),
          paper: Ink.parse(paper),
          goal: Goal.values.byName(goal),
          large: large,
        );
      }
    }
    throw const FormatException('Combinación incompatible');
  }
}

class LabError implements Exception {
  const LabError(this.message);
  final String message;
  @override
  String toString() => message;
}

class MobileLab implements SampleRepository {
  MobileLab(
    this.client,
    String base, {
    this.timeout = const Duration(seconds: 5),
  }) : _base = base.trim().replaceFirst(RegExp(r'/+$'), '');
  final String _base;
  final http.Client client;
  final Duration timeout;
  String get _collection => '$_base/api/swatches';
  Future<T> _request<T>(
    Future<http.Response> Function() call,
    T Function(Object?) convert,
  ) async {
    try {
      final url = Uri.tryParse(_base);
      if (url == null ||
          !['http', 'https'].contains(url.scheme) ||
          url.host.isEmpty ||
          url.hasQuery ||
          url.hasFragment ||
          url.userInfo.isNotEmpty) {
        throw const LabError('Revisa la URL de MobileLab.');
      }
      final response = await call().timeout(timeout);
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw LabError('MobileLab respondió HTTP ${response.statusCode}.');
      }
      return convert(
        response.statusCode == 204
            ? null
            : jsonDecode(utf8.decode(response.bodyBytes)),
      );
    } on TimeoutException {
      throw const LabError('Se agotó el tiempo de espera.');
    } on FormatException {
      throw const LabError('Respuesta no válida de MobileLab.');
    } on LabError {
      rethrow;
    } on Exception {
      throw const LabError('Comprueba la conexión y el proceso de MobileLab.');
    }
  }

  @override
  Future<List<Sample>> list() =>
      _request(() => client.get(Uri.parse(_collection)), (raw) {
        if (raw is! List) throw const FormatException();
        return raw.map(SampleDto.decode).toList();
      });
  @override
  Future<Sample> save(Sample value) => _request(
    () => client.put(
      Uri.parse('$_collection/${value.id}'),
      headers: {'Content-Type': 'application/json; charset=utf-8'},
      body: utf8.encode(jsonEncode(SampleDto.encode(value))),
    ),
    (raw) {
      final saved = SampleDto.decode(raw);
      if (saved.id != value.id) throw const FormatException();
      return saved;
    },
  );
  @override
  Future<void> remove(String id) async {
    if (!RegExp(r'^[a-zA-Z0-9_-]{1,80}$').hasMatch(id)) {
      throw const LabError('Identificador inválido.');
    }
    await _request<void>(
      () => client.delete(Uri.parse('$_collection/$id')),
      (_) {},
    );
  }
}
