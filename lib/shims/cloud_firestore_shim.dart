import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/app_config.dart';

class Timestamp {
  final DateTime value;
  Timestamp(this.value);

  static Timestamp fromDate(DateTime date) => Timestamp(date);
}

class DocumentSnapshot {
  final String id;
  final Map<String, dynamic>? _data;
  DocumentSnapshot(this.id, this._data);

  bool get exists => _data != null;
  Map<String, dynamic>? data() => _data;
  dynamic operator [](String key) => _data?[key];
}

class QueryDocumentSnapshot extends DocumentSnapshot {
  QueryDocumentSnapshot(super.id, super._data);
}

class QuerySnapshot {
  final List<DocumentSnapshot> docs;
  QuerySnapshot(this.docs);

  int get size => docs.length;
}

class Query {
  final CollectionReference _collection;
  final List<Map<String, dynamic>> _filters;
  final List<Map<String, dynamic>> _orderBy;
  final int? _limit;

  Query(
    this._collection, {
    List<Map<String, dynamic>> filters = const [],
    List<Map<String, dynamic>> orderBy = const [],
    int? limit,
  })  : _filters = filters,
        _orderBy = orderBy,
        _limit = limit;

  Query where(
    String field, {
    Object? isEqualTo,
    Object? isLessThan,
    Object? isGreaterThan,
    Object? isNotEqualTo,
  }) {
    final filter = <String, dynamic>{'field': field};
    if (isEqualTo != null) filter['isEqualTo'] = isEqualTo;
    if (isLessThan != null) filter['isLessThan'] = isLessThan;
    if (isGreaterThan != null) filter['isGreaterThan'] = isGreaterThan;
    if (isNotEqualTo != null) filter['isNotEqualTo'] = isNotEqualTo;
    return Query(_collection,
        filters: [..._filters, filter], orderBy: _orderBy);
  }

  Query orderBy(String field, {bool descending = false}) {
    return Query(_collection,
        filters: _filters,
        orderBy: [
          ..._orderBy,
          {'field': field, 'descending': descending}
        ],
        limit: _limit);
  }

  Query limit(int limit) {
    return Query(_collection,
        filters: _filters, orderBy: _orderBy, limit: limit);
  }

  Future<QuerySnapshot> get() async {
    final snapshot = await _collection.get();
    var docs = snapshot.docs;

    for (final filter in _filters) {
      final field = filter['field'] as String;
      final value = filter['isEqualTo'];
      if (value != null) {
        docs = docs.where((doc) => doc[field] == value).toList();
      }
    }

    if (_orderBy.isNotEmpty) {
      docs.sort((a, b) {
        final field = _orderBy.first['field'] as String;
        final descending = _orderBy.first['descending'] == true;
        final aVal = a[field];
        final bVal = b[field];
        final result = Comparable.compare(
          aVal?.toString() ?? '',
          bVal?.toString() ?? '',
        );
        return descending ? -result : result;
      });
    }

    if (_limit != null && _limit! > 0 && docs.length > _limit!) {
      docs = docs.take(_limit!).toList();
    }

    return QuerySnapshot(docs);
  }

  Stream<QuerySnapshot> snapshots(
      {Duration pollInterval = const Duration(seconds: 3)}) async* {
    while (true) {
      try {
        yield await get();
      } catch (_) {
        yield QuerySnapshot([]);
      }
      await Future.delayed(pollInterval);
    }
  }
}

class DocumentReference {
  final String collectionPath;
  final String id;
  DocumentReference(this.collectionPath, this.id);

  CollectionReference collection(String path) {
    return CollectionReference('$collectionPath/$id/$path');
  }

  Future<DocumentSnapshot> get() async {
    final url = Uri.parse('${AppConfig.backendUrl}/api/$collectionPath/$id');
    final resp = await http.get(url);
    if (resp.statusCode == 200) {
      final body = jsonDecode(resp.body);
      return DocumentSnapshot(id, body['data'] ?? body);
    }
    throw Exception('Document not found');
  }

  Future<void> set(Map<String, dynamic> data) async {
    final url = Uri.parse('${AppConfig.backendUrl}/api/$collectionPath/$id');
    await http.put(url,
        body: jsonEncode(data), headers: {'Content-Type': 'application/json'});
  }

