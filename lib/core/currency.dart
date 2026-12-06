import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';

/// Siêu dữ liệu bất biến cho một loại tiền tệ hỗ trợ trong app.
@immutable
final class CurrencyInfo {
  const CurrencyInfo({
    required this.code,
    required this.symbol,
    required this.displayName,
    required this.decimalDigits,
    required this.symbolBefore,
    required this.numberLocale,
    required this.quickAmounts,
  });

  /// Mã ISO 4217 ("VND", "USD", ...).
  final String code;

  /// Ký hiệu hiển thị ("₫", "$", ...).
  final String symbol;

  /// Tên quốc tế ngắn gọn dùng trong danh sách chọn.
  final String displayName;

  /// Số chữ số thập phân (0 với VND/JPY/KRW, 2 với USD/EUR/GBP/SGD/AUD).
  final int decimalDigits;

  /// `true`: "$12.50"; `false`: "50.000 ₫".
  final bool symbolBefore;

  /// Locale dùng để phân cách hàng nghìn / thập phân.
  final String numberLocale;

  /// 5 mức gợi ý nhập nhanh (theo đơn vị `minor`).
  final List<int> quickAmounts;

  bool get hasDecimals => decimalDigits > 0;

  /// Hệ số quy đổi từ đơn vị chính sang `minor` (1 với 0 số lẻ, 100 với 2 số lẻ).
  int get minorFactor {
    var factor = 1;
    for (var i = 0; i < decimalDigits; i++) {
      factor *= 10;
    }
    return factor;
  }

  /// Dấu phân cách hàng nghìn theo [numberLocale].
  String get thousandsSeparator => numberLocale == 'vi_VN' || numberLocale == 'de_DE' ? '.' : ',';

  /// Dấu thập phân theo [numberLocale].
  String get decimalSeparator => numberLocale == 'vi_VN' || numberLocale == 'de_DE' ? ',' : '.';

  /// Định dạng phần số (không kèm ký hiệu tiền), dùng số nguyên hoàn toàn để tránh sai số double.
  String formatRaw(int minor, {bool includeSign = true}) {
    final negative = minor < 0;
    final absMinor = minor.abs();
    final factor = minorFactor;
    final whole = absMinor ~/ factor;
    final wholeText = NumberFormat.decimalPattern(numberLocale).format(whole);
    final body = decimalDigits == 0
        ? wholeText
        : '$wholeText$decimalSeparator${(absMinor % factor).toString().padLeft(decimalDigits, '0')}';
    return includeSign && negative ? '$minusSign$body' : body;
  }

  /// Định dạng số tiền đầy đủ kèm ký hiệu tiền tệ.
  /// - VND: "1.250.000\u00A0₫", số âm "−5.000\u00A0₫"
  /// - USD: "$12.50", số âm "−$12.50"
  /// - EUR: "12,50\u00A0€"
  String formatMinor(int minor) {
    final negative = minor < 0;
    final raw = formatRaw(minor, includeSign: false);
    final withSymbol = symbolBefore ? '$symbol$raw' : '$raw\u00A0$symbol';
    return negative ? '$minusSign$withSymbol' : withSymbol;
  }

  /// Nhãn ngắn gọn cho chip gợi ý số tiền nhanh ("20k", "$5", "¥1k", "€20"...).
  String quickChipLabel(int minor) {
    if (decimalDigits > 0) {
      final whole = minor ~/ minorFactor;
      return symbolBefore ? '$symbol$whole' : '$whole$symbol';
    }
    if (code == 'VND') return '${minor ~/ 1000}k';
    if (minor >= 1000 && minor % 1000 == 0) {
      return symbolBefore ? '$symbol${minor ~/ 1000}k' : '${minor ~/ 1000}k$symbol';
    }
    return symbolBefore ? '$symbol$minor' : '$minor$symbol';
  }

  /// Dấu trừ toán học (U+2212), không phải gạch nối.
  static const minusSign = '−';

  static const vnd = CurrencyInfo(
    code: 'VND',
    symbol: '₫',
    displayName: 'Vietnamese Dong',
    decimalDigits: 0,
    symbolBefore: false,
    numberLocale: 'vi_VN',
    quickAmounts: [20000, 50000, 100000, 200000, 500000],
  );

  static const usd = CurrencyInfo(
    code: 'USD',
    symbol: r'$',
    displayName: 'US Dollar',
    decimalDigits: 2,
    symbolBefore: true,
    numberLocale: 'en_US',
    quickAmounts: [500, 1000, 2000, 5000, 10000],
  );

  static const eur = CurrencyInfo(
    code: 'EUR',
    symbol: '€',
    displayName: 'Euro',
    decimalDigits: 2,
    symbolBefore: false,
    numberLocale: 'de_DE',
    quickAmounts: [500, 1000, 2000, 5000, 10000],
  );

  static const gbp = CurrencyInfo(
    code: 'GBP',
    symbol: '£',
    displayName: 'British Pound',
    decimalDigits: 2,
    symbolBefore: true,
    numberLocale: 'en_US',
    quickAmounts: [500, 1000, 2000, 5000, 10000],
  );

  static const jpy = CurrencyInfo(
    code: 'JPY',
    symbol: '¥',
    displayName: 'Japanese Yen',
    decimalDigits: 0,
    symbolBefore: true,
    numberLocale: 'en_US',
    quickAmounts: [500, 1000, 3000, 5000, 10000],
  );

  static const krw = CurrencyInfo(
    code: 'KRW',
    symbol: '₩',
    displayName: 'South Korean Won',
    decimalDigits: 0,
    symbolBefore: true,
    numberLocale: 'en_US',
    quickAmounts: [5000, 10000, 20000, 50000, 100000],
  );

  static const sgd = CurrencyInfo(
    code: 'SGD',
    symbol: r'S$',
    displayName: 'Singapore Dollar',
    decimalDigits: 2,
    symbolBefore: true,
    numberLocale: 'en_US',
    quickAmounts: [500, 1000, 2000, 5000, 10000],
  );

  static const aud = CurrencyInfo(
    code: 'AUD',
    symbol: r'A$',
    displayName: 'Australian Dollar',
    decimalDigits: 2,
    symbolBefore: true,
    numberLocale: 'en_US',
    quickAmounts: [500, 1000, 2000, 5000, 10000],
  );

  static const all = <CurrencyInfo>[vnd, usd, eur, gbp, jpy, krw, sgd, aud];

  static final Map<String, CurrencyInfo> _byCode = {for (final c in all) c.code: c};

  static bool isSupported(String? code) => code != null && _byCode.containsKey(code);

  static CurrencyInfo of(String code) => _byCode[code] ?? vnd;

  static String defaultForLocale(String? languageCode) =>
      languageCode == 'vi' ? vnd.code : usd.code;

  @override
  bool operator ==(Object other) => other is CurrencyInfo && other.code == code;

  @override
  int get hashCode => code.hashCode;

  @override
  String toString() => 'CurrencyInfo($code)';
}
