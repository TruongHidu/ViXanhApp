import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:sqlite3/sqlite3.dart' as sq;
import 'package:vi_xanh_app/core/clock.dart';
import 'package:vi_xanh_app/core/enums.dart';
import 'package:vi_xanh_app/core/ids.dart';
import 'package:vi_xanh_app/core/result.dart';
import 'package:vi_xanh_app/data/database.dart';
import 'package:vi_xanh_app/features/transactions/data/transaction_repository.dart';
import 'package:vi_xanh_app/features/transactions/domain/transaction_draft.dart';
import 'package:vi_xanh_app/features/wallets/data/wallet_repository.dart';
import 'package:vi_xanh_app/services/backup_service.dart';

import '../helpers.dart';

void main() {
  final now = DateTime.utc(2026, 12, 3, 10, 0);
  late Directory tempDir;

  setUp(() {
    tempDir = Directory.systemTemp.createTempSync('vi_xanh_backup_test_');
  });

  tearDown(() {
    if (tempDir.existsSync()) tempDir.deleteSync(recursive: true);
  });

  Future<File> exportSampleBackup() async {
    final sourceDb = inMemoryDatabase(clock: FixedClock(now));
    try {
      final walletId = (await WalletRepository(
        sourceDb,
      ).create(name: 'Ví chính', type: WalletType.cash, initialBalance: 500000)).valueOrNull!;
      await TransactionRepository(sourceDb).add(
        TransactionDraft(
          type: TransactionType.expense,
          amount: 45000,
          walletId: walletId,
          categoryId: CategoryId(stableUuid('category:an_uong')),
          occurredAt: now,
          note: 'Phở bò',
        ),
      );

      final service = FileBackupService(sourceDb, documentsDirectory: () async => tempDir);
      final exported = await service.exportBackup();
      expect(exported.isOk, isTrue);
      return exported.valueOrNull!;
    } finally {
      await sourceDb.close();
    }
  }

  test('khôi phục thành công từ file exportBackup() và cập nhật stream watch()', () async {
    final backupFile = await exportSampleBackup();

    final targetDb = inMemoryDatabase(clock: FixedClock(now));
    addTearDown(targetDb.close);

    // Tạo dữ liệu cũ trên DB đích để kiểm tra việc ghi đè hoàn toàn.
    await WalletRepository(targetDb).create(name: 'Ví cũ tạm', type: WalletType.bank);
    final service = FileBackupService(targetDb, documentsDirectory: () async => tempDir);

    // Kiểm tra inspectBackup đọc đúng số ví & số giao dịch.
    final inspected = await service.inspectBackup(backupFile);
    expect(inspected.isOk, isTrue);
    expect(inspected.valueOrNull!.walletCount, 1);
    expect(inspected.valueOrNull!.transactionCount, 1);

    // Lắng nghe stream watch() của Drift trước khi khôi phục.
    final walletUpdates = <List<WalletRow>>[];
    final sub = targetDb.walletsDao.watchActive().listen(walletUpdates.add);
    addTearDown(sub.cancel);
    await Future<void>.delayed(const Duration(milliseconds: 20));
    expect(walletUpdates.last.map((w) => w.name), ['Ví cũ tạm']);

    // Thực hiện khôi phục.
    final restored = await service.restoreFrom(backupFile);
    expect(restored.isOk, isTrue);

    // Stream phải tự phát dữ liệu mới sau markTablesUpdated.
    await Future<void>.delayed(const Duration(milliseconds: 20));
    expect(walletUpdates.last.map((w) => w.name), ['Ví chính']);

    // Kiểm tra giao dịch và danh mục khớp dữ liệu gốc.
    final txns = await targetDb.select(targetDb.transactions).get();
    expect(txns, hasLength(1));
    expect(txns.single.amount, 45000);
    expect(txns.single.note, 'Phở bò');
    final categories = await targetDb.select(targetDb.categories).get();
    expect(categories, isNotEmpty);
  });

  test('từ chối tệp không phải SQLite và giữ nguyên dữ liệu cũ', () async {
    final targetDb = inMemoryDatabase(clock: FixedClock(now));
    addTearDown(targetDb.close);
    await WalletRepository(targetDb).create(name: 'Ví đang dùng', type: WalletType.cash);

    final junkFile = File(p.join(tempDir.path, 'not_a_db.sqlite'))
      ..writeAsStringSync('đây không phải file sqlite hợp lệ chút nào ' * 10);

    final service = FileBackupService(targetDb, documentsDirectory: () async => tempDir);
    final result = await service.restoreFrom(junkFile);

    expect(result, isA<Err<void>>());
    expect((result as Err<void>).failure.code, BackupErrors.invalidFile);

    final wallets = await targetDb.select(targetDb.wallets).get();
    expect(wallets.map((w) => w.name), ['Ví đang dùng']);
  });

  test('từ chối tệp SQLite thiếu bảng của Ví Xanh và giữ nguyên dữ liệu cũ', () async {
    final targetDb = inMemoryDatabase(clock: FixedClock(now));
    addTearDown(targetDb.close);
    await WalletRepository(targetDb).create(name: 'Ví đang dùng', type: WalletType.cash);

    final foreignFile = File(p.join(tempDir.path, 'other_app.sqlite'));
    final raw = sq.sqlite3.open(foreignFile.path);
    raw.execute('PRAGMA user_version = 1;');
    raw.execute('CREATE TABLE notes (id INTEGER PRIMARY KEY, body TEXT);');
    raw.dispose();

    final service = FileBackupService(targetDb, documentsDirectory: () async => tempDir);
    final result = await service.restoreFrom(foreignFile);

    expect(result, isA<Err<void>>());
    expect((result as Err<void>).failure.code, BackupErrors.invalidFile);

    final wallets = await targetDb.select(targetDb.wallets).get();
    expect(wallets.map((w) => w.name), ['Ví đang dùng']);
  });

  test('từ chối tệp SQLite có user_version lớn hơn schemaVersion hiện tại', () async {
    final targetDb = inMemoryDatabase(clock: FixedClock(now));
    addTearDown(targetDb.close);
    await WalletRepository(targetDb).create(name: 'Ví đang dùng', type: WalletType.cash);

    final newerFile = await exportSampleBackup();
    final raw = sq.sqlite3.open(newerFile.path);
    raw.execute('PRAGMA user_version = ${targetDb.schemaVersion + 1};');
    raw.dispose();

    final service = FileBackupService(targetDb, documentsDirectory: () async => tempDir);
    final result = await service.restoreFrom(newerFile);

    expect(result, isA<Err<void>>());
    expect((result as Err<void>).failure.code, BackupErrors.newerSchema);

    final wallets = await targetDb.select(targetDb.wallets).get();
    expect(wallets.map((w) => w.name), ['Ví đang dùng']);
  });
}
