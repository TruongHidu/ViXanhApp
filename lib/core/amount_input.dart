import 'amount_parser.dart';

/// Nội dung đang gõ trên bàn phím số của màn Thêm giao dịch: các số hạng nối bằng + / −
/// ("45000+20000−5000" hoặc "12.5+3.25" khi [decimalDigits] > 0).
/// Bất biến; mỗi phím trả về một [AmountInput] mới.
final class AmountInput {
  const AmountInput([this.expression = '', this.decimalDigits = 0]);

  /// Khởi tạo từ một số tiền `minor` có sẵn (chế độ sửa).
  factory AmountInput.of(int minor, {int decimalDigits = 0}) {
    if (minor <= 0) return AmountInput('', decimalDigits);
    if (decimalDigits <= 0) return AmountInput('$minor', 0);
    final factor = _pow10(decimalDigits);
    final whole = minor ~/ factor;
    final frac = minor % factor;
    if (frac == 0) return AmountInput('$whole', decimalDigits);
    final fracStr = frac.toString().padLeft(decimalDigits, '0').replaceFirst(RegExp(r'0+$'), '');
    return AmountInput('$whole.$fracStr', decimalDigits);
  }

  static const plus = '+';
  static const minus = '−';
  static const decimal = '.';

  /// Số chữ số phần nguyên tối đa của một số hạng.
  static const maxOperandDigits = 12;

  final String expression;

  /// Số chữ số thập phân cho phép (0 với VND/JPY/KRW, 2 với USD/EUR/...).
  final int decimalDigits;

  bool get isEmpty => expression.isEmpty;

  bool get hasOperator => expression.contains(plus) || expression.contains(minus);

  /// Các phần theo thứ tự: số hạng và dấu ("45000", "+", "20000" hoặc "12.5", "+", "3.25").
  List<String> get parts =>
      RegExp('[0-9.]+|[$plus$minus]').allMatches(expression).map((m) => m.group(0)!).toList();

  String get _lastOperand {
    final match = RegExp(r'[0-9.]*$').firstMatch(expression);
    return match?.group(0) ?? '';
  }

  /// Tổng của biểu thức theo đơn vị `minor`, không âm và không vượt [maxAmount].
  int get total {
    var sum = 0;
    var sign = 1;
    for (final part in parts) {
      if (part == plus) {
        sign = 1;
      } else if (part == minus) {
        sign = -1;
      } else {
        sum += sign * _parseOperandToMinor(part, decimalDigits);
      }
    }
    if (sum < 0) return 0;
    return sum > maxAmount ? maxAmount : sum;
  }

  /// Nhấn một chữ số "0"–"9".
  AmountInput digit(String d) {
    assert(RegExp(r'^[0-9]$').hasMatch(d), 'chỉ nhận một chữ số');
    final last = _lastOperand;
    if (last.contains(decimal)) {
      final fracLen = last.length - last.indexOf(decimal) - 1;
      if (fracLen >= decimalDigits) return this;
      return AmountInput('$expression$d', decimalDigits);
    }
    if (last.length >= maxOperandDigits) return this;
    // "0" đứng đầu số hạng bị thay bởi chữ số mới (không có "05").
    final base = last == '0' ? expression.substring(0, expression.length - 1) : expression;
    return AmountInput('$base$d', decimalDigits);
  }

  /// Nhấn dấu thập phân "." (chỉ hoạt động khi [decimalDigits] > 0).
  AmountInput decimalPoint() {
    if (decimalDigits <= 0) return this;
    final last = _lastOperand;
    if (last.contains(decimal)) return this;
    if (last.isEmpty) return AmountInput('${expression}0$decimal', decimalDigits);
    return AmountInput('$expression$decimal', decimalDigits);
  }

  /// Nhấn "000": chỉ khi tiền tệ không có số thập phân và số hạng hiện tại đã có chữ số khác 0.
  AmountInput thousand() {
    if (decimalDigits > 0) return this;
    final last = _lastOperand;
    if (last.isEmpty || last == '0' || last.length + 3 > maxOperandDigits) return this;
    return AmountInput('${expression}000', decimalDigits);
  }

  /// Nhấn "+" hoặc "−"; bấm hai dấu liền nhau thì dấu sau thay dấu trước.
  AmountInput sign(String op) {
    assert(op == plus || op == minus, 'chỉ nhận + hoặc −');
    if (expression.isEmpty) return this;
    final trimmed = _endsWithOperator ? expression.substring(0, expression.length - 1) : expression;
    return AmountInput('$trimmed$op', decimalDigits);
  }

  bool get _endsWithOperator => expression.endsWith(plus) || expression.endsWith(minus);

  AmountInput backspace() =>
      isEmpty ? this : AmountInput(expression.substring(0, expression.length - 1), decimalDigits);

  /// Chip số tiền nhanh: thay số hạng đang gõ bằng [minor].
  AmountInput replaceLastOperand(int minor) {
    final last = _lastOperand;
    final formatted = AmountInput.of(minor, decimalDigits: decimalDigits).expression;
    return AmountInput(
      '${expression.substring(0, expression.length - last.length)}$formatted',
      decimalDigits,
    );
  }

  static int _pow10(int digits) {
    var f = 1;
    for (var i = 0; i < digits; i++) {
      f *= 10;
    }
    return f;
  }

  /// Parse số hạng dạng "12", "12.", "12.5", "12.50" sang `minor` hoàn toàn bằng số nguyên.
  static int _parseOperandToMinor(String operand, int decimalDigits) {
    if (operand.isEmpty || operand == decimal) return 0;
    if (decimalDigits <= 0) {
      return int.tryParse(operand.split(decimal).first) ?? 0;
    }
    final segments = operand.split(decimal);
    final whole = int.tryParse(segments[0].isEmpty ? '0' : segments[0]) ?? 0;
    final rawFrac = segments.length > 1 ? segments[1] : '';
    final clampedFrac = rawFrac.length > decimalDigits
        ? rawFrac.substring(0, decimalDigits)
        : rawFrac.padRight(decimalDigits, '0');
    final frac = int.tryParse(clampedFrac) ?? 0;
    return whole * _pow10(decimalDigits) + frac;
  }

  @override
  bool operator ==(Object other) =>
      other is AmountInput &&
      other.expression == expression &&
      other.decimalDigits == decimalDigits;

  @override
  int get hashCode => Object.hash(expression, decimalDigits);

  @override
  String toString() => 'AmountInput($expression, d=$decimalDigits)';
}
