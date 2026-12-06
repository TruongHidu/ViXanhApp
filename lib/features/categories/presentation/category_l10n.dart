import '../../../core/ids.dart';
import '../../../data/database.dart';
import '../../../data/seed/default_categories.dart';
import '../../../l10n/gen/app_localizations.dart';

final Map<String, String> _defaultNameByKey = {
  for (final c in defaultCategories) c.systemKey: c.name,
};

final Map<CategoryId, String> _systemKeyById = {
  for (final c in defaultCategories) c.id: c.systemKey,
};

/// Trả tên hiển thị của danh mục theo ngôn ngữ app hiện tại:
/// - Nếu là danh mục mặc định (`systemKey != null`) và người dùng CHƯA tự đổi tên
///   (`storedName` vẫn khớp tên gốc khi seed) → dịch theo [l10n].
/// - Nếu người dùng đã tự sửa tên hoặc là danh mục tự tạo → giữ nguyên [storedName].
String localizedCategoryNameByKey({
  required String? systemKey,
  required String storedName,
  required AppLocalizations l10n,
}) {
  if (systemKey == null) return storedName;
  final seeded = _defaultNameByKey[systemKey];
  if (seeded == null || storedName != seeded) return storedName;
  return switch (systemKey) {
    'an_uong' => l10n.catAnUong,
    'di_chuyen' => l10n.catDiChuyen,
    'nha_cua' => l10n.catNhaCua,
    'hoa_don' => l10n.catHoaDon,
    'mua_sam' => l10n.catMuaSam,
    'giai_tri' => l10n.catGiaiTri,
    'suc_khoe' => l10n.catSucKhoe,
    'giao_duc' => l10n.catGiaoDuc,
    'khac_chi' => l10n.catKhacChi,
    'luong' => l10n.catLuong,
    'thuong' => l10n.catThuong,
    'ban_hang' => l10n.catBanHang,
    'lai_tiet_kiem' => l10n.catLaiTietKiem,
    'khac_thu' => l10n.catKhacThu,
    'ca_phe' => l10n.catCaPhe,
    'di_cho' => l10n.catDiCho,
    'dien' => l10n.catDien,
    'nuoc' => l10n.catNuoc,
    'internet' => l10n.catInternet,
    _ => storedName,
  };
}

/// Tiện ích dịch trực tiếp từ [CategoryRow].
String localizedCategoryName(CategoryRow category, AppLocalizations l10n) =>
    localizedCategoryNameByKey(
      systemKey: category.systemKey,
      storedName: category.name,
      l10n: l10n,
    );

/// Tiện ích dịch từ [CategoryId] (dùng cho DTO chỉ có id + name như `TransactionListItem`, `CategoryShare`).
String localizedCategoryNameById(CategoryId? id, String storedName, AppLocalizations l10n) =>
    localizedCategoryNameByKey(
      systemKey: id == null ? null : _systemKeyById[id],
      storedName: storedName,
      l10n: l10n,
    );
