import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_app_group_directory/flutter_app_group_directory.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';

import '../../../../features/logging/domain/usecases/logging.dart';
import '../../../../features/settings/data/models/connection_address_model.dart';
import '../../../../features/settings/data/models/custom_header_model.dart';
import '../../../error/exception.dart';
import '../../../utilities/cast.dart';
import '../models/server_model.dart';

class DBProvider {
  final Logging logging;

  DBProvider({required this.logging});

  Database? _database;

  /// Rows already logged as unreadable. Servers are read for every picture, which would flood the log.
  final _loggedRowIds = <Object?>{};

  Future<Database?> get database async {
    // Avoid possible race condition where openDatabase is called twice
    if (_database != null) {
      return _database;
    }

    _database = await initDB();
    return _database;
  }

  Future initDB() async {
    Directory? documentsDir = (defaultTargetPlatform == TargetPlatform.iOS)
        ? await FlutterAppGroupDirectory.getAppGroupDirectory(
            'group.com.tautulli.tautulliRemote.onesignal',
          )
        : await getApplicationDocumentsDirectory();

    // If documentsDir ends up null throw DatabaseInitException.
    if (documentsDir == null) {
      throw DatabaseInitException();
    }

    String path = join(documentsDir.path, 'tautulli_remote.db');

    return await openDatabase(
      path,
      version: 8,
      onOpen: (db) async {},
      onCreate: (Database db, int version) async {
        var batch = db.batch();
        _createTableServerV8(batch);
        await batch.commit();
      },
      onUpgrade: (Database db, int oldVersion, int newVersion) async {
        logging.info('DB :: Upgrading DB');

        var batch = db.batch();
        if (oldVersion == 1) {
          _updateTableServerV1toV8(batch);
          await _addInitialIndexValue(db, batch);
        }
        if (oldVersion == 2) {
          _updateTableServerV2toV8(batch);
          await _addInitialIndexValue(db, batch);
        }
        if (oldVersion == 3) {
          _updateTableServerV3toV8(batch);
          await _addInitialIndexValue(db, batch);
        }
        if (oldVersion == 4) {
          _updateTableServerV4toV8(batch);
          await _addInitialIndexValue(db, batch);
        }
        if (oldVersion == 5) {
          _updateTableServerV5toV8(batch);
          await _addInitialIndexValue(db, batch);
        }
        if (oldVersion == 6) {
          _updateTableServerV6toV8(batch);
        }
        if (oldVersion == 7) {
          // Database version 8 marks the start of app version 3.
          // Therefore we need to update a few things for a smooth migration.
          await _refactorCustomHeaders(db, batch);
          await _setPushRegisteredToFalse(db, batch);
        }
        await batch.commit();
      },
    );
  }

  // `onesignal_registered` is where ServerModel.pushRegistered is stored; renaming
  // it would orphan every existing row's value, so the migrations below keep it too.
  void _createTableServerV8(Batch batch) {
    batch.execute('''CREATE TABLE servers(
                    id INTEGER PRIMARY KEY,
                    sort_index INTEGER,
                    plex_name TEXT,
                    plex_identifier TEXT,
                    tautulli_id TEXT,
                    primary_connection_address TEXT,
                    primary_connection_protocol TEXT,
                    primary_connection_domain TEXT,
                    primary_connection_path TEXT,
                    secondary_connection_address TEXT,
                    secondary_connection_protocol TEXT,
                    secondary_connection_domain TEXT,
                    secondary_connection_path TEXT,
                    device_token TEXT,
                    primary_active INTEGER,
                    onesignal_registered INTEGER,
                    plex_pass INTEGER,
                    date_format TEXT,
                    time_format TEXT,
                    custom_headers TEXT
                  )''');
  }

  void _updateTableServerV1toV8(Batch batch) {
    batch.execute('ALTER TABLE servers ADD plex_pass INTEGER');
    batch.execute('ALTER TABLE servers ADD date_format TEXT');
    batch.execute('ALTER TABLE servers ADD time_format TEXT');
    batch.execute('ALTER TABLE servers ADD plex_identifier TEXT');
    batch.execute('ALTER TABLE servers ADD sort_index INTEGER');
    batch.execute('ALTER TABLE servers ADD onesignal_registered INTEGER');
    batch.execute('ALTER TABLE servers ADD custom_headers TEXT');
  }

  void _updateTableServerV2toV8(Batch batch) {
    batch.execute('ALTER TABLE servers ADD date_format TEXT');
    batch.execute('ALTER TABLE servers ADD time_format TEXT');
    batch.execute('ALTER TABLE servers ADD plex_identifier TEXT');
    batch.execute('ALTER TABLE servers ADD sort_index INTEGER');
    batch.execute('ALTER TABLE servers ADD onesignal_registered INTEGER');
    batch.execute('ALTER TABLE servers ADD custom_headers TEXT');
  }

