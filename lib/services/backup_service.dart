import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqlite3/sqlite3.dart' as sq;

import '../core/failure.dart';
import '../core/result.dart';
import '../data/database.dart';

/// Mã lỗi ổn định cho luồng sao lưu / khôi phục để UI chọn thông báo đã dịch.
abstract final class BackupErrors {
  static const invalidFile = 'backup_invalid_file';
  static const newerSchema = 'backup_newer_schema';
}

/// Thông tin tóm tắt đọc từ bản sao lưu hợp lệ trước khi người dùng xác nhận ghi đè.
final class BackupSummary {
  const BackupSummary({required this.walletCount, required this.transactionCount});

  final int walletCount;
  final int transactionCount;
}

/// Sao lưu / khôi phục DB ra file.
abstract interface class BackupService {
  Future<Result<File>> exportBackup();
  Future<Result<BackupSummary>> inspectBackup(File file);
  Future<Result<void>> restoreFrom(File file);
}

final class FileBackupService implements BackupService {
  FileBackupService(this._db, {Future<Directory> Function()? documentsDirectory})
    : _documentsDirectory = documentsDirectory ?? getApplicationDocumentsDirectory;

  final AppDatabase _db;
  final Future<Directory> Function() _documentsDirectory;

  static const _sqliteMagic = 'SQLite format 3\x00';
  static const _deleteOrder = ['transactions', 'categories', 'wallets'];
  static const _insertOrder = ['wallets', 'categories', 'transactions'];
  static const _requiredColumns = <String, Set<String>>{
    'wallets': {'id', 'name', 'type'},
    'categories': {'id', 'name', 'type'},
    'transactions': {'id', 'wallet_id', 'type', 'amount', 'occurred_at'},
  };

  @override
  Future<Result<File>> exportBackup() => guardAsync(() async {
    final dir = await _documentsDirectory();
    final stamp = _db.clock.now().millisecondsSinceEpoch;
    final out = File(p.join(dir.path, 'vi_xanh_backup_$stamp.sqlite'));
    await _db.customStatement('VACUUM INTO ?', [out.path]);
    await _deleteOlderBackups(dir, keep: out);
    return out;
  }, onError: (e) => DatabaseFailure('Không thể sao lưu', cause: e));

  /// Bản sao lưu đã được chia sẻ ra ngoài; giữ trong máy mỗi bản mới nhất để không tốn dung
  /// lượng. Xóa lỗi (file đang mở...) thì bỏ qua: bản mới đã tạo xong.
  static Future<void> _deleteOlderBackups(Directory dir, {required File keep}) async {
    await for (final entity in dir.list()) {
      final name = p.basename(entity.path);
      if (entity is! File || entity.path == keep.path) continue;
      if (!name.startsWith('vi_xanh_backup_') || !name.endsWith('.sqlite')) continue;
      try {
        await entity.delete();
      } on FileSystemException {
        // Không xóa được bản cũ không làm hỏng bản sao lưu vừa tạo.
      }
    }
  }

  @override
  Future<Result<BackupSummary>> inspectBackup(File file) async => _validateBackupFile(file);

  @override
  Future<Result<void>> restoreFrom(File file) async {
    final check = await _validateBackupFile(file);
    if (check case Err(:final failure)) return Err(failure);

    Directory? stagingDir;
    var attached = false;
    try {
      // Sao chép sang thư mục tạm cục bộ để tránh vấn đề quyền/đường dẫn với ATTACH.
      stagingDir = await Directory.systemTemp.createTemp('vi_xanh_restore_');
      final staged = File(p.join(stagingDir.path, 'source.sqlite'));
      await file.copy(staged.path);

      // Đảm bảo DB chính đã khởi tạo schema/setup xong trước khi ATTACH.
      await _db.customSelect('SELECT 1').get();

      await _db.customStatement('ATTACH DATABASE ? AS backup_src', [staged.path]);
      attached = true;

      final mainColsByTable = <String, List<String>>{};
      final srcColsByTable = <String, Set<String>>{};
      for (final table in _insertOrder) {
        final mainRows = await _db.customSelect('PRAGMA main.table_info("$table")').get();
        final srcRows = await _db.customSelect('PRAGMA backup_src.table_info("$table")').get();
        mainColsByTable[table] = [for (final r in mainRows) r.read<String>('name')];
        srcColsByTable[table] = {for (final r in srcRows) r.read<String>('name')};
      }

      await _db.transaction(() async {
        for (final table in _deleteOrder) {
          await _db.customStatement('DELETE FROM main."$table"');
        }
        for (final table in _insertOrder) {
          final srcCols = srcColsByTable[table]!;
          final common = [
            for (final col in mainColsByTable[table]!)
              if (srcCols.contains(col)) '"$col"',
          ];
          if (common.isEmpty) {
            throw const _InvalidBackupException(
              'Tệp sao lưu không có cột tương thích',
              BackupErrors.invalidFile,
            );
          }
          final colList = common.join(', ');
          await _db.customStatement(
            'INSERT INTO main."$table" ($colList) SELECT $colList FROM backup_src."$table"',
          );
        }
      });

      await _db.customStatement('DETACH DATABASE backup_src');
      attached = false;

      // Thông báo cho mọi Stream/watch() của Drift cập nhật ngay dữ liệu mới.
      _db.markTablesUpdated(_db.allTables);
      return const Ok(null);
    } on _InvalidBackupException catch (e) {
      return Err(ValidationFailure(e.message, code: e.code));
    } catch (e) {
      return Err(DatabaseFailure('Không thể khôi phục dữ liệu', cause: e));
    } finally {
      if (attached) {
        try {
          await _db.customStatement('DETACH DATABASE backup_src');
        } catch (_) {
          // Bỏ qua nếu kết nối đã tự giải phóng.
        }
      }
      if (stagingDir != null) {
        try {
          await stagingDir.delete(recursive: true);
        } on FileSystemException {
          // File tạm sẽ được OS dọn sau.
        }
      }
    }
  }

