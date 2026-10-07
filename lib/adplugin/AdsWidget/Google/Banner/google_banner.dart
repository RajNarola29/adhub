import 'dart:io' show Platform;

import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:provider/provider.dart';

import '../../../MainJson/main_json.dart';
import '../../../Methods/google_init.dart';

class GoogleBanner extends HookWidget {
  final VoidCallback onFailed;

  const GoogleBanner({required this.onFailed, super.key});

  @override
  Widget build(BuildContext context) {
    final bannerAd = useState<BannerAd?>(null);
    final isLoading = useState<bool>(true);
    final isFailed = useState<bool>(true);
    final bannerWidget = useState<AdWidget?>(null);

    MainJson mainJson = context.read<MainJson>();

    loadAd() async {
      await GoogleInit.ready;
      if (!context.mounted) return;
      bannerAd.value = BannerAd(
        adUnitId: !mainJson.isTestOn
            ? '${mainJson.data!['ad_config']['admob_banner']}'
            : Platform.isIOS
            ? 'ca-app-pub-3940256099942544/2934735716'
            : 'ca-app-pub-3940256099942544/6300978111',
        request: const AdRequest(),
        size: AdSize.banner,
        listener: BannerAdListener(
          onAdLoaded: (ad) {
            if (!context.mounted) return;
            isLoading.value = false;
            isFailed.value = false;
          },
          onAdFailedToLoad: (ad, error) {
            ad.dispose();
            if (!context.mounted) return;
            isLoading.value = false;
            isFailed.value = true;
            onFailed();
          },
          onAdOpened: (Ad ad) {},
          onAdClosed: (Ad ad) {},
          onAdImpression: (Ad ad) {},
        ),
      );

      bannerAd.value!.load();
      bannerWidget.value = AdWidget(ad: bannerAd.value!);
    }

    useEffect(() {
      loadAd();
      // The banner used to be leaked when the screen closed.
      return () {
        bannerAd.value?.dispose();
      };
    }, []);
    return isFailed.value
        ? const SizedBox(height: 0, width: 0)
        : isLoading.value
        ? const SizedBox(height: 0, width: 0)
        : Container(
            alignment: Alignment.center,
            width: bannerAd.value!.size.width.toDouble(),
            height: bannerAd.value!.size.height.toDouble(),
            child: bannerWidget.value,
          );
  }
}
