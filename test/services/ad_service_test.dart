import 'package:flutter_test/flutter_test.dart';
import 'package:vi_xanh_app/core/clock.dart';
import 'package:vi_xanh_app/services/ad_service.dart';

final class _MutableClock implements Clock {
  _MutableClock(this.current);
  DateTime current;

  @override
  DateTime now() => current;
}

void main() {
  group('InterstitialCooldown', () {
    test('cho phép hiện lần đầu, chặn trong 3 phút và cho phép lại sau khi hết cooldown', () {
      final clock = _MutableClock(DateTime.utc(2026, 12, 6, 8, 0));
      final cooldown = InterstitialCooldown(clock: clock, interval: const Duration(minutes: 3));

      expect(cooldown.canShow, isTrue);

      cooldown.markShown();
      expect(cooldown.canShow, isFalse);

      // Sau 2 phút 59 giây vẫn bị chặn.
      clock.current = clock.current.add(const Duration(minutes: 2, seconds: 59));
      expect(cooldown.canShow, isFalse);

      // Đủ 3 phút → cho phép hiện lại.
      clock.current = clock.current.add(const Duration(seconds: 1));
      expect(cooldown.canShow, isTrue);

      cooldown.markShown();
      expect(cooldown.canShow, isFalse);
    });
  });
}