  void _updateTableServerV3toV8(Batch batch) {
    batch.execute('ALTER TABLE servers ADD plex_identifier TEXT');
    batch.execute('ALTER TABLE servers ADD sort_index INTEGER');
    batch.execute('ALTER TABLE servers ADD onesignal_registered INTEGER');
    batch.execute('ALTER TABLE servers ADD custom_headers TEXT');
  }

  void _updateTableServerV4toV8(Batch batch) {
    batch.execute('ALTER TABLE servers ADD sort_index INTEGER');
    batch.execute('ALTER TABLE servers ADD onesignal_registered INTEGER');
    batch.execute('ALTER TABLE servers ADD custom_headers TEXT');
  }

  void _updateTableServerV5toV8(Batch batch) {
    batch.execute('ALTER TABLE servers ADD onesignal_registered INTEGER');
    batch.execute('ALTER TABLE servers ADD custom_headers TEXT');
  }

  void _updateTableServerV6toV8(Batch batch) {
    batch.execute('ALTER TABLE servers ADD custom_headers TEXT');
  }

  // Adds an sort index value on databases prior to V6.
  Future<void> _addInitialIndexValue(Database db, Batch batch) async {
    logging.info('DB :: Adding server index values');

    var servers = await db.query('servers');
    for (var i = 0; i <= servers.length - 1; i++) {
      batch.update(
        'servers',
        {'sort_index': i},
        where: 'id = ?',
        whereArgs: [servers[i]['id']],
      );
    }
  }

  // Update headers to the new format used by Tautulli Remote v3.
  Future<void> _refactorCustomHeaders(Database db, Batch batch) async {
    logging.info('DB :: Refactoring custom headers');

    var servers = await db.query('servers');
    for (var i = 0; i <= servers.length - 1; i++) {
      final Map<String, dynamic> currentHeaders = await db
          .query(
            'servers',
            where: 'id = ?',
            whereArgs: [servers[i]['id']],
          )
          .then(
            (value) {
              try {
                return json.decode(
                  value.first['custom_headers'] as String,
                );
              } catch (e) {
                logging.error('DB :: Error parsing headers [$e]');
                return {};
              }
            },
          );

      final List refactoredHeaders = [];
      for (String key in currentHeaders.keys) {
        refactoredHeaders.add({
          'key': key,
          'value': currentHeaders[key],
        });
      }

      batch.update(
        'servers',
        {'custom_headers': json.encode(refactoredHeaders)},
        where: 'id = ?',
        whereArgs: [servers[i]['id']],
      );
    }
  }

  Future<void> _setPushRegisteredToFalse(Database db, Batch batch) async {
    logging.info('DB :: Setting push registered to false');

    var servers = await db.query('servers');
    for (var i = 0; i <= servers.length - 1; i++) {
      batch.update(
        'servers',
        {'onesignal_registered': 0},
        where: 'id = ?',
        whereArgs: [servers[i]['id']],
      );
    }
  }

  //* Database Interactions
  Future<int> addServer(ServerModel server) async {
    final db = await database;
    if (db != null) {
      return db.transaction((txn) async {
        // Registration updates the server if getServerByTautulliId finds it, and only adds it
        // when that returns null. So a row that already has this tautulli_id is one that could
        // not be read. Left in place, it would be a second row for the same server, and the
        // Android notification code would keep using its old device token.
        await txn.delete('servers', where: 'tautulli_id = ?', whereArgs: [server.tautulliId]);
        return txn.insert('servers', server.toJson());
      });
    } else {
      throw DatabaseInitException();
    }
  }

  Future<void> deleteServer(int id) async {
    final db = await database;
    if (db == null) throw DatabaseInitException();

    final remainingIds = [
      for (final server in await getAllServers())
        if (server.id != id) server.id!,
    ];

    var batch = db.batch();
    batch.delete('servers', where: 'id = ?', whereArgs: [id]);
    _writeSortOrder(batch, remainingIds);
    await batch.commit();
  }

  Future<List<ServerModel>> getAllServers() async {
    final db = await database;
    if (db != null) {
      // Ties are broken by id: older builds could leave servers sharing a sort
      // index, and the next reorder or delete renumbers from this order.
      var result = await db.query('servers', orderBy: 'sort_index, id');

      return _parseServers(result);
    } else {
      throw DatabaseInitException();
    }
  }

  // A corrupt/legacy row (e.g. a required column persisted as NULL) must not
  // block app launch or registering that server again, so it is skipped.
  List<ServerModel> _parseServers(List<Map<String, Object?>> rows) {
    final servers = <ServerModel>[];
    for (final row in rows) {
      try {
        servers.add(ServerModel.fromJson(row));
      } catch (e) {
        if (_loggedRowIds.add(row['id'])) logging.error('Database :: Skipping unparseable server row [$e]');
      }
    }
    return servers;
  }

