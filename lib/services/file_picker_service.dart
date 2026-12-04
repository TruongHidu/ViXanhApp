import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/failure.dart';
import '../core/result.dart';

/// Mở trình chọn / lưu tệp của hệ điều hành cho luồng sao lưu và khôi phục.
abstract interface class FilePickerService {
  /// `Ok(File)` = người dùng đã chọn file; `Ok(null)` = người dùng hủy chọn.
  Future<Result<File?>> pickBackupFile();

  /// Lưu [sourceFile] ra vị trí người dùng chọn (Android/iOS SAF hoặc desktop).
  /// `Ok(true)` = đã lưu; `Ok(false)` = người dùng hủy.
  Future<Result<bool>> saveBackupFile(File sourceFile, {required String fileName});
}

final class PlatformFilePickerService implements FilePickerService {
  const PlatformFilePickerService();

  @override
  Future<Result<File?>> pickBackupFile() => guardAsync(() async {
    final result = await FilePicker.pickFiles(type: FileType.any);
    final path = result?.files.singleOrNull?.path;
    if (path == null || path.isEmpty) return null;
    return File(path);
  }, onError: (e) => UnexpectedFailure('Không mở được trình chọn tệp', cause: e));

  @override
  Future<Result<bool>> saveBackupFile(File sourceFile, {required String fileName}) =>
      guardAsync(() async {
        final bytes = await sourceFile.readAsBytes();
        final savedPath = await FilePicker.saveFile(
          fileName: fileName,
          type: FileType.any,
          bytes: bytes,
        );
        if (savedPath == null || savedPath.isEmpty) return false;
        // Trên desktop FilePicker.saveFile chỉ trả đường dẫn, tự ghi bytes nếu cần.
        if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
          await File(savedPath).writeAsBytes(bytes, flush: true);
        }
        return true;
      }, onError: (e) => UnexpectedFailure('Không thể lưu tệp vào máy', cause: e));
}

final filePickerServiceProvider = Provider<FilePickerService>(
  (ref) => throw UnimplementedError('override trong bootstrap()'),
);
