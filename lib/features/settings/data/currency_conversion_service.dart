import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/amount_parser.dart';
import '../../../core/currency.dart';
import '../../../core/failure.dart';
import '../../../core/result.dart';
import '../../../data/database.dart';
import '../../wallets/data/wallet_repository.dart';

/// Quy đổi một số tiền `minor` từ [from] sang [to] theo tỷ giá [rateFromTo]
/// (`1 <from> = rateFromTo <to>` theo đơn vị chính).
///
/// - Khi [requirePositive] = `true` (dùng cho `transactions.amount`, có `CHECK (amount > 0)`):
///   clamp kết quả vào `[1, maxAmount]`.
/// - Khi [requirePositive] = `false` (dùng cho `wallets.initial_balance`, có thể âm hoặc 0):
///   clamp vào `[-maxAbsInitialBalance, maxAbsInitialBalance]`.
int convertMinorAmount({
  required int minor,
  required CurrencyInfo from,
  required CurrencyInfo to,
  required double rateFromTo,
  bool requirePositive = false,
}) {
  final raw = (minor * to.minorFactor * rateFromTo / from.minorFactor).round();
  if (requirePositive) {
    if (raw < 1) return 1;
    if (raw > maxAmount) return maxAmount;
    return raw;
  }
  const limit = WalletRepository.maxAbsInitialBalance;
  if (raw < -limit) return -limit;
  if (raw > limit) return limit;
  return raw;
}

/// Quy đổi nguyên tử toàn bộ số dư ví và giao dịch khi người dùng đổi đơn vị tiền tệ.
final class CurrencyConversionService {
  CurrencyConversionService(this._db);

  final AppDatabase _db;

  /// `true` khi DB có ít nhất 1 giao dịch chưa xóa hoặc 1 ví chưa xóa có số dư ban đầu ≠ 0.
  Future<bool> hasDataToConvert() async {
    final txnRow = await _db
        .customSelect('SELECT 1 FROM transactions WHERE deleted_at IS NULL LIMIT 1')
        .getSingleOrNull();
    if (txnRow != null) return true;
    final walletRow = await _db
        .customSelect(
          'SELECT 1 FROM wallets WHERE deleted_at IS NULL AND initial_balance <> 0 LIMIT 1',
        )
        .getSingleOrNull();
    return walletRow != null;
  }

  /// Quy đổi toàn bộ `wallets.initial_balance`, `wallets.currency` và `transactions.amount`
  /// trong một SQLite transaction nguyên tử, sau đó thông báo Drift streams cập nhật ngay.
  Future<Result<void>> convertAll({
    required CurrencyInfo from,
    required CurrencyInfo to,
    required double rateFromTo,
  }) async {
    if (!rateFromTo.isFinite || rateFromTo <= 0) {
      return const Err(ValidationFailure('Tỷ giá quy đổi không hợp lệ'));
    }
    return guardAsync(() async {
      await _db.transaction(() async {
        final wallets = await _db.select(_db.wallets).get();
        for (final w in wallets) {
          final nextBalance = convertMinorAmount(
            minor: w.initialBalance,
            from: from,
            to: to,
            rateFromTo: rateFromTo,
          );
          await (_db.update(_db.wallets)..where((t) => t.id.equalsValue(w.id))).write(
            WalletsCompanion(
              initialBalance: Value(nextBalance),
              currency: Value(to.code),
            ),
          );
        }

        final txns = await _db.select(_db.transactions).get();
        for (final tx in txns) {
          final nextAmount = convertMinorAmount(
            minor: tx.amount,
            from: from,
            to: to,
            rateFromTo: rateFromTo,
            requirePositive: true,
          );
          await (_db.update(_db.transactions)..where((t) => t.id.equalsValue(tx.id))).write(
            TransactionsCompanion(amount: Value(nextAmount)),
          );
        }
      });
      _db.markTablesUpdated({_db.wallets, _db.transactions});
    }, onError: (e) => DatabaseFailure('Không thể quy đổi dữ liệu tiền tệ', cause: e));
  }

  /// Chỉ cập nhật mã tiền tệ trên bảng `wallets` mà không đổi con số (khi chọn "Chỉ đổi ký hiệu"
  /// hoặc khi DB chưa có dữ liệu).
  Future<Result<void>> updateWalletCurrenciesOnly(String currencyCode) => guardAsync(() async {
    await _db.update(_db.wallets).write(WalletsCompanion(currency: Value(currencyCode)));
    _db.markTablesUpdated({_db.wallets});
  }, onError: (e) => DatabaseFailure('Không thể cập nhật đơn vị tiền tệ ví', cause: e));
}

final currencyConversionServiceProvider = Provider<CurrencyConversionService>(
  (ref) => CurrencyConversionService(ref.watch(appDatabaseProvider)),
);
