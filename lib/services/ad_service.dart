import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import '../core/clock.dart';

/// Giới hạn tần suất hiển thị quảng cáo xen kẽ (tránh spam khi người dùng thao tác liên tiếp).
final class InterstitialCooldown {
  InterstitialCooldown({
    Clock clock = const SystemClock(),
    this.interval = const Duration(minutes: 3),
  }) : _clock = clock;

  final Clock _clock;
  final Duration interval;
  DateTime? _lastShownAt;

  /// `true` nếu chưa từng hiện hoặc đã qua tối thiểu [interval] kể từ lần hiện gần nhất.
  bool get canShow {
    final last = _lastShownAt;
    if (last == null) return true;
    return _clock.now().difference(last) >= interval;
  }

  void markShown() => _lastShownAt = _clock.now();
}

/// Quản lý khởi tạo Google Mobile Ads SDK, UMP Consent (GDPR), Banner và Interstitial Ad.
abstract interface class AdService {
  /// `false` trong test hoặc nền tảng desktop không hỗ trợ AdMob.
  bool get isEnabled;

  /// Mã Banner Ad Unit (tự động trả Test ID ở Debug/Profile và ID thật ở Release).
  String get bannerUnitId;

  /// Mã Interstitial Ad Unit (tự động trả Test Video ID ở Debug/Profile và ID thật ở Release).
  String get interstitialUnitId;

  /// Chạy UMP Consent (nếu cần) và khởi tạo MobileAds SDK. An toàn khi offline, không ném lỗi.
  Future<bool> ensureInitialized();

  /// Tải sẵn Interstitial Ad ở nền để không bao giờ bắt người dùng chờ sau khi xong tác vụ.
  Future<void> preloadInterstitial();

  /// Hiện Interstitial Ad nếu đã tải sẵn và đã qua thời gian cooldown; trả `true` nếu đã hiện.
  Future<bool> showInterstitialIfReady();

  /// `true` nếu người dùng thuộc khu vực cần mục "Tùy chọn quyền riêng tư quảng cáo" (EEA/UK).
  Future<bool> isPrivacyOptionsRequired();

  /// Mở lại biểu mẫu tùy chọn quyền riêng tư quảng cáo của Google UMP.
  Future<void> showPrivacyOptionsForm();

  /// Giải phóng tài nguyên quảng cáo đang giữ trong bộ nhớ.
  void dispose();
}

final class AdMobService implements AdService {
  AdMobService({
    Clock clock = const SystemClock(),
    Duration interstitialCooldown = const Duration(minutes: 3),
  }) : _cooldown = InterstitialCooldown(clock: clock, interval: interstitialCooldown);

  static const _androidTestBannerId = 'ca-app-pub-3940256099942544/9214589741';
  static const _iosTestBannerId = 'ca-app-pub-3940256099942544/2435281174';
  static const _androidReleaseBannerId = 'ca-app-pub-9190942579298733/2286095328';

  // ID video Interstitial test chính thức của Google cho chế độ Debug/Profile.
  static const _androidTestInterstitialVideoId = 'ca-app-pub-3940256099942544/8691691433';
  static const _iosTestInterstitialVideoId = 'ca-app-pub-3940256099942544/5135589807';
  static const _androidReleaseInterstitialId = 'ca-app-pub-9190942579298733/4577216747';

  final InterstitialCooldown _cooldown;
  Future<bool>? _initFuture;
  InterstitialAd? _interstitialAd;
  bool _loadingInterstitial = false;

  @override
  bool get isEnabled => !kIsWeb && (Platform.isAndroid || Platform.isIOS);

  @override
  String get bannerUnitId {
    if (!kReleaseMode) {
      return Platform.isIOS ? _iosTestBannerId : _androidTestBannerId;
    }
    return Platform.isIOS ? _iosTestBannerId : _androidReleaseBannerId;
  }

  @override
  String get interstitialUnitId {
    if (!kReleaseMode) {
      return Platform.isIOS ? _iosTestInterstitialVideoId : _androidTestInterstitialVideoId;
    }
    return Platform.isIOS ? _iosTestInterstitialVideoId : _androidReleaseInterstitialId;
  }

  @override
  Future<bool> ensureInitialized() {
    if (!isEnabled) return Future.value(false);
    return _initFuture ??= _initializeInternal();
  }

