import 'package:flutter/material.dart';

import '../../../../theme/app_colors.dart';
import '../../../../theme/tokens.dart';

/// Một cột của biểu đồ chi theo ngày.
@immutable
final class SpendingBar {
  const SpendingBar({
    required this.label,
    required this.amount,
    required this.amountText,
    required this.semanticLabel,
    this.highlighted = false,
  });

  /// Nhãn dưới cột ("T4").
  final String label;
  final int amount;

  /// Số tiền đã định dạng (hoặc đã che) hiện trong bong bóng khi chạm.
  final String amountText;

  /// Câu đọc cho trình đọc màn hình ("Thứ Tư, 18/11/2026: chi 45.000 ₫").
  final String semanticLabel;

  /// Cột hôm nay: nhãn đậm.
  final bool highlighted;
}

/// Biểu đồ cột chi 7 ngày: cột bo tròn 24px, chạm một cột để hiện bong bóng số tiền
/// (chạm lại để ẩn). Bong bóng nằm trên dải rộng toàn biểu đồ và tự căn theo cột đang chọn
/// nên không bao giờ bị cắt chữ ở cột đầu/cuối.
class SpendingChart extends StatefulWidget {
  const SpendingChart({required this.bars, super.key});

  final List<SpendingBar> bars;

  @override
  State<SpendingChart> createState() => _SpendingChartState();
}

class _SpendingChartState extends State<SpendingChart> {
  /// Mặc định không chọn cột nào — chỉ hiện số tiền khi người dùng chạm vào cột.
  int? _selected;

  static const _plotHeight = 120.0;
  static const _minBar = 6.0;
  static const _calloutHeight = 32.0;

  void _toggle(int index) => setState(() => _selected = _selected == index ? null : index);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.appColors;
    final bars = widget.bars;
    final selected = _selected != null && _selected! < bars.length ? _selected : null;
    final max = bars.fold<int>(0, (m, b) => b.amount > m ? b.amount : m);

    final alignX = selected == null || bars.length <= 1
        ? 0.0
        : -1.0 + 2.0 * (selected / (bars.length - 1));
    final selectedBar = selected != null ? bars[selected] : null;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          height: _calloutHeight,
          child: AnimatedOpacity(
            opacity: selectedBar != null ? 1 : 0,
            duration: const Duration(milliseconds: 160),
            child: AnimatedAlign(
              alignment: Alignment(alignX, 0),
              duration: const Duration(milliseconds: 180),
              curve: Curves.easeOutCubic,
              child: selectedBar == null
                  ? const SizedBox.shrink()
                  : Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                      decoration: ShapeDecoration(
                        color: theme.colorScheme.inverseSurface,
                        shape: const StadiumBorder(),
                      ),
                      child: Text(
                        '${selectedBar.label} · ${selectedBar.amountText}',
                        maxLines: 1,
                        softWrap: false,
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: theme.colorScheme.onInverseSurface,
                          fontWeight: FontWeight.w600,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ),
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            for (final (i, bar) in bars.indexed)
              Expanded(
                child: Semantics(
                  button: true,
                  selected: i == selected,
                  label: bar.semanticLabel,
                  excludeSemantics: true,
                  onTap: () => _toggle(i),
                  child: InkWell(
                    onTap: () => _toggle(i),
                    borderRadius: const BorderRadius.all(AppRadius.button),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          SizedBox(
                            height: _plotHeight,
                            child: Align(
                              alignment: Alignment.bottomCenter,
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 180),
                                width: 24,
                                height: max == 0
                                    ? _minBar
                                    : (_minBar + (_plotHeight - _minBar) * bar.amount / max),
                                decoration: BoxDecoration(
                                  color: (selected != null ? i == selected : bar.highlighted)
                                      ? theme.colorScheme.primary
                                      : theme.colorScheme.primaryContainer,
                                  borderRadius: const BorderRadius.all(Radius.circular(12)),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            bar.label,
                            style: theme.textTheme.bodySmall?.copyWith(
                              fontWeight: (selected != null ? i == selected : bar.highlighted)
                                  ? FontWeight.w600
                                  : FontWeight.w400,
                              color: (selected != null ? i == selected : bar.highlighted)
                                  ? theme.colorScheme.onSurface
                                  : colors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}
