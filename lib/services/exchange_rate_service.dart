import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/currency.dart';
import '../core/failure.dart';
import '../core/result.dart';

/// Nguồn gốc của bảng tỷ giá hiện đang dùng.
enum ExchangeRateSource { live, cached, bundled }

/// Bảng tỷ giá tham khảo đóng gói sẵn (mốc `1 USD = X <currency>`), dùng làm fallback cuối cùng
/// khi thiết bị chưa từng tải tỷ giá online lần nào.
const Map<String, double> kBundledRatesPerUsd = {
  'USD': 1.0,
  'VND': 25400.0,
  'EUR': 0.92,
  'GBP': 0.79,
  'JPY': 150.0,
  'KRW': 1380.0,
  'SGD': 1.34,
  'AUD': 1.53,
};

/// Tập tỷ giá bất biến theo mốc USD kèm thời điểm cập nhật và nguồn gốc.
@immutable
final class ExchangeRates {
  const ExchangeRates({
    required this.ratesPerUsd,
    required this.source,
    this.updatedAt,
  });

  factory ExchangeRates.bundled() => const ExchangeRates(
    ratesPerUsd: kBundledRatesPerUsd,
    source: ExchangeRateSource.bundled,
  );

  /// 1 USD = ratesPerUsd[code] đơn vị chính của `code`.
  final Map<String, double> ratesPerUsd;

  /// Thời điểm cập nhật (UTC) từ [Clock]; `null` nếu là bảng mặc định.
  final DateTime? updatedAt;
  final ExchangeRateSource source;

  /// Tỷ giá chéo: `1 <fromCode> = X <toCode>`.
  double rateBetween(String fromCode, String toCode) {
    if (fromCode == toCode) return 1.0;
    final fromRate = ratesPerUsd[fromCode] ?? kBundledRatesPerUsd[fromCode] ?? 1.0;
    final toRate = ratesPerUsd[toCode] ?? kBundledRatesPerUsd[toCode] ?? 1.0;
    return toRate / fromRate;
  }
}

/// Lấy bảng tỷ giá mới nhất từ mạng (mốc USD).
abstract interface class ExchangeRateService {
  Future<Result<Map<String, double>>> fetchLatestPerUsd();
}

/// Gọi API mở miễn phí (`open.er-api.com`, không cần API key) bằng `dart:io` `HttpClient`.
final class HttpExchangeRateService implements ExchangeRateService {
  const HttpExchangeRateService({this.timeout = const Duration(seconds: 4)});

  static final _endpoint = Uri.parse('https://open.er-api.com/v6/latest/USD');

  final Duration timeout;

  @override
  Future<Result<Map<String, double>>> fetchLatestPerUsd() async {
    final client = HttpClient()..connectionTimeout = timeout;
    try {
      final request = await client.getUrl(_endpoint).timeout(timeout);
      request.headers.set(HttpHeaders.acceptHeader, 'application/json');
      final response = await request.close().timeout(timeout);
      if (response.statusCode != HttpStatus.ok) {
        return Err(NetworkFailure('API tỷ giá trả về mã ${response.statusCode}'));
      }
      final body = await response.transform(utf8.decoder).join().timeout(timeout);
      final decoded = jsonDecode(body);
      if (decoded is! Map<String, dynamic> || decoded['result'] != 'success') {
        return const Err(NetworkFailure('Dữ liệu tỷ giá không hợp lệ'));
      }
      final rawRates = decoded['rates'];
      if (rawRates is! Map<String, dynamic>) {
        return const Err(NetworkFailure('Thiếu bảng rates trong phản hồi'));
      }

      final parsed = <String, double>{};
      for (final currency in CurrencyInfo.all) {
        final raw = rawRates[currency.code];
        if (raw is! num) {
          return Err(NetworkFailure('Thiếu tỷ giá cho ${currency.code}'));
        }
        final value = raw.toDouble();
        if (!value.isFinite || value <= 0) {
          return Err(NetworkFailure('Tỷ giá không hợp lệ cho ${currency.code}'));
        }
        parsed[currency.code] = value;
      }
      return Ok(Map.unmodifiable(parsed));
    } catch (e) {
      return Err(NetworkFailure('Không thể tải tỷ giá mới nhất', cause: e));
    } finally {
      client.close(force: true);
    }
  }
}

final exchangeRateServiceProvider = Provider<ExchangeRateService>(
  (ref) => throw UnimplementedError('override trong bootstrap()'),
);