  Future<ServerModel?> getServerByTautulliId(String tautulliId) async {
    final db = await database;
    if (db != null) {
      var result = await db.query(
        'servers',
        where: 'tautulli_id = ?',
        whereArgs: [tautulliId],
      );

      return _parseServers(result).firstOrNull;
    } else {
      throw DatabaseInitException();
    }
  }

  Future<int> updateConnectionInfo({
    required int id,
    required ConnectionAddressModel connectionAddress,
  }) async {
    final db = await database;
    if (db != null) {
      final Map<String, String?> connectionAddressMap = {};

      if (connectionAddress.primary) {
        connectionAddressMap['primary_connection_address'] = connectionAddress.address;
        connectionAddressMap['primary_connection_protocol'] = connectionAddress.protocol?.toShortString();
        connectionAddressMap['primary_connection_domain'] = connectionAddress.domain;
        connectionAddressMap['primary_connection_path'] = connectionAddress.path;
      } else {
        connectionAddressMap['secondary_connection_address'] = connectionAddress.address;
        connectionAddressMap['secondary_connection_protocol'] = connectionAddress.protocol?.toShortString();
        connectionAddressMap['secondary_connection_domain'] = connectionAddress.domain;
        connectionAddressMap['secondary_connection_path'] = connectionAddress.path;
      }

      var result = await db.update(
        'servers',
        connectionAddressMap,
        where: 'id = ?',
        whereArgs: [id],
      );

      return result;
    } else {
      throw DatabaseInitException();
    }
  }

  Future<int> updateCustomHeaders({
    required String tautulliId,
    required List<CustomHeaderModel> headers,
  }) async {
    final db = await database;
    if (db != null) {
      final jsonMappedHeaders = headers
          .map(
            (header) => header.toJson(),
          )
          .toList();

      var result = await db.update(
        'servers',
        {'custom_headers': jsonEncode(jsonMappedHeaders)},
        where: 'tautulli_id = ?',
        whereArgs: [tautulliId],
      );

      return result;
    } else {
      throw DatabaseInitException();
    }
  }

  Future<int> updatePlexAndTautulliInfo(ServerModel server) async {
    final db = await database;
    if (db != null) {
      var result = await db.update(
        'servers',
        {
          'plex_name': server.plexName,
          'plex_identifier': server.plexIdentifier,
          'plex_pass': Cast.castToInt(server.plexPass),
          'date_format': server.dateFormat,
          'time_format': server.timeFormat,
        },
        where: 'tautulli_id = ?',
        whereArgs: [server.tautulliId],
      );

      return result;
    } else {
      throw DatabaseInitException();
    }
  }

  Future<int> updatePrimaryActive({
    required String tautulliId,
    required bool primaryActive,
  }) async {
    final db = await database;
    if (db != null) {
      var result = await db.update(
        'servers',
        {'primary_active': Cast.castToInt(primaryActive)},
        where: 'tautulli_id = ?',
        whereArgs: [tautulliId],
      );

      return result;
    } else {
      throw DatabaseInitException();
    }
  }

  Future<int> updatePushRegistered({
    required String tautulliId,
    required bool pushRegistered,
  }) async {
    final db = await database;
    if (db != null) {
      var result = await db.update(
        'servers',
        {'onesignal_registered': Cast.castToInt(pushRegistered)},
        where: 'tautulli_id = ?',
        whereArgs: [tautulliId],
      );

      return result;
    } else {
      throw DatabaseInitException();
    }
  }

  Future<int> updateServer(ServerModel server) async {
    final db = await database;
    if (db != null) {
      var result = await db.update(
        'servers',
        server.toJson(),
        where: 'id = ?',
        whereArgs: [server.id],
      );

      return result;
    } else {
      throw DatabaseInitException();
    }
  }

  /// Moves the server with [serverId] to [newIndex], its position once it has
  /// been taken out of the list.
  Future<void> updateServerSort({
    required int serverId,
    required int newIndex,
  }) async {
    final db = await database;
    if (db != null) {
      final serverIds = [for (final server in await getAllServers()) server.id!]
        ..remove(serverId)
        ..insert(newIndex, serverId);

      var batch = db.batch();
      _writeSortOrder(batch, serverIds);
      await batch.commit();
    } else {
      throw DatabaseInitException();
    }
  }

  // Stores each server's position in [serverIds] as its sort index. Keyed by id:
  // shifting indices with `WHERE sort_index = ?` caught rows an earlier update in
  // the same batch had already moved, and merged them onto one index.
  void _writeSortOrder(Batch batch, List<int> serverIds) {
    for (var i = 0; i < serverIds.length; i++) {
      batch.update(
        'servers',
        {'sort_index': i},
        where: 'id = ?',
        whereArgs: [serverIds[i]],
      );
    }
  }
}
