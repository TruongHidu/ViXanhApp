import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_vi.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'gen/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale) : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate = _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[Locale('en'), Locale('vi')];

  /// Tên app hiển thị trong trình chuyển ứng dụng
  ///
  /// In vi, this message translates to:
  /// **'Ví Xanh'**
  String get appTitle;

  /// Tiêu đề màn Tổng quan
  ///
  /// In vi, this message translates to:
  /// **'Tổng quan'**
  String get homeTitle;

  /// Chế độ giao diện theo hệ điều hành
  ///
  /// In vi, this message translates to:
  /// **'Theo hệ thống'**
  String get themeSystem;

  /// Chế độ giao diện sáng
  ///
  /// In vi, this message translates to:
  /// **'Sáng'**
  String get themeLight;

  /// Chế độ giao diện tối
  ///
  /// In vi, this message translates to:
  /// **'Tối'**
  String get themeDark;

  /// Chủ đề màu xanh lá mặc định
  ///
  /// In vi, this message translates to:
  /// **'Xanh lá'**
  String get themeColorGreen;

  /// Chủ đề màu hồng phấn
  ///
  /// In vi, this message translates to:
  /// **'Hồng phấn'**
  String get themeColorPink;

  /// Tiêu đề nhóm chọn ngôn ngữ trong Cài đặt
  ///
  /// In vi, this message translates to:
  /// **'Ngôn ngữ'**
  String get language;

  /// Lựa chọn ngôn ngữ: dùng ngôn ngữ của hệ điều hành
  ///
  /// In vi, this message translates to:
  /// **'Theo hệ thống'**
  String get languageSystem;

  /// Tên tiếng Việt, luôn viết bằng tiếng Việt ở mọi ngôn ngữ
  ///
  /// In vi, this message translates to:
  /// **'Tiếng Việt'**
  String get languageVi;

  /// Tên tiếng Anh, luôn viết bằng tiếng Anh ở mọi ngôn ngữ
  ///
  /// In vi, this message translates to:
  /// **'English'**
  String get languageEn;

  /// Snackbar khi ghi cài đặt thất bại
  ///
  /// In vi, this message translates to:
  /// **'Không lưu được cài đặt. Vui lòng thử lại.'**
  String get settingsSaveFailed;

  /// Nhãn tab Tổng quan trên thanh điều hướng dưới
  ///
  /// In vi, this message translates to:
  /// **'Tổng quan'**
  String get tabOverview;

  /// Nhãn tab Giao dịch trên thanh điều hướng dưới
  ///
  /// In vi, this message translates to:
  /// **'Giao dịch'**
  String get tabTransactions;

  /// Nhãn tab Báo cáo trên thanh điều hướng dưới
  ///
  /// In vi, this message translates to:
  /// **'Báo cáo'**
  String get tabReports;

  /// Nhãn tab Tài khoản trên thanh điều hướng dưới
  ///
  /// In vi, this message translates to:
  /// **'Tài khoản'**
  String get tabAccount;

  /// Nhãn trợ năng của nút + và tiêu đề màn thêm giao dịch
  ///
  /// In vi, this message translates to:
  /// **'Thêm giao dịch'**
  String get addTransaction;

  /// Nhãn ngày cho hôm nay trong danh sách giao dịch
  ///
  /// In vi, this message translates to:
  /// **'Hôm nay'**
  String get today;

  /// Nhãn ngày cho hôm qua trong danh sách giao dịch
  ///
  /// In vi, this message translates to:
  /// **'Hôm qua'**
  String get yesterday;

  /// Nút trên snackbar để hoàn tác thao tác vừa làm (ví dụ xóa)
  ///
  /// In vi, this message translates to:
  /// **'Hoàn tác'**
  String get undo;

  /// Trạng thái trống của màn Tổng quan
  ///
  /// In vi, this message translates to:
  /// **'Chào bạn! Ghi khoản chi đầu tiên để xem tiền của mình đi đâu nhé.'**
  String get emptyOverview;

  /// Trạng thái trống của danh sách giao dịch
  ///
  /// In vi, this message translates to:
  /// **'Chưa có giao dịch nào. Bấm nút + để ghi khoản đầu tiên.'**
  String get emptyTransactions;

  /// Trạng thái trống của màn Báo cáo
  ///
  /// In vi, this message translates to:
  /// **'Báo cáo sẽ hiện ở đây khi bạn có vài giao dịch.'**
  String get emptyReports;

  /// Nút ở trang giới thiệu cuối, chuyển sang Thiết lập
  ///
  /// In vi, this message translates to:
  /// **'Bắt đầu'**
  String get onboardingStart;

  /// Tiêu đề trang giới thiệu 1
  ///
  /// In vi, this message translates to:
  /// **'Biết tiền mình đi đâu'**
  String get onboarding1Title;

  /// Mô tả trang giới thiệu 1
  ///
  /// In vi, this message translates to:
  /// **'Ghi chép thu chi chỉ trong vài giây.'**
  String get onboarding1Body;

  /// Tiêu đề trang giới thiệu 2
  ///
  /// In vi, this message translates to:
  /// **'Tự động ghi nhận chuyển khoản'**
  String get onboarding2Title;

  /// Mô tả trang giới thiệu 2
  ///
  /// In vi, this message translates to:
  /// **'Kết nối thông báo ngân hàng, app tự gợi ý giao dịch cho bạn.'**
  String get onboarding2Body;

  /// Tiêu đề trang giới thiệu 3
  ///
  /// In vi, this message translates to:
  /// **'Chi tiêu có kế hoạch'**
  String get onboarding3Title;

  /// Mô tả trang giới thiệu 3
  ///
  /// In vi, this message translates to:
  /// **'Đặt ngân sách, nhận nhắc nhở nhẹ nhàng trước khi tiêu quá tay.'**
  String get onboarding3Body;

  /// Nút bỏ qua phần giới thiệu
  ///
  /// In vi, this message translates to:
  /// **'Bỏ qua'**
  String get onboardingSkip;

  /// Nút sang trang/bước tiếp theo
  ///
  /// In vi, this message translates to:
  /// **'Tiếp tục'**
  String get onboardingNext;

  /// Nhãn trợ năng cho chấm chỉ trang giới thiệu
  ///
  /// In vi, this message translates to:
  /// **'Trang {current} trên {total}'**
  String onboardingPageLabel(int current, int total);

  /// Nhãn trợ năng của nút quay lại
  ///
  /// In vi, this message translates to:
  /// **'Quay lại'**
  String get back;

  /// Chỉ bước hiện tại của Thiết lập ban đầu
  ///
  /// In vi, this message translates to:
  /// **'Bước {step}/{total}'**
  String setupStep(int step, int total);

  /// Nhãn trợ năng của thanh tiến độ Thiết lập
  ///
  /// In vi, this message translates to:
  /// **'Tiến độ thiết lập'**
  String get setupProgressLabel;

  /// Tiêu đề Thiết lập bước 1
  ///
  /// In vi, this message translates to:
  /// **'Bạn muốn gọi là gì?'**
  String get setupProfileTitle;

  /// Mô tả Thiết lập bước 1
  ///
  /// In vi, this message translates to:
  /// **'Vài thông tin nhỏ để Ví Xanh hợp với bạn hơn.'**
  String get setupProfileSubtitle;

  /// Nhãn ô nhập tên người dùng
  ///
  /// In vi, this message translates to:
  /// **'Tên của bạn'**
  String get setupNameLabel;

  /// Gợi ý trong ô nhập tên
  ///
  /// In vi, this message translates to:
  /// **'Ví dụ: Minh'**
  String get setupNameHint;

  /// Nhãn chọn đơn vị tiền
  ///
  /// In vi, this message translates to:
  /// **'Đơn vị tiền'**
  String get setupCurrencyLabel;

  /// Lựa chọn đơn vị tiền Việt Nam đồng
  ///
  /// In vi, this message translates to:
  /// **'₫ VND'**
  String get currencyVnd;

  /// Nhãn chọn ngày bắt đầu tháng
  ///
  /// In vi, this message translates to:
  /// **'Ngày bắt đầu tháng tài chính'**
  String get setupMonthStartLabel;

  /// Giá trị ngày bắt đầu tháng đang chọn
  ///
  /// In vi, this message translates to:
  /// **'Ngày {day} hằng tháng'**
  String setupMonthStartValue(int day);

  /// Gợi ý dưới ô chọn ngày bắt đầu tháng
  ///
  /// In vi, this message translates to:
  /// **'Ví dụ: chọn ngày nhận lương'**
  String get setupMonthStartHint;

  /// Nhãn trợ năng nút giảm ngày
  ///
  /// In vi, this message translates to:
  /// **'Lùi một ngày'**
  String get dayDecrease;

  /// Nhãn trợ năng nút tăng ngày
  ///
  /// In vi, this message translates to:
  /// **'Tăng một ngày'**
  String get dayIncrease;

  /// Tiêu đề Thiết lập bước 2
  ///
  /// In vi, this message translates to:
  /// **'Tạo ví đầu tiên'**
  String get setupWalletTitle;

  /// Mô tả Thiết lập bước 2
  ///
  /// In vi, this message translates to:
  /// **'Chọn nơi bạn hay giữ tiền nhất. Thêm ví khác sau cũng được.'**
  String get setupWalletSubtitle;

  /// Snackbar khi hoàn tất Thiết lập thất bại
  ///
  /// In vi, this message translates to:
  /// **'Chưa tạo được ví. Vui lòng thử lại.'**
  String get setupFailed;

  /// Loại ví tiền mặt
  ///
  /// In vi, this message translates to:
  /// **'Tiền mặt'**
  String get walletTypeCash;

  /// Gợi ý dưới loại ví tiền mặt
  ///
  /// In vi, this message translates to:
  /// **'Tiền trong ví, túi'**
  String get walletTypeCashHint;

  /// Loại ví tài khoản ngân hàng
  ///
  /// In vi, this message translates to:
  /// **'Ngân hàng'**
  String get walletTypeBank;

  /// Gợi ý dưới loại ví ngân hàng
  ///
  /// In vi, this message translates to:
  /// **'Vietcombank, MB…'**
  String get walletTypeBankHint;

  /// Loại ví điện tử
  ///
  /// In vi, this message translates to:
  /// **'Ví điện tử'**
  String get walletTypeEwallet;

  /// Gợi ý dưới loại ví điện tử
  ///
  /// In vi, this message translates to:
  /// **'MoMo, ZaloPay…'**
  String get walletTypeEwalletHint;

  /// Loại ví thẻ tín dụng
  ///
  /// In vi, this message translates to:
  /// **'Thẻ tín dụng'**
  String get walletTypeCredit;

  /// Gợi ý dưới loại ví thẻ tín dụng
  ///
  /// In vi, this message translates to:
  /// **'Visa, Mastercard'**
  String get walletTypeCreditHint;

  /// Tên ví điền sẵn khi chọn tiền mặt
  ///
  /// In vi, this message translates to:
  /// **'Tiền mặt'**
  String get walletDefaultNameCash;

  /// Tên ví điền sẵn khi chọn ngân hàng
  ///
  /// In vi, this message translates to:
  /// **'Tài khoản ngân hàng'**
  String get walletDefaultNameBank;

  /// Tên ví điền sẵn khi chọn ví điện tử
  ///
  /// In vi, this message translates to:
  /// **'Ví MoMo'**
  String get walletDefaultNameEwallet;

  /// Tên ví điền sẵn khi chọn thẻ tín dụng
  ///
  /// In vi, this message translates to:
  /// **'Thẻ tín dụng'**
  String get walletDefaultNameCredit;

  /// Nhãn ô nhập số dư ban đầu của ví
  ///
  /// In vi, this message translates to:
  /// **'Số dư hiện tại'**
  String get walletBalanceLabel;

  /// Nhãn ô nhập dư nợ ban đầu của thẻ tín dụng
  ///
  /// In vi, this message translates to:
  /// **'Dư nợ hiện tại'**
  String get walletDebtLabel;

  /// Nhãn ô nhập tên ví
  ///
  /// In vi, this message translates to:
  /// **'Tên ví'**
  String get walletNameLabel;

  /// Lỗi khi tên ví rỗng hoặc quá dài
  ///
  /// In vi, this message translates to:
  /// **'Tên ví cần từ 1 đến 64 ký tự.'**
  String get walletNameInvalid;

  /// Loại giao dịch chi
  ///
  /// In vi, this message translates to:
  /// **'Chi tiêu'**
  String get txnTypeExpense;

  /// Loại giao dịch thu
  ///
  /// In vi, this message translates to:
  /// **'Thu nhập'**
  String get txnTypeIncome;

  /// Loại giao dịch chuyển giữa các ví
  ///
  /// In vi, this message translates to:
  /// **'Chuyển khoản'**
  String get txnTypeTransfer;

  /// Nhãn trợ năng của nhóm tab loại giao dịch
  ///
  /// In vi, this message translates to:
  /// **'Loại giao dịch'**
  String get txnTypeTabsLabel;

  /// Nút lưu giao dịch trên bàn phím số
  ///
  /// In vi, this message translates to:
  /// **'Lưu'**
  String get txnSave;

  /// Lưu rồi giữ màn hình để nhập khoản tiếp theo
  ///
  /// In vi, this message translates to:
  /// **'Lưu & thêm tiếp'**
  String get txnSaveMore;

  /// Nhãn trợ năng đọc số tiền đang nhập
  ///
  /// In vi, this message translates to:
  /// **'Số tiền {amount}'**
  String txnAmountLabel(String amount);

  /// Nhãn trợ năng chip số tiền nhanh
  ///
  /// In vi, this message translates to:
  /// **'Nhập nhanh {amount}'**
  String txnQuickAmount(String amount);

  /// Nhãn nhóm chọn danh mục
  ///
  /// In vi, this message translates to:
  /// **'Danh mục'**
  String get txnCategoriesLabel;

  /// Mở danh sách mọi danh mục
  ///
  /// In vi, this message translates to:
  /// **'Tất cả'**
  String get categoryAll;

  /// Tiêu đề bảng chọn danh mục
  ///
  /// In vi, this message translates to:
  /// **'Chọn danh mục'**
  String get chooseCategory;

  /// Tiêu đề bảng chọn ví
  ///
  /// In vi, this message translates to:
  /// **'Chọn ví'**
  String get chooseWallet;

  /// Nhãn dòng chọn ví
  ///
  /// In vi, this message translates to:
  /// **'Ví'**
  String get txnFieldWallet;

  /// Nhãn ví nguồn khi chuyển khoản
  ///
  /// In vi, this message translates to:
  /// **'Từ ví'**
  String get txnFromWallet;

  /// Nhãn ví đích khi chuyển khoản
  ///
  /// In vi, this message translates to:
  /// **'Đến ví'**
  String get txnToWallet;

  /// Nút đổi chỗ ví nguồn và ví đích
  ///
  /// In vi, this message translates to:
  /// **'Đổi chiều chuyển'**
  String get swapWallets;

  /// Nhãn dòng chọn thời gian
  ///
  /// In vi, this message translates to:
  /// **'Thời gian'**
  String get txnFieldTime;

  /// Ngày và giờ giao dịch, ví dụ 'Hôm nay, 08:15'
  ///
  /// In vi, this message translates to:
  /// **'{day}, {time}'**
  String txnDateTime(String day, String time);

  /// Nhãn ô ghi chú
  ///
  /// In vi, this message translates to:
  /// **'Ghi chú'**
  String get txnNoteLabel;

  /// Gợi ý trong ô ghi chú
  ///
  /// In vi, this message translates to:
  /// **'Thêm ghi chú (vd: cà phê với Lan)'**
  String get txnNoteHint;

  /// Khi chưa chọn được ví
  ///
  /// In vi, this message translates to:
  /// **'Chưa có ví'**
  String get txnNoWallet;

  /// Nhãn trợ năng phím số
  ///
  /// In vi, this message translates to:
  /// **'Số {digit}'**
  String keypadDigit(String digit);

  /// Nhãn trợ năng phím 000
  ///
  /// In vi, this message translates to:
  /// **'Ba số không'**
  String get keypadThousand;

  /// Nhãn trợ năng phím xóa
  ///
  /// In vi, this message translates to:
  /// **'Xóa lùi'**
  String get keypadBackspace;

  /// Nhãn trợ năng phím cộng
  ///
  /// In vi, this message translates to:
  /// **'Cộng thêm khoản'**
  String get keypadPlus;

  /// Nhãn trợ năng phím trừ
  ///
  /// In vi, this message translates to:
  /// **'Trừ bớt'**
  String get keypadMinus;

  /// Thông báo sau khi lưu và thêm tiếp
  ///
  /// In vi, this message translates to:
  /// **'Đã lưu {amount} · {label}'**
  String txnSaved(String amount, String label);

  /// Lỗi khi chưa nhập số tiền
  ///
  /// In vi, this message translates to:
  /// **'Nhập số tiền trước nhé'**
  String get txnErrorAmount;

  /// Lỗi khi chưa chọn danh mục
  ///
  /// In vi, this message translates to:
  /// **'Chọn danh mục trước nhé'**
  String get txnErrorCategory;

  /// Lỗi khi ví không hợp lệ
  ///
  /// In vi, this message translates to:
  /// **'Ví này không còn dùng được, hãy chọn ví khác'**
  String get txnErrorWallet;

  /// Lỗi chuyển khoản thiếu ví hoặc trùng ví
  ///
  /// In vi, this message translates to:
  /// **'Chọn hai ví khác nhau để chuyển khoản'**
  String get txnErrorTransfer;

  /// Lỗi ghi chú vượt độ dài
  ///
  /// In vi, this message translates to:
  /// **'Ghi chú quá dài'**
  String get txnErrorTooLong;

  /// Lỗi chung khi lưu giao dịch
  ///
  /// In vi, this message translates to:
  /// **'Chưa lưu được giao dịch. Vui lòng thử lại.'**
  String get txnSaveFailed;

  /// Lỗi khi không tải được giao dịch để sửa
  ///
  /// In vi, this message translates to:
  /// **'Không mở được giao dịch.'**
  String get txnLoadFailed;

  /// Nút mở ô tìm kiếm giao dịch
  ///
  /// In vi, this message translates to:
  /// **'Tìm kiếm giao dịch'**
  String get txnSearchTooltip;

  /// Gợi ý trong ô tìm kiếm giao dịch
  ///
  /// In vi, this message translates to:
  /// **'Tìm theo ghi chú, tên, danh mục'**
  String get txnSearchHint;

  /// Nút đóng ô tìm kiếm
  ///
  /// In vi, this message translates to:
  /// **'Đóng tìm kiếm'**
  String get txnSearchClose;

  /// Nút mở bảng chọn danh mục để lọc
  ///
  /// In vi, this message translates to:
  /// **'Lọc theo danh mục'**
  String get txnFilterTooltip;

  /// Nhãn trợ năng nhóm chip lọc
  ///
  /// In vi, this message translates to:
  /// **'Lọc giao dịch'**
  String get txnFilterGroupLabel;

  /// Nhãn trợ năng chip danh mục đang lọc
  ///
  /// In vi, this message translates to:
  /// **'Bỏ lọc {name}'**
  String txnFilterClearCategory(String name);

  /// Chip bỏ lọc loại/ví
  ///
  /// In vi, this message translates to:
  /// **'Tất cả'**
  String get filterAll;

  /// Nút xem tháng trước
  ///
  /// In vi, this message translates to:
  /// **'Tháng trước'**
  String get previousMonth;

  /// Nút xem tháng sau
  ///
  /// In vi, this message translates to:
  /// **'Tháng sau'**
  String get nextMonth;

  /// Nhãn tháng tài chính đang xem
  ///
  /// In vi, this message translates to:
  /// **'Tháng {month}/{year}'**
  String monthLabel(int month, int year);

  /// Khoảng ngày của kỳ khi tháng không bắt đầu từ ngày 1
  ///
  /// In vi, this message translates to:
  /// **'{from} – {to}'**
  String periodRange(String from, String to);

  /// Tổng thu của kỳ
  ///
  /// In vi, this message translates to:
  /// **'Thu'**
  String get summaryIncome;

  /// Tổng chi của kỳ
  ///
  /// In vi, this message translates to:
  /// **'Chi'**
  String get summaryExpense;

  /// Thu trừ chi của kỳ
  ///
  /// In vi, this message translates to:
  /// **'Còn lại'**
  String get summaryRemaining;

  /// Khi bộ lọc không ra kết quả
  ///
  /// In vi, this message translates to:
  /// **'Không có giao dịch phù hợp với bộ lọc này.'**
  String get txnNoMatch;

  /// Gợi ý cuối danh sách giao dịch
  ///
  /// In vi, this message translates to:
  /// **'Vuốt sang trái một dòng để sửa hoặc xóa'**
  String get txnSwipeHint;

  /// Tiêu đề trạng thái trống của danh sách giao dịch
  ///
  /// In vi, this message translates to:
  /// **'Chưa có giao dịch nào trong tháng này'**
  String get txnEmptyMonthTitle;

  /// Mô tả trạng thái trống của danh sách giao dịch
  ///
  /// In vi, this message translates to:
  /// **'Ghi lại khoản đầu tiên, chỉ mất vài giây thôi.'**
  String get txnEmptyMonthBody;

  /// Nút ở trạng thái trống
  ///
  /// In vi, this message translates to:
  /// **'Thêm giao dịch đầu tiên'**
  String get txnAddFirst;

  /// Hành động sửa khi vuốt dòng giao dịch
  ///
  /// In vi, this message translates to:
  /// **'Sửa'**
  String get txnEdit;

  /// Hành động xóa giao dịch
  ///
  /// In vi, this message translates to:
  /// **'Xóa'**
  String get txnDelete;

  /// Snackbar sau khi xóa giao dịch
  ///
  /// In vi, this message translates to:
  /// **'Đã xóa giao dịch'**
  String get txnDeleted;

  /// Lỗi khi xóa giao dịch
  ///
  /// In vi, this message translates to:
  /// **'Chưa xóa được giao dịch.'**
  String get txnDeleteFailed;

  /// Tiêu đề màn chi tiết giao dịch
  ///
  /// In vi, this message translates to:
  /// **'Chi tiết giao dịch'**
  String get txnDetailTitle;

  /// Nút mở màn sửa giao dịch
  ///
  /// In vi, this message translates to:
  /// **'Chỉnh sửa'**
  String get txnEditAction;

  /// Khi giao dịch đã bị xóa
  ///
  /// In vi, this message translates to:
  /// **'Giao dịch này không còn nữa.'**
  String get txnNotFound;

  /// Nhãn dòng nguồn của giao dịch
  ///
  /// In vi, this message translates to:
  /// **'Nguồn'**
  String get txnFieldSource;

  /// Nguồn: người dùng tự nhập
  ///
  /// In vi, this message translates to:
  /// **'Nhập tay'**
  String get txnSourceManual;

  /// Nguồn: đọc từ thông báo ngân hàng
  ///
  /// In vi, this message translates to:
  /// **'Thông báo ngân hàng'**
  String get txnSourceNotification;

  /// Nguồn: webhook ngân hàng
  ///
  /// In vi, this message translates to:
  /// **'Ngân hàng gửi về'**
  String get txnSourceWebhook;

  /// Nguồn: tạo từ giao dịch định kỳ
  ///
  /// In vi, this message translates to:
  /// **'Giao dịch định kỳ'**
  String get txnSourceRecurring;

  /// Nguồn: nhập từ file
  ///
  /// In vi, this message translates to:
  /// **'Nhập từ file'**
  String get txnSourceImport;

  /// Nhãn trợ năng khi danh sách đang tải
  ///
  /// In vi, this message translates to:
  /// **'Đang tải giao dịch'**
  String get txnLoadingLabel;

  /// Lời chào trước 11 giờ
  ///
  /// In vi, this message translates to:
  /// **'Chào buổi sáng'**
  String get greetingMorning;

  /// Lời chào từ 11 đến 18 giờ
  ///
  /// In vi, this message translates to:
  /// **'Chào buổi chiều'**
  String get greetingAfternoon;

  /// Lời chào từ 18 giờ
  ///
  /// In vi, this message translates to:
  /// **'Chào buổi tối'**
  String get greetingEvening;

  /// Lời chào kèm tên người dùng
  ///
  /// In vi, this message translates to:
  /// **'{greeting}, {name}'**
  String greetingWithName(String greeting, String name);

  /// Nhãn thẻ tổng số dư
  ///
  /// In vi, this message translates to:
  /// **'Tổng số dư'**
  String get homeTotalBalance;

  /// Tổng thu của tháng tài chính hiện tại
  ///
  /// In vi, this message translates to:
  /// **'Thu tháng này'**
  String get homeIncomeMonth;

  /// Tổng chi của tháng tài chính hiện tại
  ///
  /// In vi, this message translates to:
  /// **'Chi tháng này'**
  String get homeExpenseMonth;

  /// Nút ẩn mọi số tiền trên màn hình
  ///
  /// In vi, this message translates to:
  /// **'Ẩn số dư'**
  String get hideBalance;

  /// Nút hiện lại số tiền
  ///
  /// In vi, this message translates to:
  /// **'Hiện số dư'**
  String get showBalance;

  /// Tiêu đề mục ví ở Tổng quan
  ///
  /// In vi, this message translates to:
  /// **'Ví của tôi'**
  String get homeWallets;

  /// Liên kết xem toàn bộ danh sách
  ///
  /// In vi, this message translates to:
  /// **'Xem tất cả'**
  String get seeAll;

  /// Tiêu đề biểu đồ chi 7 ngày
  ///
  /// In vi, this message translates to:
  /// **'Chi tiêu 7 ngày qua'**
  String get homeSpending7Days;

  /// Tổng và trung bình chi của 7 ngày
  ///
  /// In vi, this message translates to:
  /// **'Tổng {total} · trung bình {average}/ngày'**
  String homeSpendingCaption(String total, String average);

  /// Nhãn trợ năng cho một cột biểu đồ
  ///
  /// In vi, this message translates to:
  /// **'{day}: chi {amount}'**
  String homeChartDay(String day, String amount);

  /// Tiêu đề mục giao dịch gần đây
  ///
  /// In vi, this message translates to:
  /// **'Giao dịch gần đây'**
  String get homeRecent;

  /// Tên thứ viết tắt dưới cột biểu đồ (1 = thứ Hai … 7 = Chủ nhật)
  ///
  /// In vi, this message translates to:
  /// **'{weekday, select, 1{T2} 2{T3} 3{T4} 4{T5} 5{T6} 6{T7} 7{CN} other{}}'**
  String weekdayShort(String weekday);

  /// Nhãn ô nhập 4 số cuối tài khoản ngân hàng hoặc thẻ
  ///
  /// In vi, this message translates to:
  /// **'4 số cuối tài khoản / thẻ (không bắt buộc)'**
  String get walletAccountLabel;

  /// Gợi ý ô 4 số cuối
  ///
  /// In vi, this message translates to:
  /// **'1234'**
  String get walletAccountHint;

  /// Lỗi khi 4 số cuối không hợp lệ
  ///
  /// In vi, this message translates to:
  /// **'Nhập đúng 4 chữ số cuối.'**
  String get walletAccountInvalid;

  /// Tiêu đề màn danh sách ví
  ///
  /// In vi, this message translates to:
  /// **'Ví của tôi'**
  String get walletsTitle;

  /// Tổng số dư dương của các ví
  ///
  /// In vi, this message translates to:
  /// **'Tổng tài sản'**
  String get walletsTotalAssets;

  /// Tổng số dư âm (đang nợ)
  ///
  /// In vi, this message translates to:
  /// **'Nợ thẻ tín dụng'**
  String get walletsDebt;

  /// Tài sản trừ nợ
  ///
  /// In vi, this message translates to:
  /// **'Tài sản ròng'**
  String get walletsNetWorth;

  /// Nút và tiêu đề màn thêm ví
  ///
  /// In vi, this message translates to:
  /// **'Thêm ví'**
  String get walletAdd;

  /// Nút mở màn chuyển khoản giữa các ví
  ///
  /// In vi, this message translates to:
  /// **'Chuyển tiền giữa các ví'**
  String get walletTransferBetween;

  /// Tiêu đề màn sửa ví
  ///
  /// In vi, this message translates to:
  /// **'Sửa ví'**
  String get walletEditTitle;

  /// Nút lưu ví
  ///
  /// In vi, this message translates to:
  /// **'Lưu'**
  String get walletSave;

  /// Lỗi chung khi lưu ví
  ///
  /// In vi, this message translates to:
  /// **'Chưa lưu được ví. Vui lòng thử lại.'**
  String get walletSaveFailed;

  /// Nút mở menu của ví
  ///
  /// In vi, this message translates to:
  /// **'Tùy chọn ví'**
  String get walletOptions;

  /// Lệnh lưu trữ ví
  ///
  /// In vi, this message translates to:
  /// **'Lưu trữ ví'**
  String get walletArchive;

  /// Tiêu đề hộp xác nhận lưu trữ ví
  ///
  /// In vi, this message translates to:
  /// **'Lưu trữ ví {name}?'**
  String walletArchiveConfirmTitle(String name);

  /// Nội dung hộp xác nhận lưu trữ ví
  ///
  /// In vi, this message translates to:
  /// **'Ví sẽ ẩn khỏi danh sách và không chọn được khi thêm giao dịch. Giao dịch cũ vẫn được giữ.'**
  String get walletArchiveConfirmBody;

  /// Nút hủy trong hộp thoại
  ///
  /// In vi, this message translates to:
  /// **'Hủy'**
  String get cancel;

  /// Snackbar sau khi lưu trữ ví
  ///
  /// In vi, this message translates to:
  /// **'Đã lưu trữ ví'**
  String get walletArchived;

  /// Lỗi khi lưu trữ ví cuối cùng
  ///
  /// In vi, this message translates to:
  /// **'Cần giữ ít nhất một ví đang dùng.'**
  String get walletArchiveLast;

  /// Tiêu đề biểu đồ số dư của ví
  ///
  /// In vi, this message translates to:
  /// **'Số dư 30 ngày'**
  String get walletBalance30Days;

  /// Mô tả trợ năng của biểu đồ số dư
  ///
  /// In vi, this message translates to:
  /// **'Biểu đồ số dư từ {from} đến {to}: thấp nhất {min} ngày {minDay}, cao nhất {max} ngày {maxDay}'**
  String walletChartSummary(
    String from,
    String to,
    String min,
    String minDay,
    String max,
    String maxDay,
  );

  /// Tiêu đề danh sách giao dịch trong chi tiết ví
  ///
  /// In vi, this message translates to:
  /// **'Giao dịch của ví'**
  String get walletTransactions;

  /// Khi ví chưa có giao dịch
  ///
  /// In vi, this message translates to:
  /// **'Ví này chưa có giao dịch nào.'**
  String get walletNoTransactions;

  /// Khi ví đã bị xóa
  ///
  /// In vi, this message translates to:
  /// **'Ví này không còn nữa.'**
  String get walletNotFound;

  /// Loại ví kèm số tài khoản đã che
  ///
  /// In vi, this message translates to:
  /// **'{type} · {account}'**
  String walletTypeAndAccount(String type, String account);

  /// Số tiền rút gọn hàng nghìn trên trục biểu đồ
  ///
  /// In vi, this message translates to:
  /// **'{value}k'**
  String compactThousand(String value);

  /// Số tiền rút gọn hàng triệu trên trục biểu đồ
  ///
  /// In vi, this message translates to:
  /// **'{value} tr'**
  String compactMillion(String value);

  /// Số tiền rút gọn hàng tỷ trên trục biểu đồ
  ///
  /// In vi, this message translates to:
  /// **'{value} tỷ'**
  String compactBillion(String value);

  /// Chuyển khoản đi từ ví đang xem
  ///
  /// In vi, this message translates to:
  /// **'Chuyển sang {name}'**
  String walletTransferTo(String name);

  /// Chuyển khoản đến ví đang xem
  ///
  /// In vi, this message translates to:
  /// **'Nhận từ {name}'**
  String walletTransferFrom(String name);

  /// Tiêu đề màn quản lý danh mục
  ///
  /// In vi, this message translates to:
  /// **'Danh mục'**
  String get categoriesTitle;

  /// Nhãn trợ năng nhóm tab Chi tiêu / Thu nhập
  ///
  /// In vi, this message translates to:
  /// **'Loại danh mục'**
  String get categoryTypeTabsLabel;

  /// Số danh mục con
  ///
  /// In vi, this message translates to:
  /// **'{count, plural, =0{Chưa có mục con} other{{count} mục con}}'**
  String categorySubCount(int count);

  /// Nút thêm danh mục con
  ///
  /// In vi, this message translates to:
  /// **'Thêm mục con'**
  String get categoryAddChild;

  /// Nút và tiêu đề bảng thêm danh mục
  ///
  /// In vi, this message translates to:
  /// **'Thêm danh mục'**
  String get categoryAdd;

  /// Tiêu đề bảng sửa danh mục
  ///
  /// In vi, this message translates to:
  /// **'Sửa danh mục'**
  String get categoryEdit;

  /// Nút sửa một danh mục
  ///
  /// In vi, this message translates to:
  /// **'Sửa {name}'**
  String categoryEditTooltip(String name);

  /// Tay kéo sắp xếp danh mục
  ///
  /// In vi, this message translates to:
  /// **'Giữ và kéo để sắp xếp {name}'**
  String categoryDragHandle(String name);

  /// Nút mở / đóng danh sách mục con
  ///
  /// In vi, this message translates to:
  /// **'Xem mục con của {name}'**
  String categoryShowChildren(String name);

  /// Nhãn ô tên danh mục
  ///
  /// In vi, this message translates to:
  /// **'Tên danh mục'**
  String get categoryNameLabel;

  /// Gợi ý tên danh mục
  ///
  /// In vi, this message translates to:
  /// **'Ví dụ: Thú cưng'**
  String get categoryNameHint;

  /// Nhãn chọn biểu tượng
  ///
  /// In vi, this message translates to:
  /// **'Biểu tượng'**
  String get categoryIconLabel;

  /// Nhãn chọn màu
  ///
  /// In vi, this message translates to:
  /// **'Màu'**
  String get categoryColorLabel;

  /// Nhãn chọn danh mục cha
  ///
  /// In vi, this message translates to:
  /// **'Danh mục cha'**
  String get categoryParentLabel;

  /// Lựa chọn không có danh mục cha
  ///
  /// In vi, this message translates to:
  /// **'Không có · đây là danh mục chính'**
  String get categoryParentNone;

  /// Giải thích vì sao không chọn được danh mục cha
  ///
  /// In vi, this message translates to:
  /// **'Danh mục đang có mục con nên không thể làm mục con.'**
  String get categoryParentLocked;

  /// Nút lưu danh mục
  ///
  /// In vi, this message translates to:
  /// **'Lưu'**
  String get categorySave;

  /// Nút xóa danh mục
  ///
  /// In vi, this message translates to:
  /// **'Xóa danh mục'**
  String get categoryDelete;

  /// Tiêu đề hộp xác nhận xóa
  ///
  /// In vi, this message translates to:
  /// **'Xóa danh mục {name}?'**
  String categoryDeleteConfirmTitle(String name);

  /// Nội dung hộp xác nhận xóa danh mục
  ///
  /// In vi, this message translates to:
  /// **'Danh mục và các mục con sẽ bị ẩn. Giao dịch cũ vẫn giữ tên danh mục.'**
  String get categoryDeleteConfirmBody;

  /// Snackbar sau khi xóa danh mục
  ///
  /// In vi, this message translates to:
  /// **'Đã xóa danh mục'**
  String get categoryDeleted;

  /// Lỗi tên danh mục
  ///
  /// In vi, this message translates to:
  /// **'Tên danh mục cần từ 1 đến 64 ký tự.'**
  String get categoryErrorName;

  /// Lỗi cấu trúc cây danh mục
  ///
  /// In vi, this message translates to:
  /// **'Danh mục chỉ có tối đa 2 cấp và mục con phải cùng loại với danh mục cha.'**
  String get categoryErrorHierarchy;

  /// Lỗi chung khi lưu danh mục
  ///
  /// In vi, this message translates to:
  /// **'Chưa lưu được danh mục. Vui lòng thử lại.'**
  String get categorySaveFailed;

  /// Tên đọc của từng biểu tượng danh mục
  ///
  /// In vi, this message translates to:
  /// **'{key, select, restaurant{Ăn uống} directions_car{Xe} home{Nhà} bolt{Điện} shopping_bag{Mua sắm} sports_esports{Giải trí} favorite{Sức khỏe} school{Sách} redeem{Quà} pets{Thú cưng} flight{Du lịch} smartphone{Điện thoại} other{Biểu tượng}}'**
  String categoryIconName(String key);

  /// Tên đọc của từng màu danh mục
  ///
  /// In vi, this message translates to:
  /// **'{index, select, 0{Màu cam đào} 1{Màu xanh dương} 2{Màu tím oải hương} 3{Màu xanh ngọc} 4{Màu hồng} 5{Màu vàng} 6{Màu xanh lá} 7{Màu xanh lam nhạt} 8{Màu xanh rêu} 9{Màu vàng đất} other{Màu}}'**
  String categoryColorName(String index);

  /// Nhãn trợ năng nhóm tab Chi tiêu / Thu nhập của Báo cáo
  ///
  /// In vi, this message translates to:
  /// **'Loại báo cáo'**
  String get reportTypeGroup;

  /// Nhãn trợ năng nhóm chip chọn loại kỳ
  ///
  /// In vi, this message translates to:
  /// **'Kỳ báo cáo'**
  String get reportPeriodGroup;

  /// Chip kỳ theo tuần
  ///
  /// In vi, this message translates to:
  /// **'Tuần'**
  String get reportPeriodWeek;

  /// Chip kỳ theo tháng
  ///
  /// In vi, this message translates to:
  /// **'Tháng'**
  String get reportPeriodMonth;

  /// Chip kỳ theo năm
  ///
  /// In vi, this message translates to:
  /// **'Năm'**
  String get reportPeriodYear;

  /// Chip chọn khoảng ngày tùy ý
  ///
  /// In vi, this message translates to:
  /// **'Tùy chọn'**
  String get reportPeriodCustom;

  /// Nút xem kỳ trước
  ///
  /// In vi, this message translates to:
  /// **'Kỳ trước'**
  String get previousPeriod;

  /// Nút xem kỳ sau
  ///
  /// In vi, this message translates to:
  /// **'Kỳ sau'**
  String get nextPeriod;

  /// Nhãn kỳ năm
  ///
  /// In vi, this message translates to:
  /// **'Năm {year}'**
  String reportYearLabel(int year);

  /// Nhãn tổng ở giữa biểu đồ tròn
  ///
  /// In vi, this message translates to:
  /// **'{type, select, income{Tổng thu} other{Tổng chi}}'**
  String reportTotal(String type);

  /// Lát gộp các danh mục nhỏ
  ///
  /// In vi, this message translates to:
  /// **'Khác'**
  String get reportOther;

  /// Nhãn trợ năng một dòng danh mục trong báo cáo
  ///
  /// In vi, this message translates to:
  /// **'{name}: {amount}, {percent}%'**
  String reportCategoryRow(String name, String amount, int percent);

  /// Mô tả trợ năng của biểu đồ tròn
  ///
  /// In vi, this message translates to:
  /// **'{total}. Lớn nhất: {top}'**
  String reportDonutSummary(String total, String top);

  /// Tiêu đề thẻ so sánh với kỳ trước
  ///
  /// In vi, this message translates to:
  /// **'{kind, select, week{So với tuần trước} month{So với tháng trước} year{So với năm trước} other{So với kỳ trước}}'**
  String reportCompareTitle(String kind);

  /// Tên kỳ trước trong câu so sánh
  ///
  /// In vi, this message translates to:
  /// **'{kind, select, week{tuần trước} month{tháng {month}} year{năm {year}} other{kỳ trước}}'**
  String reportPreviousName(String kind, String month, String year);

  /// Câu so sánh khi tăng
  ///
  /// In vi, this message translates to:
  /// **'{type, select, income{Thu} other{Chi}} nhiều hơn {percent}% so với {period}'**
  String reportCompareMore(String type, int percent, String period);

  /// Câu so sánh khi giảm
  ///
  /// In vi, this message translates to:
  /// **'{type, select, income{Thu} other{Chi}} ít hơn {percent}% so với {period}'**
  String reportCompareLess(String type, int percent, String period);

  /// Câu so sánh khi không đổi
  ///
  /// In vi, this message translates to:
  /// **'{type, select, income{Thu} other{Chi}} bằng {period}'**
  String reportCompareSame(String type, String period);

  /// Tiêu đề biểu đồ cột thu – chi
  ///
  /// In vi, this message translates to:
  /// **'{kind, select, week{Thu – chi 6 tuần} month{Thu – chi 6 tháng} year{Thu – chi 6 năm} other{Thu – chi 6 kỳ}}'**
  String reportSeriesTitle(String kind);

  /// Chi tiết một cột của biểu đồ thu – chi
  ///
  /// In vi, this message translates to:
  /// **'{period}: Thu {income} · Chi {expense}'**
  String reportSeriesDetail(String period, String income, String expense);

  /// Trạng thái trống của biểu đồ danh mục
  ///
  /// In vi, this message translates to:
  /// **'{type, select, income{Chưa có khoản thu nào trong kỳ này.} other{Chưa có khoản chi nào trong kỳ này.}}'**
  String reportEmpty(String type);

  /// Tiêu đề danh sách giao dịch của một danh mục trong kỳ
  ///
  /// In vi, this message translates to:
  /// **'{name} · {period}'**
  String reportCategoryTitle(String name, String period);

  /// Tên hiển thị khi người dùng chưa đặt tên
  ///
  /// In vi, this message translates to:
  /// **'Bạn'**
  String get accountDefaultName;

  /// Nút/tiêu đề hộp thoại sửa tên ở thẻ hồ sơ
  ///
  /// In vi, this message translates to:
  /// **'Sửa tên'**
  String get accountEditName;

  /// Gợi ý ô nhập tên
  ///
  /// In vi, this message translates to:
  /// **'Tên của bạn'**
  String get accountNameHint;

  /// Nút lưu trong hộp thoại sửa tên
  ///
  /// In vi, this message translates to:
  /// **'Lưu'**
  String get accountSave;

  /// Dòng trạng thái sao lưu trên thẻ hồ sơ
  ///
  /// In vi, this message translates to:
  /// **'Đã sao lưu lúc {time}'**
  String accountBackedUpAt(String time);

  /// Chưa có bản sao lưu nào
  ///
  /// In vi, this message translates to:
  /// **'Chưa sao lưu'**
  String get accountNotBackedUp;

  /// Tiêu đề nhóm Quản lý
  ///
  /// In vi, this message translates to:
  /// **'Quản lý'**
  String get accountGroupManage;

  /// Tiêu đề nhóm Giao diện
  ///
  /// In vi, this message translates to:
  /// **'Giao diện'**
  String get accountGroupAppearance;

  /// Tiêu đề nhóm Dữ liệu
  ///
  /// In vi, this message translates to:
  /// **'Dữ liệu'**
  String get accountGroupData;

  /// Tiêu đề nhóm Khác
  ///
  /// In vi, this message translates to:
  /// **'Khác'**
  String get accountGroupOther;

  /// Số ví đang dùng
  ///
  /// In vi, this message translates to:
  /// **'{count} ví'**
  String accountWalletCount(int count);

  /// Dòng chọn sáng/tối/theo hệ thống
  ///
  /// In vi, this message translates to:
  /// **'Chế độ tối'**
  String get accountDarkMode;

  /// Dòng chọn bảng màu giao diện trong tab Tài khoản
  ///
  /// In vi, this message translates to:
  /// **'Màu chủ đề'**
  String get accountThemeColor;

  /// Dòng chọn ngày bắt đầu tháng tài chính
  ///
  /// In vi, this message translates to:
  /// **'Ngày bắt đầu tháng'**
  String get accountMonthStart;

  /// Giá trị ngày bắt đầu tháng
  ///
  /// In vi, this message translates to:
  /// **'Ngày {day}'**
  String accountMonthStartValue(int day);

  /// Công tắc ẩn số dư
  ///
  /// In vi, this message translates to:
  /// **'Ẩn số dư khi mở app'**
  String get accountHideBalance;

  /// Dòng xuất file sao lưu
  ///
  /// In vi, this message translates to:
  /// **'Sao lưu'**
  String get accountBackup;

  /// Giá trị dòng Sao lưu khi chưa sao lưu
  ///
  /// In vi, this message translates to:
  /// **'Chưa có'**
  String get accountBackupNever;

  /// Ghi chú dưới nhóm Dữ liệu
  ///
  /// In vi, this message translates to:
  /// **'Lưu file sao lưu lên Drive, Zalo hoặc máy để không mất dữ liệu.'**
  String get accountBackupHint;

  /// Dòng nhắc sao lưu khi có nhiều giao dịch và quá 7 ngày chưa sao lưu
  ///
  /// In vi, this message translates to:
  /// **'Đã lâu chưa sao lưu. Sao lưu ngay để giữ an toàn dữ liệu nhé.'**
  String get accountBackupReminder;

  /// Snackbar khi sao lưu xong
  ///
  /// In vi, this message translates to:
  /// **'Đã tạo bản sao lưu'**
  String get accountBackupDone;

  /// Snackbar khi sao lưu lỗi
  ///
  /// In vi, this message translates to:
  /// **'Không sao lưu được. Vui lòng thử lại.'**
  String get accountBackupFailed;

  /// Tiêu đề bottom sheet chọn nơi lưu bản sao lưu
  ///
  /// In vi, this message translates to:
  /// **'Chọn cách sao lưu'**
  String get accountBackupSheetTitle;

  /// Lựa chọn lưu file sao lưu trực tiếp vào thư mục trên máy
  ///
  /// In vi, this message translates to:
  /// **'Lưu vào máy'**
  String get accountBackupSaveToDevice;

  /// Mô tả lựa chọn lưu vào máy
  ///
  /// In vi, this message translates to:
  /// **'Lưu vào thư mục Tải xuống hoặc thư mục tùy chọn'**
  String get accountBackupSaveToDeviceSubtitle;

  /// Lựa chọn chia sẻ file sao lưu qua ứng dụng khác
  ///
  /// In vi, this message translates to:
  /// **'Chia sẻ'**
  String get accountBackupShare;

  /// Mô tả lựa chọn chia sẻ
  ///
  /// In vi, this message translates to:
  /// **'Gửi lên Drive, Zalo, Telegram hoặc email'**
  String get accountBackupShareSubtitle;

  /// Snackbar khi lưu file sao lưu vào máy thành công
  ///
  /// In vi, this message translates to:
  /// **'Đã lưu bản sao lưu vào máy'**
  String get accountBackupSavedToDevice;

  /// Dòng nhập lại dữ liệu từ file sao lưu
  ///
  /// In vi, this message translates to:
  /// **'Khôi phục dữ liệu'**
  String get accountRestore;

  /// Tiêu đề hộp thoại xác nhận khôi phục
  ///
  /// In vi, this message translates to:
  /// **'Khôi phục dữ liệu?'**
  String get accountRestoreConfirmTitle;

  /// Nội dung cảnh báo ghi đè trước khi khôi phục
  ///
  /// In vi, this message translates to:
  /// **'Bản sao lưu có {wallets} ví và {transactions} giao dịch. Toàn bộ dữ liệu hiện tại trên máy sẽ bị thay thế.'**
  String accountRestoreConfirmBody(int wallets, int transactions);

  /// Nút xác nhận khôi phục trong hộp thoại
  ///
  /// In vi, this message translates to:
  /// **'Khôi phục'**
  String get accountRestoreConfirmAction;

  /// Snackbar khi khôi phục xong
  ///
  /// In vi, this message translates to:
  /// **'Đã khôi phục dữ liệu thành công'**
  String get accountRestoreDone;

  /// Snackbar khi tệp chọn không hợp lệ hoặc bị hỏng
  ///
  /// In vi, this message translates to:
  /// **'Tệp không phải bản sao lưu hợp lệ của Ví Xanh.'**
  String get accountRestoreInvalidFile;

  /// Snackbar khi schema bản sao lưu mới hơn app hiện tại
  ///
  /// In vi, this message translates to:
  /// **'Bản sao lưu được tạo từ phiên bản Ví Xanh mới hơn. Hãy cập nhật app trước.'**
  String get accountRestoreNewerVersion;

  /// Snackbar khi khôi phục thất bại
  ///
  /// In vi, this message translates to:
  /// **'Không khôi phục được dữ liệu. Vui lòng thử lại.'**
  String get accountRestoreFailed;

  /// Nút khôi phục bản sao lưu ngay trên màn chào mừng
  ///
  /// In vi, this message translates to:
  /// **'Khôi phục từ bản sao lưu'**
  String get onboardingRestoreBackup;

  /// Dòng phiên bản app
  ///
  /// In vi, this message translates to:
  /// **'Phiên bản'**
  String get accountVersion;

  /// Dòng xem chính sách bảo mật trong mục Khác
  ///
  /// In vi, this message translates to:
  /// **'Chính sách bảo mật'**
  String get accountPrivacyPolicy;

  /// Nội dung tóm tắt chính sách bảo mật hiển thị trong app
  ///
  /// In vi, this message translates to:
  /// **'Ví Xanh lưu toàn bộ dữ liệu ví, giao dịch và ghi chú 100% cục bộ trên thiết bị của bạn.\n\n• Không yêu cầu tài khoản, không thu thập dữ liệu tài chính cá nhân.\n• Quảng cáo (biểu ngữ và quảng cáo xen kẽ) được hiển thị qua Google AdMob (SDK của Google có thể dùng Advertising ID theo chính sách của Google; dữ liệu chi tiêu của bạn không bao giờ được chia sẻ).\n• Quyền Internet còn dùng để tải tỷ giá tham khảo công khai khi bạn đổi đơn vị tiền tệ.\n• Tệp sao lưu (.sqlite) do bạn tự lưu giữ và toàn quyền kiểm soát.'**
  String get accountPrivacyPolicyBody;

  /// Dòng mở lại biểu mẫu đồng ý quảng cáo GDPR (EEA/UK)
  ///
  /// In vi, this message translates to:
  /// **'Tùy chọn quảng cáo'**
  String get accountAdPrivacyOptions;

  /// Dòng chọn đơn vị tiền tệ trong Tài khoản
  ///
  /// In vi, this message translates to:
  /// **'Đơn vị tiền tệ'**
  String get accountCurrency;

  /// Ghi chú khi chọn đơn vị tiền tệ trong Tài khoản
  ///
  /// In vi, this message translates to:
  /// **'Khi đổi đơn vị tiền tệ, bạn có thể quy đổi toàn bộ số tiền hiện có theo tỷ giá hoặc chỉ đổi ký hiệu.'**
  String get accountCurrencyNote;

  /// Tiêu đề hộp thoại quy đổi khi đổi đơn vị tiền tệ
  ///
  /// In vi, this message translates to:
  /// **'Chuyển sang {currency}?'**
  String currencySwitchTitle(String currency);

  /// Nhãn ô nhập tỷ giá
  ///
  /// In vi, this message translates to:
  /// **'Tỷ giá quy đổi'**
  String get currencySwitchRateLabel;

  /// Tiền tố hiển thị 1 đơn vị tiền cơ sở
  ///
  /// In vi, this message translates to:
  /// **'1 {base} ='**
  String currencySwitchRatePrefix(String base);

  /// Trạng thái đang gọi API tỷ giá
  ///
  /// In vi, this message translates to:
  /// **'Đang cập nhật tỷ giá mới nhất…'**
  String get currencySwitchFetching;

  /// Trạng thái khi vừa tải tỷ giá thành công từ API
  ///
  /// In vi, this message translates to:
  /// **'Đã cập nhật tỷ giá mới nhất (đã lưu dùng offline)'**
  String get currencySwitchLiveRate;

  /// Trạng thái khi offline và dùng tỷ giá đã cache trước đó
  ///
  /// In vi, this message translates to:
  /// **'Đang dùng tỷ giá đã lưu ngày {date}'**
  String currencySwitchCachedRate(String date);

  /// Trạng thái khi offline và chưa từng tải tỷ giá online
  ///
  /// In vi, this message translates to:
  /// **'Đang dùng tỷ giá tham khảo mặc định (offline)'**
  String get currencySwitchBundledRate;

  /// Dòng xem trước số tiền sau khi quy đổi
  ///
  /// In vi, this message translates to:
  /// **'Ví dụ: {fromAmount} → {toAmount}'**
  String currencySwitchPreview(String fromAmount, String toAmount);

  /// Lỗi khi người dùng nhập tỷ giá không hợp lệ
  ///
  /// In vi, this message translates to:
  /// **'Vui lòng nhập tỷ giá lớn hơn 0'**
  String get currencySwitchInvalidRate;

  /// Nút quy đổi toàn bộ số dư và giao dịch theo tỷ giá
  ///
  /// In vi, this message translates to:
  /// **'Quy đổi & đổi đơn vị'**
  String get currencySwitchConvert;

  /// Nút chỉ đổi đơn vị hiển thị mà giữ nguyên số hiện có
  ///
  /// In vi, this message translates to:
  /// **'Chỉ đổi ký hiệu'**
  String get currencySwitchSymbolOnly;

  /// Snackbar khi quy đổi tiền tệ thành công
  ///
  /// In vi, this message translates to:
  /// **'Đã quy đổi dữ liệu sang {currency}'**
  String currencySwitchConverted(String currency);

  /// Snackbar khi quy đổi tiền tệ thất bại
  ///
  /// In vi, this message translates to:
  /// **'Không thể quy đổi dữ liệu. Vui lòng thử lại.'**
  String get currencySwitchFailed;

  /// Nhãn trợ năng cho phím dấu thập phân trên bàn phím số
  ///
  /// In vi, this message translates to:
  /// **'Dấu thập phân'**
  String get keypadDecimal;

  /// Danh mục mặc định: Ăn uống
  ///
  /// In vi, this message translates to:
  /// **'Ăn uống'**
  String get catAnUong;

  /// Danh mục mặc định: Di chuyển
  ///
  /// In vi, this message translates to:
  /// **'Di chuyển'**
  String get catDiChuyen;

  /// Danh mục mặc định: Nhà cửa
  ///
  /// In vi, this message translates to:
  /// **'Nhà cửa'**
  String get catNhaCua;

  /// Danh mục mặc định: Hóa đơn
  ///
  /// In vi, this message translates to:
  /// **'Hóa đơn'**
  String get catHoaDon;

  /// Danh mục mặc định: Mua sắm
  ///
  /// In vi, this message translates to:
  /// **'Mua sắm'**
  String get catMuaSam;

  /// Danh mục mặc định: Giải trí
  ///
  /// In vi, this message translates to:
  /// **'Giải trí'**
  String get catGiaiTri;

  /// Danh mục mặc định: Sức khỏe
  ///
  /// In vi, this message translates to:
  /// **'Sức khỏe'**
  String get catSucKhoe;

  /// Danh mục mặc định: Giáo dục
  ///
  /// In vi, this message translates to:
  /// **'Giáo dục'**
  String get catGiaoDuc;

  /// Danh mục mặc định chi tiêu: Khác
  ///
  /// In vi, this message translates to:
  /// **'Khác'**
  String get catKhacChi;

  /// Danh mục mặc định: Lương
  ///
  /// In vi, this message translates to:
  /// **'Lương'**
  String get catLuong;

  /// Danh mục mặc định: Thưởng
  ///
  /// In vi, this message translates to:
  /// **'Thưởng'**
  String get catThuong;

  /// Danh mục mặc định: Bán hàng
  ///
  /// In vi, this message translates to:
  /// **'Bán hàng'**
  String get catBanHang;

  /// Danh mục mặc định: Lãi tiết kiệm
  ///
  /// In vi, this message translates to:
  /// **'Lãi tiết kiệm'**
  String get catLaiTietKiem;

  /// Danh mục mặc định thu nhập: Khác
  ///
  /// In vi, this message translates to:
  /// **'Khác'**
  String get catKhacThu;

  /// Danh mục con mặc định: Cà phê
  ///
  /// In vi, this message translates to:
  /// **'Cà phê'**
  String get catCaPhe;

  /// Danh mục con mặc định: Đi chợ
  ///
  /// In vi, this message translates to:
  /// **'Đi chợ'**
  String get catDiCho;

  /// Danh mục con mặc định: Điện
  ///
  /// In vi, this message translates to:
  /// **'Điện'**
  String get catDien;

  /// Danh mục con mặc định: Nước
  ///
  /// In vi, this message translates to:
  /// **'Nước'**
  String get catNuoc;

  /// Danh mục con mặc định: Internet
  ///
  /// In vi, this message translates to:
  /// **'Internet'**
  String get catInternet;
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>['en', 'vi'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'vi':
      return AppLocalizationsVi();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
