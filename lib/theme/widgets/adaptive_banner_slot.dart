import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import '../../services/ad_service.dart';
import '../tokens.dart';

/// Biểu ngữ quảng cáo thích ứng (Anchored Adaptive Banner).
///
/// - Tự động ẩn hoàn toàn (`SizedBox.shrink()`) khi offline, lỗi tải, hoặc trên test/desktop
///   để không bao giờ để lại khung trắng trống.
/// - Có khoảng đệm trên [AppSpacing.lg] tách rõ khỏi nút bấm phía trên (tránh bấm nhầm).
class AdaptiveBannerSlot extends ConsumerStatefulWidget {
  const AdaptiveBannerSlot({this.horizontalMargin = AppSpacing.screenGutter * 2, super.key});

  /// Tổng lề ngang của vùng chứa để tính chiều rộng banner vừa khít màn hình.
  final double horizontalMargin;

  @override
  ConsumerState<AdaptiveBannerSlot> createState() => _AdaptiveBannerSlotState();
}

class _AdaptiveBannerSlotState extends ConsumerState<AdaptiveBannerSlot> {
  BannerAd? _ad;
  AnchoredAdaptiveBannerAdSize? _size;
  bool _loaded = false;
  bool _loading = false;
  int? _loadedWidth;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final adService = ref.read(adServiceProvider);
    if (!adService.isEnabled) return;
    final available = (MediaQuery.sizeOf(context).width - widget.horizontalMargin).truncate();
    if (available <= 0 || available == _loadedWidth || _loading) return;
    unawaited(_loadForWidth(available));
  }

  Future<void> _loadForWidth(int width) async {
    _loading = true;
    try {
      final adService = ref.read(adServiceProvider);
      final ready = await adService.ensureInitialized();
      if (!ready || !mounted) return;

      final size = await AdSize.getCurrentOrientationAnchoredAdaptiveBannerAdSize(width);
      if (size == null || !mounted) return;

      await _ad?.dispose();
      _loaded = false;
      _loadedWidth = width;

      final banner = BannerAd(
        adUnitId: adService.bannerUnitId,
        size: size,
        request: const AdRequest(),
        listener: BannerAdListener(
          onAdLoaded: (ad) {
            if (!mounted) {
              ad.dispose();
              return;
            }
            setState(() {
              _ad = ad as BannerAd;
              _size = size;
              _loaded = true;
            });
          },
          onAdFailedToLoad: (ad, _) {
            ad.dispose();
            if (mounted && _loaded) {
              setState(() {
                _ad = null;
                _loaded = false;
              });
            }
          },
        ),
      );
      await banner.load();
    } catch (_) {
      // Mất mạng hoặc lỗi SDK → giữ trạng thái ẩn gọn.
    } finally {
      _loading = false;
    }
  }

  @override
  void dispose() {
    _ad?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ad = _ad;
    final size = _size;
    if (!_loaded || ad == null || size == null) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.lg),
      child: Center(
        child: SizedBox(
          width: size.width.toDouble(),
          height: size.height.toDouble(),
          child: AdWidget(ad: ad),
        ),
      ),
    );
  }
}
