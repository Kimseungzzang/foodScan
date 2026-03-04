import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

class BannerAdPanel extends StatefulWidget {
  const BannerAdPanel({required this.enabled, super.key});

  final bool enabled;

  @override
  State<BannerAdPanel> createState() => _BannerAdPanelState();
}

class _BannerAdPanelState extends State<BannerAdPanel> {
  BannerAd? _bannerAd;
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    if (widget.enabled) {
      _loadBanner();
    }
  }

  @override
  void didUpdateWidget(covariant BannerAdPanel oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (!oldWidget.enabled && widget.enabled) {
      _loadBanner();
    } else if (oldWidget.enabled && !widget.enabled) {
      _disposeBanner();
    }
  }

  String? get _adUnitId {
    if (kIsWeb) {
      return null;
    }
    if (Platform.isAndroid) {
      return 'ca-app-pub-3940256099942544/6300978111';
    }
    if (Platform.isIOS) {
      return 'ca-app-pub-3940256099942544/2934735716';
    }
    return null;
  }

  Future<void> _loadBanner() async {
    if (!widget.enabled) {
      return;
    }

    final String? adUnitId = _adUnitId;
    if (adUnitId == null) {
      return;
    }

    await MobileAds.instance.initialize();

    _disposeBanner();

    _bannerAd = BannerAd(
      adUnitId: adUnitId,
      size: AdSize.banner,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: (_) {
          if (!mounted) {
            return;
          }
          setState(() {
            _loaded = true;
          });
        },
        onAdFailedToLoad: (Ad ad, LoadAdError error) {
          ad.dispose();
          _bannerAd = null;
          if (!mounted) {
            return;
          }
          setState(() {
            _loaded = false;
          });
        },
      ),
    )..load();
  }

  void _disposeBanner() {
    _bannerAd?.dispose();
    _bannerAd = null;
    _loaded = false;
  }

  @override
  void dispose() {
    _disposeBanner();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.enabled || !_loaded || _bannerAd == null) {
      return const SizedBox(height: 0);
    }

    return SafeArea(
      top: false,
      child: SizedBox(
        width: _bannerAd!.size.width.toDouble(),
        height: _bannerAd!.size.height.toDouble(),
        child: AdWidget(ad: _bannerAd!),
      ),
    );
  }
}
