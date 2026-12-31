import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite/sqflite.dart';
import 'package:tautulli_remote/core/database/data/datasources/database.dart';
import 'package:tautulli_remote/core/database/data/models/server_model.dart';
import 'package:tautulli_remote/features/logging/domain/usecases/logging.dart';

class _Logging extends Fake implements Logging {
  final errors = <String>[];

  @override
  void error(String text) => errors.add(text);
}

/// Holds the servers table in memory. The only filter it knows is `tautulli_id`.
class _Database extends Fake implements Database, Transaction {
  final rows = <Map<String, Object?>>[];

  @override
  Future<T> transaction<T>(Future<T> Function(Transaction txn) action, {bool? exclusive}) => action(this);

  @override
  Future<List<Map<String, Object?>>> query(
    String table, {
    bool? distinct,
    List<String>? columns,
    String? where,
    List<Object?>? whereArgs,
    String? groupBy,
    String? having,
    String? orderBy,
    int? limit,
    int? offset,
  }) async => [
    for (final row in rows)
      if (where == null || row['tautulli_id'] == whereArgs!.single) row,
  ];

  @override
  Future<int> delete(String table, {String? where, List<Object?>? whereArgs}) async {
    final before = rows.length;
    rows.removeWhere((row) => row['tautulli_id'] == whereArgs!.single);
    return before - rows.length;
  }

  @override
  Future<int> insert(
    String table,
    Map<String, Object?> values, {
    String? nullColumnHack,
    ConflictAlgorithm? conflictAlgorithm,
  }) async {
    final id = rows.length + 1;
    rows.add({...values, 'id': id});
    return id;
  }
}

class _DBProvider extends DBProvider {
  _DBProvider(this.db, {_Logging? logging}) : super(logging: logging ?? _Logging());

  final Database db;

  @override
  Future initDB() async => db;
}

ServerModel _server(String tautulliId) => ServerModel(
  sortIndex: 0,
  plexName: tautulliId,
  plexIdentifier: 'plex',
  tautulliId: tautulliId,
  primaryConnectionAddress: 'http://test',
  primaryConnectionProtocol: 'http',
  primaryConnectionDomain: 'test',
  deviceToken: 'token',
  primaryActive: true,
  pushRegistered: false,
  plexPass: false,
  customHeaders: const [],
);

void main() {
  test('a server whose row cannot be read is not found, and adding it again replaces the row', () async {
    final db = _Database()
      ..rows.addAll([
        {..._server('other').toJson(), 'id': 1},
        {..._server('broken').toJson(), 'id': 2, 'plex_name': null},
      ]);
    final provider = _DBProvider(db);

    expect(await provider.getServerByTautulliId('broken'), isNull);

    await provider.addServer(_server('broken'));

    expect((await provider.getServerByTautulliId('broken'))?.plexName, 'broken');
    expect(db.rows.map((row) => row['tautulli_id']), ['other', 'broken']);
  });

  test('a server whose row cannot be read is logged once', () async {
    final db = _Database()
      ..rows.addAll([
        {..._server('other').toJson(), 'id': 1},
        {..._server('broken').toJson(), 'id': 2, 'plex_name': null},
      ]);
    final logging = _Logging();
    final provider = _DBProvider(db, logging: logging);

    await provider.getAllServers();
    await provider.getAllServers();

    expect(logging.errors, hasLength(1));
  });
}
