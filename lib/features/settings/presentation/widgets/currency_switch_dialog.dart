import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../core/currency.dart';
import '../../../../core/formatting/money_format.dart';
import '../../../../core/money.dart';
import '../../../../l10n/gen/app_localizations.dart';
import '../../../../services/exchange_rate_service.dart';
import '../../../../theme/app_colors.dart';
import '../../../../theme/tokens.dart';
import '../../data/currency_conversion_service.dart';
import '../../data/exchange_rate_store.dart';

/// Kết quả người dùng chọn trong hộp thoại đổi đơn vị tiền tệ.
sealed class CurrencySwitchDecision {
  const CurrencySwitchDecision();
}

final class ConvertWithRate extends CurrencySwitchDecision {
  const ConvertWithRate(this.rateFromTo);

  /// Tỷ giá theo chiều `1 <from> = rateFromTo <to>` (đơn vị chính).
  final double rateFromTo;
}

final class SymbolOnly extends CurrencySwitchDecision {
  const SymbolOnly();
}

/// Mở hộp thoại quy đổi tỷ giá khi đổi từ [from] sang [to]. Trả `null` nếu người dùng hủy.
Future<CurrencySwitchDecision?> showCurrencySwitchDialog(
  BuildContext context, {
  required CurrencyInfo from,
  required CurrencyInfo to,
}) => showDialog<CurrencySwitchDecision>(
  context: context,
  builder: (_) => _CurrencySwitchDialog(from: from, to: to),
);

class _CurrencySwitchDialog extends ConsumerStatefulWidget {
  const _CurrencySwitchDialog({required this.from, required this.to});

  final CurrencyInfo from;
  final CurrencyInfo to;

  @override
  ConsumerState<_CurrencySwitchDialog> createState() => _CurrencySwitchDialogState();
}

class _CurrencySwitchDialogState extends ConsumerState<_CurrencySwitchDialog> {
  late ExchangeRates _rates;
  late bool _inverted;
  late final TextEditingController _controller;
  bool _fetching = true;
  bool _userEdited = false;

  @override
  void initState() {
    super.initState();
    _rates = ref.read(exchangeRateRepositoryProvider).current();
    final initialFromTo = _rates.rateBetween(widget.from.code, widget.to.code);
    // Luôn hiển thị theo chiều có tỷ giá >= 1 (VD "1 USD = 25400 VND") cho dễ đọc & dễ sửa.
    _inverted = initialFromTo < 1.0;
    final displayRate = _inverted ? (1.0 / initialFromTo) : initialFromTo;
    _controller = TextEditingController(text: _formatRate(displayRate));
    unawaited(_refresh());
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _refresh() async {
    final fresh = await ref.read(exchangeRateRepositoryProvider).refresh();
    if (!mounted) return;
    setState(() {
      _rates = fresh;
      _fetching = false;
      if (!_userEdited) {
        final fromTo = fresh.rateBetween(widget.from.code, widget.to.code);
        final displayRate = _inverted ? (1.0 / fromTo) : fromTo;
        _controller.text = _formatRate(displayRate);
      }
    });
  }

  static String _formatRate(double rate) {
    final decimals = rate >= 100 ? 0 : (rate >= 10 ? 2 : 4);
    final fixed = rate.toStringAsFixed(decimals);
    if (!fixed.contains('.')) return fixed;
    return fixed.replaceFirst(RegExp(r'0+$'), '').replaceFirst(RegExp(r'\.$'), '');
  }

  double? _parseDisplayRate() {
    final text = _controller.text.trim().replaceAll(',', '.');
    if (text.isEmpty) return null;
    final value = double.tryParse(text);
    if (value == null || !value.isFinite || value <= 0) return null;
    return value;
  }

  double? _rateFromTo() {
    final display = _parseDisplayRate();
    if (display == null) return null;
    return _inverted ? (1.0 / display) : display;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = context.appColors;

    final base = _inverted ? widget.to : widget.from;
    final quote = _inverted ? widget.from : widget.to;
    final rateFromTo = _rateFromTo();
    final valid = rateFromTo != null;

    final sampleFromMinor = widget.from.quickAmounts[2];
    final previewText = rateFromTo == null
        ? null
        : l10n.currencySwitchPreview(
            formatMoney(Money(sampleFromMinor, currency: widget.from.code)),
            formatMoney(
              Money(
                convertMinorAmount(
                  minor: sampleFromMinor,
                  from: widget.from,
                  to: widget.to,
                  rateFromTo: rateFromTo,
                  requirePositive: true,
                ),
                currency: widget.to.code,
              ),
            ),
          );

    final statusText = _fetching
        ? l10n.currencySwitchFetching
        : switch (_rates.source) {
            ExchangeRateSource.live => l10n.currencySwitchLiveRate,
            ExchangeRateSource.cached => l10n.currencySwitchCachedRate(
              _formatUpdatedDate(context, _rates.updatedAt),
            ),
            ExchangeRateSource.bundled => l10n.currencySwitchBundledRate,
          };

    return AlertDialog(
      title: Text(l10n.currencySwitchTitle('${widget.to.code} (${widget.to.symbol})')),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.currencySwitchRateLabel,
              style: theme.textTheme.labelMedium?.copyWith(color: colors.textSecondary),
            ),
            const SizedBox(height: AppSpacing.xs),
            TextField(
              controller: _controller,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]'))],
              onChanged: (_) => setState(() => _userEdited = true),
              decoration: InputDecoration(
                prefixText: '${l10n.currencySwitchRatePrefix(base.code)} ',
                suffixText: quote.code,
                errorText: _userEdited && !valid ? l10n.currencySwitchInvalidRate : null,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Row(
              children: [
                if (_fetching) ...[
                  const SizedBox.square(
                    dimension: 14,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                  const SizedBox(width: AppSpacing.xs),
                ] else ...[
                  Icon(
                    _rates.source == ExchangeRateSource.live
                        ? Icons.cloud_done_outlined
                        : Icons.offline_bolt_outlined,
                    size: 16,
                    color: _rates.source == ExchangeRateSource.live
                        ? colors.incomeText
                        : colors.textSecondary,
                  ),
                  const SizedBox(width: AppSpacing.xs),
                ],
                Expanded(
                  child: Text(
                    statusText,
                    style: theme.textTheme.bodySmall?.copyWith(color: colors.textSecondary),
                  ),
                ),
              ],
            ),
            if (previewText != null) ...[
              const SizedBox(height: AppSpacing.md),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: AppSpacing.sm,
                ),
                decoration: BoxDecoration(
                  color: colors.surfaceAlt,
                  borderRadius: const BorderRadius.all(AppRadius.input),
                ),
                child: Text(
                  previewText,
                  style: theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(const SymbolOnly()),
          child: Text(l10n.currencySwitchSymbolOnly),
        ),
        FilledButton(
          onPressed: valid ? () => Navigator.of(context).pop(ConvertWithRate(rateFromTo)) : null,
          child: Text(l10n.currencySwitchConvert),
        ),
      ],
    );
  }

  static String _formatUpdatedDate(BuildContext context, DateTime? utc) {
    if (utc == null) return '';
    final locale = Localizations.localeOf(context).toLanguageTag();
    return DateFormat('dd/MM/yyyy', locale).format(utc.toLocal());
  }
}
