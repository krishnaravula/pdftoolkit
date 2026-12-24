import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqlite3/sqlite3.dart' as sqlite3;

import '../../../services/storage/secure_data_store.dart';
import 'tables/recent_files.dart';

part 'app_database.g.dart';

@DriftDatabase(tables: [RecentFiles])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  AppDatabase.forTesting(super.executor);

  @override
  int get schemaVersion => 4;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (migrator) async {
      await migrator.createAll();
    },
    onUpgrade: (migrator, from, to) async {
      if (from < 3) {
        await migrator.addColumn(recentFiles, recentFiles.exportedUri);
        await migrator.addColumn(recentFiles, recentFiles.pinned);
      }
      if (from < 4) {
        await customStatement(
          'CREATE INDEX IF NOT EXISTS recent_files_created_at '
          'ON recent_files (created_at)',
        );
      }
    },
  );

  Future<List<RecentFile>> getAllRecentFiles() {
    return (select(
      recentFiles,
    )..orderBy([(t) => OrderingTerm.desc(t.createdAt)])).get();
  }

  Stream<List<RecentFile>> watchRecentFiles() {
    return (select(
      recentFiles,
    )..orderBy([(t) => OrderingTerm.desc(t.createdAt)])).watch();
  }

  Future<void> insertRecentFile(RecentFilesCompanion entry) {
    return into(recentFiles).insertOnConflictUpdate(entry);
  }

  Future<void> deleteRecentFile(String id) {
    return (delete(recentFiles)..where((t) => t.id.equals(id))).go();
  }

  Future<RecentFile?> getRecentFile(String id) {
    return (select(
      recentFiles,
    )..where((t) => t.id.equals(id))).getSingleOrNull();
  }
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dir = await getApplicationDocumentsDirectory();
    final file = File(p.join(dir.path, 'pdf_toolkit.db'));
    final key = await SecureKeyStore().getOrCreate('pdf_toolkit.database_key');
    await _encryptLegacyDatabaseIfNeeded(file, key);
    return NativeDatabase.createInBackground(
      file,
      setup: (database) => _configureEncryptedDatabase(database, key),
    );
  });
}

void _configureEncryptedDatabase(sqlite3.Database database, List<int> key) {
  final passphrase = _sqlQuote(
    key.map((byte) => byte.toRadixString(16).padLeft(2, '0')).join(),
  );
  database.execute("PRAGMA cipher = 'sqlcipher';");
  database.execute('PRAGMA legacy = 4;');
  database.execute("PRAGMA key = '$passphrase';");
}

Future<void> _encryptLegacyDatabaseIfNeeded(File file, List<int> key) async {
  if (!await file.exists() || await file.length() == 0) return;

  if (_canOpenEncryptedDatabase(file, key)) return;

  final backup = File('${file.path}.migration-backup');
  await file.copy(backup.path);
  try {
    final database = sqlite3.sqlite3.open(file.path);
    try {
      final passphrase = _sqlQuote(
        key.map((byte) => byte.toRadixString(16).padLeft(2, '0')).join(),
      );
      database.execute("PRAGMA cipher = 'sqlcipher';");
      database.execute('PRAGMA legacy = 4;');
      database.execute("PRAGMA rekey = '$passphrase';");
      database.select('SELECT count(*) FROM sqlite_master');
    } finally {
      database.close();
    }

    if (!_canOpenEncryptedDatabase(file, key)) {
      throw StateError('Encrypted database verification failed.');
    }
    await backup.delete();
  } catch (_) {
    if (await backup.exists()) {
      await backup.copy(file.path);
      await backup.delete();
    }
    rethrow;
  }
}

bool _canOpenEncryptedDatabase(File file, List<int> key) {
  try {
    final database = sqlite3.sqlite3.open(file.path);
    try {
      _configureEncryptedDatabase(database, key);
      database.select('SELECT count(*) FROM sqlite_master');
      return true;
    } finally {
      database.close();
    }
  } catch (_) {
    return false;
  }
}

String _sqlQuote(String value) => value.replaceAll("'", "''");
