import 'dart:io';

import 'package:vi_xanh_app/core/failure.dart';
import 'package:vi_xanh_app/core/result.dart';
import 'package:vi_xanh_app/services/backup_service.dart';
import 'package:vi_xanh_app/services/ad_service.dart';
import 'package:vi_xanh_app/services/app_info_service.dart';
import 'package:vi_xanh_app/services/bank_listener_service.dart';
import 'package:vi_xanh_app/services/exchange_rate_service.dart';
import 'package:vi_xanh_app/services/file_picker_service.dart';
import 'package:vi_xanh_app/services/key_value_store.dart';
import 'package:vi_xanh_app/services/share_service.dart';

/// Kho key–value trong RAM; bật [failWrites] để giả lập ghi thất bại.
final class FakeKeyValueStore extends InMemoryKeyValueStore {
  FakeKeyValueStore([super.initial]);

  bool failWrites = false;

  void _guard() {
    if (failWrites) throw const FileSystemException('ghi giả lập thất bại');
  }

  @override
  Future<void> setString(String key, String value) async {
    _guard();
    await super.setString(key, value);
  }

  @override
  Future<void> setInt(String key, int value) async {
    _guard();
    await super.setInt(key, value);
  }

  @override
  Future<void> setBool(String key, bool value) async {
    _guard();
    await super.setBool(key, value);
  }

  @override
  Future<void> remove(String key) async {
    _guard();
    await super.remove(key);
  }
}

/// [result] quyết định sao lưu thành công hay lỗi; [exports] đếm số lần gọi.
final class FakeBackupService implements BackupService {
  FakeBackupService({
    this.result = const Err(UnexpectedFailure('fake')),
    this.inspectResult = const Ok(BackupSummary(walletCount: 1, transactionCount: 0)),
    this.restoreResult = const Ok(null),
  });

  Result<File> result;
  Result<BackupSummary> inspectResult;
  Result<void> restoreResult;
  int exports = 0;
  final restored = <String>[];

  @override
  Future<Result<File>> exportBackup() async {
    exports++;
    return result;
  }

  @override
  Future<Result<BackupSummary>> inspectBackup(File file) async => inspectResult;

  @override
  Future<Result<void>> restoreFrom(File file) async {
    restored.add(file.path);
    return restoreResult;
  }
}

final class FakeFilePickerService implements FilePickerService {
  FakeFilePickerService({this.result = const Ok(null), this.saveResult = const Ok(true)});

  Result<File?> result;
  Result<bool> saveResult;
  final saved = <String>[];

  @override
  Future<Result<File?>> pickBackupFile() async => result;

  @override
  Future<Result<bool>> saveBackupFile(File sourceFile, {required String fileName}) async {
    saved.add(fileName);
    return saveResult;
  }
}

final class FakeBankListenerService implements BankListenerService {
  @override
  Future<bool> isPermissionGranted() async => false;

  @override
  Future<void> openPermissionSettings() async {}

  @override
  Stream<BankNotification> get notifications => const Stream.empty();
}

/// Ghi lại file đã chia sẻ; [result] quyết định kết quả trả về.
final class FakeShareService implements ShareService {
  Result<bool> result = const Ok(true);
  final shared = <String>[];

  @override
  Future<Result<bool>> shareFile(File file, {String? subject}) async {
    shared.add(file.path);
    return result;
  }
}

final class FakeAppInfoService implements AppInfoService {
  const FakeAppInfoService([this.value = '1.0.0 (1)']);
  final String value;

  @override
  Future<String> version() async => value;
}

final class FakeExchangeRateService implements ExchangeRateService {
  FakeExchangeRateService({this.result = const Err(NetworkFailure('offline'))});

  Result<Map<String, double>> result;
  int calls = 0;

  @override
  Future<Result<Map<String, double>>> fetchLatestPerUsd() async {
    calls++;
    return result;
  }
}

final class NoopAdService implements AdService {
  const NoopAdService({this.privacyOptionsRequired = false});

  final bool privacyOptionsRequired;

  @override
  bool get isEnabled => false;

  @override
  String get bannerUnitId => '';

  @override
  String get interstitialUnitId => '';

  @override
  Future<bool> ensureInitialized() async => false;

  @override
  Future<void> preloadInterstitial() async {}

  @override
  Future<bool> showInterstitialIfReady() async => false;

  @override
  Future<bool> isPrivacyOptionsRequired() async => privacyOptionsRequired;

  @override
  Future<void> showPrivacyOptionsForm() async {}

  @override
  void dispose() {}
}
