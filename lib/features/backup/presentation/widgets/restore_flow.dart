import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/failure.dart';
import '../../../../core/result.dart';
import '../../../../l10n/gen/app_localizations.dart';
import '../../../../services/backup_service.dart';
import '../../../../theme/app_colors.dart';
import '../backup_notifier.dart';

/// Luồng khôi phục dùng chung cho màn Tài khoản và màn Chào mừng:
/// chọn tệp → kiểm tra hợp lệ → hỏi xác nhận ghi đè → khôi phục → báo kết quả.
Future<void> runRestoreFlow(
  BuildContext context,
  WidgetRef ref, {
  bool completeOnboarding = false,
}) async {
  final messenger = ScaffoldMessenger.of(context);
  final l10n = AppLocalizations.of(context);

  final picked = await ref.read(backupProvider.notifier).pickAndInspectBackup();
  if (!context.mounted) return;
  final PickedBackup selection;
  switch (picked) {
    case Err(:final failure):
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(_restoreErrorMessage(failure, l10n))));
      return;
    case Ok(value: null):
      return;
    case Ok(value: final value?):
      selection = value;
  }

  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) {
      final colors = dialogContext.appColors;
      return AlertDialog(
        title: Text(l10n.accountRestoreConfirmTitle),
        content: Text(
          l10n.accountRestoreConfirmBody(
            selection.summary.walletCount,
            selection.summary.transactionCount,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: colors.expense,
              foregroundColor: Theme.of(dialogContext).colorScheme.onError,
            ),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(l10n.accountRestoreConfirmAction),
          ),
        ],
      );
    },
  );
  if (confirmed != true || !context.mounted) return;

  final restored = await ref
      .read(backupProvider.notifier)
      .restore(selection.file, completeOnboarding: completeOnboarding);
  switch (restored) {
    case Err(:final failure):
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(_restoreErrorMessage(failure, l10n))));
    case Ok(value: true):
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(l10n.accountRestoreDone)));
    case Ok(value: false):
      break;
  }
}

String _restoreErrorMessage(Failure failure, AppLocalizations l10n) => switch (failure.code) {
  BackupErrors.invalidFile => l10n.accountRestoreInvalidFile,
  BackupErrors.newerSchema => l10n.accountRestoreNewerVersion,
  _ => l10n.accountRestoreFailed,
};