  Future<Result<BackupSummary>> _validateBackupFile(File file) async {
    try {
      if (!file.existsSync() || file.lengthSync() < 100) {
        return const Err(
          ValidationFailure('Tệp sao lưu không tồn tại hoặc rỗng', code: BackupErrors.invalidFile),
        );
      }

      // Kiểm tra 16 byte header chuẩn của SQLite 3 trước khi mở.
      final raf = await file.open();
      final header = await raf.read(16);
      await raf.close();
      if (header.length < 16 || ascii.decode(header, allowInvalid: true) != _sqliteMagic) {
        return const Err(
          ValidationFailure('Tệp không đúng định dạng SQLite', code: BackupErrors.invalidFile),
        );
      }

      final src = sq.sqlite3.open(file.path, mode: sq.OpenMode.readOnly);
      try {
        final integrity = src.select('PRAGMA quick_check');
        if (integrity.isEmpty || integrity.first.columnAt(0)?.toString().toLowerCase() != 'ok') {
          return const Err(
            ValidationFailure('Tệp sao lưu bị hỏng', code: BackupErrors.invalidFile),
          );
        }

        final versionRows = src.select('PRAGMA user_version');
        final version = versionRows.isEmpty ? 0 : (versionRows.first.columnAt(0) as int? ?? 0);
        if (version <= 0) {
          return const Err(
            ValidationFailure(
              'Tệp sao lưu không phải dữ liệu Ví Xanh',
              code: BackupErrors.invalidFile,
            ),
          );
        }
        if (version > _db.schemaVersion) {
          return const Err(
            ValidationFailure(
              'Bản sao lưu được tạo từ phiên bản Ví Xanh mới hơn',
              code: BackupErrors.newerSchema,
            ),
          );
        }

        final tables = {
          for (final row in src.select("SELECT name FROM sqlite_master WHERE type = 'table'"))
            row.columnAt(0)?.toString() ?? '',
        };
        for (final entry in _requiredColumns.entries) {
          if (!tables.contains(entry.key)) {
            return Err(
              ValidationFailure(
                'Thiếu bảng ${entry.key} trong tệp sao lưu',
                code: BackupErrors.invalidFile,
              ),
            );
          }
          final cols = {
            for (final row in src.select('PRAGMA table_info("${entry.key}")'))
              row['name']?.toString() ?? '',
          };
          if (!cols.containsAll(entry.value)) {
            return Err(
              ValidationFailure(
                'Cấu trúc bảng ${entry.key} không khớp',
                code: BackupErrors.invalidFile,
              ),
            );
          }
        }

        final walletCount =
            (src.select('SELECT COUNT(*) FROM wallets WHERE deleted_at IS NULL').first.columnAt(0)
                as int?) ??
            0;
        final transactionCount =
            (src
                    .select('SELECT COUNT(*) FROM transactions WHERE deleted_at IS NULL')
                    .first
                    .columnAt(0)
                as int?) ??
            0;
        return Ok(BackupSummary(walletCount: walletCount, transactionCount: transactionCount));
      } finally {
        src.dispose();
      }
    } catch (e) {
      return Err(
        ValidationFailure('Không thể đọc tệp sao lưu', cause: e, code: BackupErrors.invalidFile),
      );
    }
  }
}

final class _InvalidBackupException implements Exception {
  const _InvalidBackupException(this.message, this.code);
  final String message;
  final String code;
}

final backupServiceProvider = Provider<BackupService>(
  (ref) => throw UnimplementedError('override trong bootstrap()'),
);