  Future<void> update(Map<String, dynamic> data) async {
    final url = Uri.parse('${AppConfig.backendUrl}/api/$collectionPath/$id');
    await http.patch(url,
        body: jsonEncode(data), headers: {'Content-Type': 'application/json'});
  }

  Future<void> delete() async {
    final url = Uri.parse('${AppConfig.backendUrl}/api/$collectionPath/$id');
    await http.delete(url);
  }
}

class CollectionReference {
  final String name;
  CollectionReference(this.name);

  DocumentReference doc([String? id]) {
    if (id == null) {
      final generated = DateTime.now().microsecondsSinceEpoch.toString();
      return DocumentReference(name, generated);
    }
    return DocumentReference(name, id);
  }

  Query where(
    String field, {
    Object? isEqualTo,
    Object? isLessThan,
    Object? isGreaterThan,
    Object? isNotEqualTo,
  }) {
    return Query(this).where(field,
        isEqualTo: isEqualTo,
        isLessThan: isLessThan,
        isGreaterThan: isGreaterThan,
        isNotEqualTo: isNotEqualTo);
  }

  Query orderBy(String field, {bool descending = false}) {
    return Query(this).orderBy(field, descending: descending);
  }

  CollectionReference collection(String path) {
    return CollectionReference('$name/$path');
  }

  Future<QuerySnapshot> get() async {
    final url = Uri.parse('${AppConfig.backendUrl}/api/$name');
    final resp = await http.get(url);
    if (resp.statusCode == 200) {
      final body = jsonDecode(resp.body);
      final list = body is Map && body['data'] != null ? body['data'] : body;
      if (list is List) {
        final docs = list
            .map((e) => QueryDocumentSnapshot(
                e['_id']?.toString() ?? '', Map<String, dynamic>.from(e)))
            .toList();
        return QuerySnapshot(docs);
      }
      return QuerySnapshot([]);
    }
    throw Exception('Collection fetch failed');
  }

  Future<DocumentReference> add(Map<String, dynamic> data) async {
    final url = Uri.parse('${AppConfig.backendUrl}/api/$name');
    final resp = await http.post(url,
        body: jsonEncode(data), headers: {'Content-Type': 'application/json'});
    if (resp.statusCode == 200 || resp.statusCode == 201) {
      final body = jsonDecode(resp.body);
      final id = body['id'] ??
          body['data']?['_id'] ??
          body['data']?['id'] ??
          (body['_id'] ?? '');
      return DocumentReference(name, id.toString());
    }
    throw Exception('Add failed');
  }

  Stream<QuerySnapshot> snapshots(
      {Duration pollInterval = const Duration(seconds: 3)}) async* {
    while (true) {
      try {
        final q = await get();
        yield q;
      } catch (_) {
        yield QuerySnapshot([]);
      }
      await Future.delayed(pollInterval);
    }
  }
}

class FieldValue {
  static Map<String, dynamic> serverTimestamp() => {
        'serverTimestamp': true,
      };

  static Map<String, dynamic> arrayUnion(Object value) => {
        'arrayUnion': value,
      };

  static Map<String, dynamic> increment(num value) => {
        'increment': value,
      };
}

class WriteBatch {
  final List<Map<String, dynamic>> _ops = [];

  void set(DocumentReference ref, Map<String, dynamic> data) {
    _ops.add({'op': 'set', 'ref': ref, 'data': data});
  }

  void update(DocumentReference ref, Map<String, dynamic> data) {
    _ops.add({'op': 'update', 'ref': ref, 'data': data});
  }

  void delete(DocumentReference ref) {
    _ops.add({'op': 'delete', 'ref': ref});
  }

  Future<void> commit() async {
    for (final op in _ops) {
      final ref = op['ref'] as DocumentReference;
      final data = op['data'] as Map<String, dynamic>?;
      switch (op['op']) {
        case 'set':
          await ref.set(data ?? {});
          break;
        case 'update':
          await ref.update(data ?? {});
          break;
        case 'delete':
          await ref.delete();
          break;
      }
    }
  }
}

class FirebaseFirestore {
  FirebaseFirestore._();
  static final FirebaseFirestore instance = FirebaseFirestore._();

  CollectionReference collection(String name) => CollectionReference(name);
  WriteBatch batch() => WriteBatch();
}
