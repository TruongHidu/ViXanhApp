import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;

import '../../../core/core_providers.dart';
import '../../../core/failure.dart';
import '../../../core/result.dart';
import '../../../services/backup_service.dart';
import '../../../services/file_picker_service.dart';
import '../../../services/share_service.dart';
import '../../settings/presentation/settings_notifier.dart';
import '../../transactions/data/last_wallet_store.dart';
import '../../transactions/data/transaction_repository.dart';
import '../data/backup_status_store.dart';

/// Số giao dịch tối thiểu trước khi bắt đầu nhắc sao lưu.
const kBackupReminderMinTransactions = 20;

/// Quá khoảng này kể từ lần sao lưu gần nhất thì nhắc.
const kBackupReminderMaxAge = Duration(days: 7);

/// Bản sao lưu đã được chọn và kiểm tra hợp lệ, sẵn sàng chờ người dùng xác nhận ghi đè.
typedef PickedBackup = ({File file, BackupSummary summary});

/// Trạng thái sao lưu/khôi phục: thời điểm sao lưu gần nhất (UTC) và có đang chạy không.
final class BackupState {
  const BackupState({
    this.lastBackupAt,
    this.backingUp = false,
    this.restoring = false,
  });

  final DateTime? lastBackupAt;
  final bool backingUp;
  final bool restoring;

  bool get running => backingUp || restoring;
}

final backupProvider = NotifierProvider<BackupNotifier, BackupState>(BackupNotifier.new);

/// Xuất file sao lưu (VACUUM INTO) → ghi `last_backup_at` theo Clock → mở bảng chia sẻ
/// để người dùng lưu file ra Drive/Zalo/máy; và khôi phục an toàn từ file `.sqlite`.
final class BackupNotifier extends Notifier<BackupState> {
  @override
  BackupState build() => BackupState(lastBackupAt: ref.read(backupStatusStoreProvider).read());

  /// `Ok(true)`: đã xuất và chia sẻ. `Ok(false)`: đang chạy dở, hoặc người dùng đóng bảng
  /// chia sẻ (file vẫn nằm trong máy nên vẫn tính là đã sao lưu). `Err`: xuất thất bại,
  /// `last_backup_at` giữ nguyên.
  Future<Result<bool>> backupNow() async {
    if (state.running) return const Ok(false);
    final previous = state.lastBackupAt;
    state = BackupState(lastBackupAt: previous, backingUp: true);

    final exported = await ref.read(backupServiceProvider).exportBackup();
    if (!ref.mounted) return const Ok(false);
    switch (exported) {
      case Err(:final failure):
        state = BackupState(lastBackupAt: previous);
        return Err(failure);
      case Ok(value: final file):
        final now = ref.read(clockProvider).now().toUtc();
        try {
          await ref.read(backupStatusStoreProvider).write(now);
        } catch (e) {
          if (ref.mounted) state = BackupState(lastBackupAt: previous);
          return Err(UnexpectedFailure('Không ghi được thời điểm sao lưu', cause: e));
        }
        if (!ref.mounted) return const Ok(false);
        state = BackupState(lastBackupAt: now, backingUp: true);
        final shared = await ref.read(shareServiceProvider).shareFile(file, subject: 'Ví Xanh');
        if (ref.mounted) state = BackupState(lastBackupAt: now);
        return shared;
    }
  }

  /// Xuất file sao lưu rồi mở hộp thoại SAF/hệ thống để người dùng lưu trực tiếp vào máy.
  /// `Ok(true)`: đã lưu; `Ok(false)`: người dùng hủy hoặc đang chạy dở.
  Future<Result<bool>> backupToDevice() async {
    if (state.running) return const Ok(false);
    final previous = state.lastBackupAt;
    state = BackupState(lastBackupAt: previous, backingUp: true);

    final exported = await ref.read(backupServiceProvider).exportBackup();
    if (!ref.mounted) return const Ok(false);
    switch (exported) {
      case Err(:final failure):
        state = BackupState(lastBackupAt: previous);
        return Err(failure);
      case Ok(value: final file):
        final saved = await ref
            .read(filePickerServiceProvider)
            .saveBackupFile(file, fileName: p.basename(file.path));
        if (!ref.mounted) return const Ok(false);
        switch (saved) {
          case Err(:final failure):
            state = BackupState(lastBackupAt: previous);
            return Err(failure);
          case Ok(value: false):
            state = BackupState(lastBackupAt: previous);
            return const Ok(false);
          case Ok(value: true):
            final now = ref.read(clockProvider).now().toUtc();
            try {
              await ref.read(backupStatusStoreProvider).write(now);
            } catch (e) {
              if (ref.mounted) state = BackupState(lastBackupAt: previous);
              return Err(UnexpectedFailure('Không ghi được thời điểm sao lưu', cause: e));
            }
            if (ref.mounted) state = BackupState(lastBackupAt: now);
            return const Ok(true);
        }
    }
  }

  /// Bước 1 của khôi phục: mở trình chọn tệp và kiểm tra hợp lệ trước khi hỏi xác nhận.
  /// `Ok(null)` = người dùng hủy chọn tệp hoặc đang có tác vụ khác chạy.
  Future<Result<PickedBackup?>> pickAndInspectBackup() async {
    if (state.running) return const Ok(null);
    final picked = await ref.read(filePickerServiceProvider).pickBackupFile();
    if (!ref.mounted) return const Ok(null);
    switch (picked) {
      case Err(:final failure):
        return Err(failure);
      case Ok(value: null):
        return const Ok(null);
      case Ok(value: final file?):
        final inspected = await ref.read(backupServiceProvider).inspectBackup(file);
        if (!ref.mounted) return const Ok(null);
        return switch (inspected) {
          Err(:final failure) => Err(failure),
          Ok(value: final summary) => Ok((file: file, summary: summary)),
        };
    }
  }

  /// Bước 2 của khôi phục: ghi đè nguyên tử DB, xóa ví nhớ gần nhất và hoàn tất onboarding nếu cần.
  Future<Result<bool>> restore(File file, {bool completeOnboarding = false}) async {
    if (state.running) return const Ok(false);
    final previous = state.lastBackupAt;
    state = BackupState(lastBackupAt: previous, restoring: true);

    final result = await ref.read(backupServiceProvider).restoreFrom(file);
    if (!ref.mounted) return const Ok(false);
    switch (result) {
      case Err(:final failure):
        state = BackupState(lastBackupAt: previous);
        return Err(failure);
      case Ok():
        await ref.read(lastWalletStoreProvider).clear();
        if (completeOnboarding && ref.mounted) {
          await ref.read(appPreferencesProvider.notifier).setOnboardingCompleted(true);
        }
        if (ref.mounted) state = BackupState(lastBackupAt: previous);
        return const Ok(true);
    }
  }
}

/// Số giao dịch chưa xóa.
final transactionCountProvider = StreamProvider.autoDispose<int>(
  (ref) => ref.watch(transactionRepositoryProvider).watchCount(),
);

/// Có nên hiện dòng nhắc sao lưu: ≥ [kBackupReminderMinTransactions] giao dịch và chưa sao
/// lưu lần nào hoặc lần gần nhất đã quá [kBackupReminderMaxAge].
final backupReminderProvider = Provider.autoDispose<bool>((ref) {
  final count = ref.watch(transactionCountProvider).value ?? 0;
  if (count < kBackupReminderMinTransactions) return false;
  final last = ref.watch(backupProvider.select((s) => s.lastBackupAt));
  if (last == null) return true;
  return ref.watch(clockProvider).now().difference(last) > kBackupReminderMaxAge;
});
