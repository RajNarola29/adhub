import 'package:applovin_max/applovin_max.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../MainJson/main_json.dart';
import '../../../Methods/applovin_init.dart';

class ApplovinRewarded {
  Future<void> loadAd({
    required BuildContext context,
    required Function() onLoaded,
    required Function() onComplete,
    required Function() onFailed,
  }) async {
    // Wait for AppLovinMAX.initialize() to complete before loading.
    // Allows splash screen ads to work with non-blocking init.
    final MainJson mainJson = context.read<MainJson>();
    await AppLovinInit.ready;

    final String? adUnitId = mainJson.data?['ad_config']?['applovin_reward'];
    if (adUnitId == null || adUnitId.isEmpty) {
      onFailed();
      return;
    }

    AppLovinMAX.setRewardedAdListener(
      RewardedAdListener(
        onAdLoadedCallback: (ad) async {
          final bool isReady =
              (await AppLovinMAX.isRewardedAdReady(adUnitId)) ?? false;
          if (isReady) {
            onLoaded();
            AppLovinMAX.showRewardedAd(adUnitId);
          }
        },
        onAdLoadFailedCallback: (adUnitId, error) {
          onFailed();
        },
        onAdDisplayedCallback: (ad) {},
        onAdDisplayFailedCallback: (ad, error) {
          onFailed();
        },
        onAdClickedCallback: (ad) {},
        onAdHiddenCallback: (ad) {
          onComplete();
        },
        onAdReceivedRewardCallback: (ad, reward) {},
      ),
    );

    AppLovinMAX.loadRewardedAd(adUnitId);
  }
}
