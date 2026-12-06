import 'package:flutter_test/flutter_test.dart';
import 'package:vi_xanh_app/core/amount_input.dart';
import 'package:vi_xanh_app/core/currency.dart';
import 'package:vi_xanh_app/core/enums.dart';
import 'package:vi_xanh_app/core/formatting/money_format.dart';
import 'package:vi_xanh_app/core/ids.dart';
import 'package:vi_xanh_app/core/money.dart';
import 'package:vi_xanh_app/features/categories/presentation/category_l10n.dart';
import 'package:vi_xanh_app/features/settings/data/settings_repository.dart';
import 'package:vi_xanh_app/l10n/gen/app_localizations_en.dart';
import 'package:vi_xanh_app/l10n/gen/app_localizations_vi.dart';

import '../fakes/fakes.dart';

void main() {
  group('Money & CurrencyInfo.format', () {
    test('định dạng tiền 0 số lẻ (VND, JPY) cả số dương, âm và 0', () {
      expect(const Money(1250000, currency: 'VND').format(), '1.250.000\u00A0₫');
      expect(const Money(-5000, currency: 'VND').format(), '−5.000\u00A0₫');
      expect(const Money(0, currency: 'VND').format(), '0\u00A0₫');

      expect(const Money(1500, currency: 'JPY').format(), '¥1,500');
      expect(const Money(-500, currency: 'JPY').format(), '−¥500');
      expect(const Money(0, currency: 'JPY').format(), '¥0');
    });

    test('định dạng tiền 2 số lẻ (USD, EUR) chính xác bằng số nguyên', () {
      expect(const Money(1250, currency: 'USD').format(), r'$12.50');
      expect(const Money(-505, currency: 'USD').format(), r'−$5.05');
      expect(const Money(0, currency: 'USD').format(), r'$0.00');
      expect(
        formatSigned(const Money(1250, currency: 'USD'), TransactionType.expense),
        r'−$12.50',
      );
      expect(
        formatSigned(const Money(1250, currency: 'USD'), TransactionType.income),
        r'+$12.50',
      );

      expect(const Money(1250, currency: 'EUR').format(), '12,50\u00A0€');
      expect(const Money(-99, currency: 'EUR').format(), '−0,99\u00A0€');
    });

    test('quickChipLabel hiển thị gọn đúng theo loại tiền', () {
      expect(CurrencyInfo.vnd.quickChipLabel(50000), '50k');
      expect(CurrencyInfo.usd.quickChipLabel(500), r'$5');
      expect(CurrencyInfo.eur.quickChipLabel(2000), '20€');
      expect(CurrencyInfo.jpy.quickChipLabel(1000), '¥1k');
      expect(CurrencyInfo.jpy.quickChipLabel(500), '¥500');
    });
  });

  group('AmountInput ở chế độ decimalDigits = 2', () {
    test('nhập biểu thức thập phân 12.5 + 3.25 → 1575 minor', () {
      var input = const AmountInput('', 2);
      for (final ch in ['1', '2', '.', '5', '+', '3', '.', '2', '5']) {
        input = switch (ch) {
          '.' => input.decimalPoint(),
          '+' => input.sign(AmountInput.plus),
          _ => input.digit(ch),
        };
      }
      expect(input.expression, '12.5+3.25');
      expect(input.total, 1575);
    });

    test('chặn dấu chấm thứ hai và chặn quá 2 chữ số thập phân', () {
      var input = const AmountInput('', 2)
          .decimalPoint() // "0."
          .decimalPoint() // bỏ qua
          .digit('5') // "0.5"
          .digit('9') // "0.59"
          .digit('7'); // bỏ qua (vượt 2 số lẻ)
      expect(input.expression, '0.59');
      expect(input.total, 59);

      input = input.backspace();
      expect(input.expression, '0.5');
      expect(input.total, 50);
    });

    test('AmountInput.of và replaceLastOperand giữ đúng decimalDigits', () {
      final restored = AmountInput.of(1250, decimalDigits: 2);
      expect(restored.expression, '12.5');
      expect(restored.total, 1250);

      final whole = AmountInput.of(1200, decimalDigits: 2);
      expect(whole.expression, '12');
      expect(whole.total, 1200);

      final replaced = const AmountInput('10+2.5', 2).replaceLastOperand(500);
      expect(replaced.expression, '10+5');
      expect(replaced.total, 1500);
    });
  });

  group('SettingsRepository currencyCode', () {
    test('lưu và đọc currencyCode hợp lệ; mã không hỗ trợ rơi về VND', () async {
      final store = FakeKeyValueStore();
      final repo = SettingsRepository(store)..load();
      expect(repo.current.currencyCode, 'VND');

      final saved = await repo.save(repo.current.copyWith(currencyCode: 'USD'));
      expect(saved.isOk, isTrue);

      final reloaded = SettingsRepository(store)..load();
      expect(reloaded.current.currencyCode, 'USD');

      await store.setString(SettingsRepository.kCurrencyCode, 'XYZ');
      final fallback = SettingsRepository(store)..load();
      expect(fallback.current.currencyCode, 'VND');
    });
  });

  group('localizedCategoryName', () {
    final vi = AppLocalizationsVi();
    final en = AppLocalizationsEn();

    test('dịch danh mục mặc định chưa sửa tên theo vi / en', () {
      expect(
        localizedCategoryNameByKey(systemKey: 'an_uong', storedName: 'Ăn uống', l10n: vi),
        'Ăn uống',
      );
      expect(
        localizedCategoryNameByKey(systemKey: 'an_uong', storedName: 'Ăn uống', l10n: en),
        'Food & Dining',
      );
      expect(
        localizedCategoryNameById(
          CategoryId(stableUuid('category:di_chuyen')),
          'Di chuyển',
          en,
        ),
        'Transport',
      );
    });

    test('giữ nguyên tên khi người dùng đã tự đổi tên hoặc là danh mục tự tạo', () {
      expect(
        localizedCategoryNameByKey(systemKey: 'an_uong', storedName: 'Ăn vặt', l10n: en),
        'Ăn vặt',
      );
      expect(
        localizedCategoryNameByKey(systemKey: null, storedName: 'Thú cưng', l10n: en),
        'Thú cưng',
      );
    });
  });
}
