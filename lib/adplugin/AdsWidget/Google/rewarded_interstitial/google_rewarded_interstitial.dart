import 'dart:io' show Platform;

import 'package:flutter/cupertino.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:provider/provider.dart';

import '../../../AdLoader/ad_loader_provider.dart';
import '../../../MainJson/main_json.dart';
import '../../../Methods/google_init.dart';

class GoogleRewardedInterstitial {
  RewardedInterstitialAd? _rewardedInterstitialAd;

  void loadAd({
    required BuildContext context,
    required Function() onLoaded,
    required Function() onComplete,
    required Function() onFailed,
  }) async {
    // Read before the await (the context may be gone afterwards).
    final MainJson mainJson = context.read<MainJson>();
    final AdLoaderProvider loader = context.read<AdLoaderProvider>();
    await GoogleInit.ready;

    bool completed = false;
    void completeOnce() {
      if (completed) return;
      completed = true;
      onComplete();
    }

    RewardedInterstitialAd.load(
      adUnitId: !mainJson.isTestOn
          ? '${mainJson.data!['ad_config']['admob_reward_inter']}'
          : Platform.isIOS
          ? 'ca-app-pub-3940256099942544/5354046379'
          : 'ca-app-pub-3940256099942544/6978759866',
      request: const AdRequest(),
      rewardedInterstitialAdLoadCallback: RewardedInterstitialAdLoadCallback(
        onAdLoaded: (ad) {
          _rewardedInterstitialAd = ad;
          _rewardedInterstitialAd!.fullScreenContentCallback =
              FullScreenContentCallback(
                onAdShowedFullScreenContent: (ad) {},
                onAdImpression: (ad) {},
                onAdFailedToShowFullScreenContent: (ad, err) {
                  onFailed();
                  ad.dispose();
                },
                onAdDismissedFullScreenContent: (ad) {
                  if (mainJson.data?['version_config']?[mainJson
                          .version]?['globalConfig']?['rewardOverRide'] ??
                      false) {
                    completeOnce();
                  }
                  loader.isAdLoading = false;
                  ad.dispose();
                },
                onAdClicked: (ad) {},
              );
          onLoaded();
          _rewardedInterstitialAd!.show(
            // Not disposed here: the ad is still showing; the dismiss callback
            // disposes it.
            onUserEarnedReward: (AdWithoutView ad, RewardItem rewardItem) =>
                completeOnce(),
          );
        },
        onAdFailedToLoad: (LoadAdError error) {
          onFailed();
        },
      ),
    );
  }
}
