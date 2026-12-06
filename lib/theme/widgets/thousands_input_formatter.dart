import 'package:flutter/services.dart';

import '../../core/currency.dart';

/// Ô nhập số tiền: tự chèn dấu phân cách hàng nghìn và hỗ trợ phần thập phân theo tiền tệ.
final class ThousandsInputFormatter extends TextInputFormatter {
  const ThousandsInputFormatter({
    this.maxDigits = 12,
    this.decimalDigits = 0,
    this.thousandsSeparator = '.',
    this.decimalSeparator = ',',
  });

  factory ThousandsInputFormatter.forCurrency(CurrencyInfo currency, {int maxDigits = 12}) =>
      ThousandsInputFormatter(
        maxDigits: maxDigits,
        decimalDigits: currency.decimalDigits,
        thousandsSeparator: currency.thousandsSeparator,
        decimalSeparator: currency.decimalSeparator,
      );

  /// Số chữ số phần nguyên tối đa (mặc định 12 → tới 999.999.999.999).
  final int maxDigits;
  final int decimalDigits;
  final String thousandsSeparator;
  final String decimalSeparator;

  /// Đọc lại giá trị số nguyên (VND/0 số lẻ) từ chuỗi đã định dạng; rỗng → 0.
  static int parse(String text) => int.tryParse(text.replaceAll(RegExp(r'\D'), '')) ?? 0;

  /// Đọc giá trị `minor` theo [currency] từ chuỗi người dùng nhập; rỗng → 0.
  static int parseForCurrency(String text, CurrencyInfo currency) {
    if (currency.decimalDigits == 0) return parse(text);
    final sep = currency.decimalSeparator;
    final cleaned = text
        .replaceAll(currency.thousandsSeparator, '')
        .replaceAll(RegExp('[^0-9$sep.,]'), '');
    if (cleaned.isEmpty) return 0;
    // Chấp nhận cả "." và "," làm dấu thập phân khi gõ bàn phím số.
    final normalized = cleaned.replaceAll(',', '.');
    final parts = normalized.split('.');
    final whole = int.tryParse(parts[0].isEmpty ? '0' : parts[0]) ?? 0;
    final rawFrac = parts.length > 1 ? parts[1].replaceAll(RegExp(r'\D'), '') : '';
    final clamped = rawFrac.length > currency.decimalDigits
        ? rawFrac.substring(0, currency.decimalDigits)
        : rawFrac.padRight(currency.decimalDigits, '0');
    final frac = int.tryParse(clamped) ?? 0;
    return whole * currency.minorFactor + frac;
  }

  /// "1250000" → "1.250.000" (hoặc dùng [separator] tùy chọn).
  static String format(int value, {String separator = '.'}) {
    final digits = value.abs().toString();
    final buffer = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      if (i > 0 && (digits.length - i) % 3 == 0) buffer.write(separator);
      buffer.write(digits[i]);
    }
    return buffer.toString();
  }

  /// Định dạng số `minor` cho ô nhập ban đầu (0 → chuỗi rỗng).
  static String formatInitial(int minor, CurrencyInfo currency) {
    final absMinor = minor.abs();
    if (absMinor == 0) return '';
    if (currency.decimalDigits == 0) {
      return format(absMinor, separator: currency.thousandsSeparator);
    }
    final factor = currency.minorFactor;
    final whole = absMinor ~/ factor;
    final frac = absMinor % factor;
    final wholeText = format(whole, separator: currency.thousandsSeparator);
    if (frac == 0) return wholeText;
    final fracText = frac
        .toString()
        .padLeft(currency.decimalDigits, '0')
        .replaceFirst(RegExp(r'0+$'), '');
    return '$wholeText${currency.decimalSeparator}$fracText';
  }

  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    if (decimalDigits <= 0) {
      final digits = newValue.text
          .replaceAll(RegExp(r'\D'), '')
          .replaceFirst(RegExp(r'^0+(?=\d)'), '');
      if (digits.length > maxDigits) return oldValue;
      final text = digits.isEmpty ? '' : format(int.parse(digits), separator: thousandsSeparator);
      return TextEditingValue(
        text: text,
        selection: TextSelection.collapsed(offset: text.length),
      );
    }

    // Chế độ có phần thập phân: bỏ dấu phân cách hàng nghìn, chuẩn hóa dấu thập phân.
    final raw = newValue.text.replaceAll(thousandsSeparator, '');
    final hasDot = raw.contains('.') || raw.contains(',');
    final normalized = raw.replaceAll(',', '.');
    final firstDot = normalized.indexOf('.');

    final wholeRaw = (firstDot == -1 ? normalized : normalized.substring(0, firstDot))
        .replaceAll(RegExp(r'\D'), '')
        .replaceFirst(RegExp(r'^0+(?=\d)'), '');
    if (wholeRaw.length > maxDigits) return oldValue;

    final fracRaw = firstDot == -1
        ? ''
        : normalized.substring(firstDot + 1).replaceAll(RegExp(r'\D'), '');
    if (fracRaw.length > decimalDigits) return oldValue;

    if (wholeRaw.isEmpty && !hasDot) {
      return const TextEditingValue(selection: TextSelection.collapsed(offset: 0));
    }

    final wholeFormatted = wholeRaw.isEmpty
        ? '0'
        : format(int.parse(wholeRaw), separator: thousandsSeparator);
    final text = hasDot ? '$wholeFormatted$decimalSeparator$fracRaw' : wholeFormatted;
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }
}
