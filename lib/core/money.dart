import 'currency.dart';

/// Số tiền bất biến, lưu dưới dạng số nguyên đơn vị nhỏ nhất (VND: đồng; USD: cent).
/// Không bao giờ dùng `double` cho tiền.
final class Money implements Comparable<Money> {
  const Money(this.minor, {this.currency = 'VND'});

  const Money.zero({this.currency = 'VND'}) : minor = 0;

  final int minor;
  final String currency;

  bool get isNegative => minor < 0;
  bool get isZero => minor == 0;

  Money operator +(Money other) => Money(minor + _same(other).minor, currency: currency);
  Money operator -(Money other) => Money(minor - _same(other).minor, currency: currency);
  Money operator -() => Money(-minor, currency: currency);
  Money abs() => Money(minor.abs(), currency: currency);

  Money _same(Money other) {
    if (other.currency != currency) {
      throw ArgumentError('Không thể cộng $currency với ${other.currency}');
    }
    return other;
  }

  /// Định dạng số tiền theo chuẩn của [currency] (VD: "1.250.000 ₫", "$12.50", "−$5.00").
  String format() => CurrencyInfo.of(currency).formatMinor(minor);

  /// Chỉ định dạng phần số, không kèm ký hiệu tiền.
  String formatRaw() => CurrencyInfo.of(currency).formatRaw(minor);

  /// Dấu trừ toán học (U+2212), không phải gạch nối.
  static const minusSign = CurrencyInfo.minusSign;

  @override
  int compareTo(Money other) => minor.compareTo(_same(other).minor);

  @override
  bool operator ==(Object other) =>
      other is Money && other.minor == minor && other.currency == currency;

  @override
  int get hashCode => Object.hash(minor, currency);

  @override
  String toString() => 'Money($minor $currency)';
}
