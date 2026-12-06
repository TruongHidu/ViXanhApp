import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/clock.dart';
import '../../../core/core_providers.dart';
import '../../../core/currency.dart';
import '../../../core/result.dart';
import '../../../services/exchange_rate_service.dart';
import '../../../services/key_value_store.dart';

/// Lưu cache bảng tỷ giá gần nhất trong [KeyValueStore] để sử dụng khi offline.
final class ExchangeRateStore {
  ExchangeRateStore(this._store);

  static const kExchangeRatesJson = 'exchange_rates_json';
  static const kExchangeRatesUpdatedAt = 'exchange_rates_updated_at';

  /// Các key cần có trong allowList của shared_preferences.
  static const keys = {kExchangeRatesJson, kExchangeRatesUpdatedAt};

  final KeyValueStore _store;

  /// Đọc tỷ giá đã cache; nếu chưa có hoặc JSON hỏng → trả bảng mặc định [kBundledRatesPerUsd].
  ExchangeRates read() {
    final raw = _store.getString(kExchangeRatesJson);
    if (raw == null || raw.isEmpty) return ExchangeRates.bundled();
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) return ExchangeRates.bundled();
      final parsed = <String, double>{};
      for (final c in CurrencyInfo.all) {
        final v = decoded[c.code];
        if (v is! num) return ExchangeRates.bundled();
        final d = v.toDouble();
        if (!d.isFinite || d <= 0) return ExchangeRates.bundled();
        parsed[c.code] = d;
      }
      final ms = _store.getInt(kExchangeRatesUpdatedAt);
      final updatedAt = ms == null ? null : DateTime.fromMillisecondsSinceEpoch(ms, isUtc: true);
      return ExchangeRates(
        ratesPerUsd: Map.unmodifiable(parsed),
        updatedAt: updatedAt,
        source: ExchangeRateSource.cached,
      );
    } on FormatException {
      return ExchangeRates.bundled();
    }
  }

  /// Lưu tỷ giá mới để dùng offline; lỗi ghi được bỏ qua an toàn không làm hỏng luồng chính.
  Future<void> write(Map<String, double> rates, DateTime updatedAtUtc) async {
    try {
      await _store.setString(kExchangeRatesJson, jsonEncode(rates));
      await _store.setInt(kExchangeRatesUpdatedAt, updatedAtUtc.toUtc().millisecondsSinceEpoch);
    } on Exception {
      return;
    }
  }
}

/// Điều phối tỷ giá theo nguyên tắc offline-first:
/// đọc ngay bản cache/mặc định, gọi API cập nhật khi có mạng và tự lưu lại dùng cho lần sau.
final class ExchangeRateRepository {
  ExchangeRateRepository(this._service, this._store, this._clock);

  final ExchangeRateService _service;
  final ExchangeRateStore _store;
  final Clock _clock;

  /// Đọc đồng bộ bảng tỷ giá hiện có (cached hoặc bundled) — không chặn UI.
  ExchangeRates current() => _store.read();

  /// Gọi API lấy tỷ giá mới nhất; thành công → lưu cache & trả `live`; thất bại → trả `current()`.
  Future<ExchangeRates> refresh() async {
    final result = await _service.fetchLatestPerUsd();
    switch (result) {
      case Ok(:final value):
        final now = _clock.now().toUtc();
        await _store.write(value, now);
        return ExchangeRates(
          ratesPerUsd: value,
          updatedAt: now,
          source: ExchangeRateSource.live,
        );
      case Err():
        return current();
    }
  }
}

final exchangeRateStoreProvider = Provider<ExchangeRateStore>(
  (ref) => ExchangeRateStore(ref.watch(keyValueStoreProvider)),
);

final exchangeRateRepositoryProvider = Provider<ExchangeRateRepository>(
  (ref) => ExchangeRateRepository(
    ref.watch(exchangeRateServiceProvider),
    ref.watch(exchangeRateStoreProvider),
    ref.watch(clockProvider),
  ),
);