  Future<bool> _initializeInternal() async {
    try {
      await _gatherConsent().timeout(const Duration(seconds: 6), onTimeout: () {});
      final canRequest = await ConsentInformation.instance.canRequestAds();
      if (!canRequest) return false;
      await MobileAds.instance.initialize();
      // Tải sẵn Interstitial ở nền để luôn có sẵn khi người dùng sao lưu hoặc đổi tiền tệ.
      unawaited(preloadInterstitial());
      return true;
    } catch (_) {
      // Offline hoặc lỗi nền tảng: không làm ảnh hưởng trải nghiệm app.
      return false;
    }
  }

  Future<void> _gatherConsent() async {
    final updateDone = Completer<void>();
    ConsentInformation.instance.requestConsentInfoUpdate(
      ConsentRequestParameters(),
      () {
        if (!updateDone.isCompleted) updateDone.complete();
      },
      (FormError _) {
        if (!updateDone.isCompleted) updateDone.complete();
      },
    );
    await updateDone.future;

    final formDone = Completer<void>();
    await ConsentForm.loadAndShowConsentFormIfRequired((FormError? _) {
      if (!formDone.isCompleted) formDone.complete();
    });
    await formDone.future;
  }

  @override
  Future<void> preloadInterstitial() async {
    if (!isEnabled || _interstitialAd != null || _loadingInterstitial) return;
    _loadingInterstitial = true;
    try {
      final ready = await ensureInitialized();
      if (!ready) return;
      final done = Completer<void>();
      await InterstitialAd.load(
        adUnitId: interstitialUnitId,
        request: const AdRequest(),
        adLoadCallback: InterstitialAdLoadCallback(
          onAdLoaded: (ad) {
            _interstitialAd = ad;
            if (!done.isCompleted) done.complete();
          },
          onAdFailedToLoad: (_) {
            _interstitialAd = null;
            if (!done.isCompleted) done.complete();
          },
        ),
      );
      await done.future;
    } catch (_) {
      _interstitialAd = null;
    } finally {
      _loadingInterstitial = false;
    }
  }

  @override
  Future<bool> showInterstitialIfReady() async {
    if (!isEnabled || !_cooldown.canShow) return false;
    final ad = _interstitialAd;
    if (ad == null) {
      // Không bắt người dùng đứng chờ tải quảng cáo; chỉ preload cho lần sau.
      unawaited(preloadInterstitial());
      return false;
    }

    _interstitialAd = null;
    _cooldown.markShown();

    final closed = Completer<void>();
    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (shownAd) {
        unawaited(shownAd.dispose());
        if (!closed.isCompleted) closed.complete();
        unawaited(preloadInterstitial());
      },
      onAdFailedToShowFullScreenContent: (shownAd, _) {
        unawaited(shownAd.dispose());
        if (!closed.isCompleted) closed.complete();
        unawaited(preloadInterstitial());
      },
    );

    try {
      await ad.show();
      await closed.future;
      return true;
    } catch (_) {
      unawaited(ad.dispose());
      unawaited(preloadInterstitial());
      return false;
    }
  }

  @override
  Future<bool> isPrivacyOptionsRequired() async {
    if (!isEnabled) return false;
    try {
      final status = await ConsentInformation.instance.getPrivacyOptionsRequirementStatus();
      return status == PrivacyOptionsRequirementStatus.required;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<void> showPrivacyOptionsForm() async {
    if (!isEnabled) return;
    try {
      final completer = Completer<void>();
      await ConsentForm.showPrivacyOptionsForm((FormError? _) {
        if (!completer.isCompleted) completer.complete();
      });
      await completer.future;
    } catch (_) {
      // Bỏ qua an toàn nếu thiết bị offline.
    }
  }

  @override
  void dispose() {
    final ad = _interstitialAd;
    _interstitialAd = null;
    if (ad != null) unawaited(ad.dispose());
  }
}

final adServiceProvider = Provider<AdService>(
  (ref) => throw UnimplementedError('override trong bootstrap()'),
);

/// Provider bất đồng bộ kiểm tra có cần hiện dòng "Tùy chọn quảng cáo" trong Tài khoản không.
final adPrivacyOptionsRequiredProvider = FutureProvider.autoDispose<bool>(
  (ref) => ref.watch(adServiceProvider).isPrivacyOptionsRequired(),
);
