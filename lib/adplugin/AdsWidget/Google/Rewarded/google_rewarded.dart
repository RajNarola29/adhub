import 'dart:io' show Platform;

import 'package:flutter/cupertino.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:provider/provider.dart';

import '../../../AdLoader/ad_loader_provider.dart';
import '../../../MainJson/main_json.dart';
import '../../../Methods/google_init.dart';

class GoogleRewarded {
  RewardedAd? _rewardedAd;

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

    // The reward callback and the dismiss callback can both ask to complete
    // (rewardOverRide) - only let the first one through.
    bool completed = false;
    void completeOnce() {
      if (completed) return;
      completed = true;
      onComplete();
    }

    RewardedAd.load(
      adUnitId: !mainJson.isTestOn
          ? '${mainJson.data!['ad_config']['admob_reward']}'
          : Platform.isIOS
          ? 'ca-app-pub-3940256099942544/1712485313'
          : 'ca-app-pub-3940256099942544/5224354917',
      request: const AdRequest(),
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: (ad) {
          _rewardedAd = ad;

          _rewardedAd!.fullScreenContentCallback = FullScreenContentCallback(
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
          _rewardedAd!.show(
            // Not disposed here: the ad is still on screen until the user
            // closes it, and onAdDismissedFullScreenContent disposes it.
            onUserEarnedReward: (ad, reward) => completeOnce(),
          );
        },
        onAdFailedToLoad: (LoadAdError error) {
          onFailed();
        },
      ),
    );
  }
}
