import 'dart:io';

import 'package:flutter/services.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart' as sqflite;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// Manages copying and opening the bundled read-only SQLite database across
/// mobile (Android/iOS) and desktop (Windows/Linux/macOS) platforms.
class SqliteDatabaseHelper {
  SqliteDatabaseHelper({this.explicitDatabasePath});

  static const String assetPath = 'assets/data/kelime_oyunu.sqlite';
  static const String databaseFileName = 'kelime_oyunu.sqlite';

  /// Optional explicit file path (used by tests to point directly at the asset).
  final String? explicitDatabasePath;

  static bool _ffiInitialized = false;
  sqflite.Database? _database;

  Future<sqflite.Database> get database async {
    final existing = _database;
    if (existing != null && existing.isOpen) {
      return existing;
    }

    _ensurePlatformFactory();

    final dbPath = explicitDatabasePath ?? await _prepareBundledDatabase();
    final db = await sqflite.databaseFactory.openDatabase(
      dbPath,
      options: sqflite.OpenDatabaseOptions(
        readOnly: false,
        singleInstance: explicitDatabasePath == null,
      ),
    );
    _database = db;
    return db;
  }

  void _ensurePlatformFactory() {
    if (_ffiInitialized) return;
    if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
      sqfliteFfiInit();
      sqflite.databaseFactory = databaseFactoryFfi;
    }
    _ffiInitialized = true;
  }

  Future<String> _prepareBundledDatabase() async {
    final supportDir = await getApplicationSupportDirectory();
    final targetPath = p.join(supportDir.path, databaseFileName);
    final targetFile = File(targetPath);

    final byteData = await rootBundle.load(assetPath);
    final assetBytes = byteData.buffer.asUint8List(
      byteData.offsetInBytes,
      byteData.lengthInBytes,
    );

    final needsCopy =
        !await targetFile.exists() ||
        await targetFile.length() != assetBytes.length;

    if (needsCopy) {
      await targetFile.parent.create(recursive: true);
      await targetFile.writeAsBytes(assetBytes, flush: true);
    }

    return targetPath;
  }

  Future<void> close() async {
    final db = _database;
    _database = null;
    if (db != null && db.isOpen) {
      await db.close();
    }
  }
}
