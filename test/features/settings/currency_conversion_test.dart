import 'package:flutter_test/flutter_test.dart';
import 'package:vi_xanh_app/core/clock.dart';
import 'package:vi_xanh_app/core/currency.dart';
import 'package:vi_xanh_app/core/enums.dart';
import 'package:vi_xanh_app/core/failure.dart';
import 'package:vi_xanh_app/core/ids.dart';
import 'package:vi_xanh_app/core/result.dart';
import 'package:vi_xanh_app/data/database.dart';
import 'package:vi_xanh_app/features/settings/data/currency_conversion_service.dart';
import 'package:vi_xanh_app/features/settings/data/exchange_rate_store.dart';
import 'package:vi_xanh_app/features/transactions/data/transaction_repository.dart';
import 'package:vi_xanh_app/features/transactions/domain/transaction_draft.dart';
import 'package:vi_xanh_app/features/wallets/data/wallet_repository.dart';
import 'package:vi_xanh_app/services/exchange_rate_service.dart';

import '../../fakes/fakes.dart';
import '../../helpers.dart';

void main() {
  final now = DateTime.utc(2026, 12, 5, 10, 0);

  group('ExchangeRateRepository (online + offline cache)', () {
    test(
      'online → cập nhật tỷ giá mới và lưu cache kèm updatedAt; offline → dùng lại cache',
      () async {
        final kv = FakeKeyValueStore();
        final store = ExchangeRateStore(kv);
        final liveRates = {...kBundledRatesPerUsd, 'VND': 25000.0};
        final api = FakeExchangeRateService(result: Ok(liveRates));
        final repo = ExchangeRateRepository(api, store, FixedClock(now));

        // Chưa từng tải → bundled.
        expect(repo.current().source, ExchangeRateSource.bundled);
        expect(repo.current().updatedAt, isNull);

        // Có mạng → tải mới và lưu vào KeyValueStore.
        final fresh = await repo.refresh();
        expect(fresh.source, ExchangeRateSource.live);
        expect(fresh.updatedAt, now);
        expect(fresh.rateBetween('USD', 'VND'), 25000.0);

        // Lần sau mất mạng → tự lùi về tỷ giá đã cache trước đó.
        api.result = const Err(NetworkFailure('no internet'));
        final offline = await repo.refresh();
        expect(offline.source, ExchangeRateSource.cached);
        expect(offline.updatedAt, now);
        expect(offline.rateBetween('USD', 'VND'), 25000.0);
      },
    );

    test('offline khi chưa từng tải → dùng bảng mặc định bundled', () async {
      final kv = FakeKeyValueStore();
      final repo = ExchangeRateRepository(
        FakeExchangeRateService(result: const Err(NetworkFailure('offline'))),
        ExchangeRateStore(kv),
        FixedClock(now),
      );
      final res = await repo.refresh();
      expect(res.source, ExchangeRateSource.bundled);
      expect(res.ratesPerUsd, kBundledRatesPerUsd);
    });
  });

  group('convertMinorAmount', () {
    test('quy đổi chính xác giữa VND (0 số lẻ) và USD (2 số lẻ)', () {
      // 50.000 ₫ với 1 USD = 25.000 VND → $2.00 (200 cents)
      expect(
        convertMinorAmount(
          minor: 50000,
          from: CurrencyInfo.vnd,
          to: CurrencyInfo.usd,
          rateFromTo: 1 / 25000,
          requirePositive: true,
        ),
        200,
      );

      // $2.00 (200 cents) với 1 USD = 25.000 VND → 50.000 ₫
      expect(
        convertMinorAmount(
          minor: 200,
          from: CurrencyInfo.usd,
          to: CurrencyInfo.vnd,
          rateFromTo: 25000,
          requirePositive: true,
        ),
        50000,
      );
    });

    test('clamp số tiền giao dịch rất nhỏ thành 1 để giữ CHECK (amount > 0)', () {
      expect(
        convertMinorAmount(
          minor: 100, // 100 ₫ ≈ $0.004 → làm tròn 0 → clamp lên 1 cent
          from: CurrencyInfo.vnd,
          to: CurrencyInfo.usd,
          rateFromTo: 1 / 25000,
          requirePositive: true,
        ),
        1,
      );
    });

    test('giữ đúng dấu âm cho số dư thẻ tín dụng', () {
      expect(
        convertMinorAmount(
          minor: -50000,
          from: CurrencyInfo.vnd,
          to: CurrencyInfo.usd,
          rateFromTo: 1 / 25000,
        ),
        -200,
      );
    });
  });

  group('CurrencyConversionService.convertAll', () {
    late AppDatabase db;

    setUp(() => db = inMemoryDatabase(clock: FixedClock(now)));
    tearDown(() => db.close());

    test('quy đổi nguyên tử wallets + transactions và cập nhật Drift stream', () async {
      final walletRepo = WalletRepository(db);
      final txnRepo = TransactionRepository(db);
      final conversion = CurrencyConversionService(db);

      expect(await conversion.hasDataToConvert(), isFalse);

      final cashId = (await walletRepo.create(
        name: 'Tiền mặt',
        type: WalletType.cash,
        initialBalance: 500000, // 500.000 ₫ → $20.00 (2000)
      )).valueOrNull!;
      final cardId = (await walletRepo.create(
        name: 'Thẻ tín dụng',
        type: WalletType.credit,
        initialBalance: -250000, // −250.000 ₫ → −$10.00 (-1000)
      )).valueOrNull!;
      await txnRepo.add(
        TransactionDraft(
          type: TransactionType.expense,
          amount: 50000, // 50.000 ₫ → $2.00 (200)
          walletId: cashId,
          categoryId: CategoryId(stableUuid('category:an_uong')),
          occurredAt: now,
        ),
      );

      expect(await conversion.hasDataToConvert(), isTrue);

      final balanceUpdates = <Map<WalletId, int>>[];
      final sub = walletRepo.watchBalances().listen(balanceUpdates.add);
      addTearDown(sub.cancel);
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(balanceUpdates.last[cashId], 450000);

      final result = await conversion.convertAll(
        from: CurrencyInfo.vnd,
        to: CurrencyInfo.usd,
        rateFromTo: 1 / 25000,
      );
      expect(result.isOk, isTrue);

      await Future<void>.delayed(const Duration(milliseconds: 20));
      // 2000 - 200 = 1800 ($18.00)
      expect(balanceUpdates.last[cashId], 1800);
      expect(balanceUpdates.last[cardId], -1000);

      final wallets = await db.select(db.wallets).get();
      expect(wallets.every((w) => w.currency == 'USD'), isTrue);

      final txns = await db.select(db.transactions).get();
      expect(txns.single.amount, 200);
    });

    test('từ chối tỷ giá <= 0 và giữ nguyên dữ liệu cũ', () async {
      final walletRepo = WalletRepository(db);
      await walletRepo.create(name: 'Ví', type: WalletType.cash, initialBalance: 100000);
      final conversion = CurrencyConversionService(db);

      final result = await conversion.convertAll(
        from: CurrencyInfo.vnd,
        to: CurrencyInfo.usd,
        rateFromTo: 0,
      );
      expect(result, isA<Err<void>>());
      final wallet = (await db.select(db.wallets).get()).single;
      expect(wallet.initialBalance, 100000);
      expect(wallet.currency, 'VND');
    });
  });
}
