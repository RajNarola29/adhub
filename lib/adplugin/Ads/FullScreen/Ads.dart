// ignore_for_file: file_names
import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:provider/provider.dart';

import '../../AdLoader/ad_loader_provider.dart';
import '../../AdsWidget/AppLovin/Interstitial/applovin_interstitial.dart';
import '../../AdsWidget/AppLovin/Rewarded/applovin_rewarded.dart';
import '../../AdsWidget/Google/Interstitial/google_interstitial.dart';
import '../../AdsWidget/Google/rewarded_interstitial/google_rewarded_interstitial.dart';
import '../../AdsWidget/Google/Rewarded/google_rewarded.dart';
import '../../MainJson/main_json.dart';

// Ad-type index constants (from remote JSON):
// 0 = Google Interstitial       | 1 = Google Rewarded
// 2 = Google Rewarded Inter     | 3 = AppLovin Interstitial
// 4 = AppLovin Rewarded

class Ads {
  static final Ads _singleton = Ads._internal();

  factory Ads() => _singleton;

  Ads._internal();

  Map routeIndex = {};
  int currentAdIndex = 0;
  int failCounter = 0;
  Timer? timer;

  // ── Index / loop helpers ───────────────────────────────────────────────────

  void indexIncrement(String? key, int maxIndex) {
    failCounter = 0;
    if (key != null) {
      routeIndex[key] = (routeIndex[key] == null)
          ? (maxIndex == 0 ? 0 : 1)
          : (routeIndex[key] < maxIndex ? routeIndex[key] + 1 : 0);
    } else {
      currentAdIndex = currentAdIndex < maxIndex ? currentAdIndex + 1 : 0;
    }
  }

  bool loopBreaker(int maxRetry) {
    if (failCounter < maxRetry) {
      failCounter++;
      return false;
    }
    failCounter = 0;
    return true;
  }

  // ── Core ad dispatcher ────────────────────────────────────────────────────

  void _dispatchAd({
    required int adTypeIndex,
    required BuildContext context,
    required VoidCallback onLoaded,
    required VoidCallback onComplete,
    required VoidCallback onFailed,
  }) {
    switch (adTypeIndex) {
      case 0:
        GoogleInterstitial().loadAd(
          context: context,
          onLoaded: onLoaded,
          onComplete: onComplete,
          onFailed: onFailed,
        );
      case 1:
        GoogleRewarded().loadAd(
          context: context,
          onLoaded: onLoaded,
          onComplete: onComplete,
          onFailed: onFailed,
        );
      case 2:
        GoogleRewardedInterstitial().loadAd(
          context: context,
          onLoaded: onLoaded,
          onComplete: onComplete,
          onFailed: onFailed,
        );
      case 3:
        ApplovinInterstitial().loadAd(
          context: context,
          onLoaded: onLoaded,
          onComplete: onComplete,
          onFailed: onFailed,
        );
      case 4:
        ApplovinRewarded().loadAd(
          context: context,
          onLoaded: onLoaded,
          onComplete: onComplete,
          onFailed: onFailed,
        );
      default:
        onComplete();
    }
  }

  // ── Unified show flow ─────────────────────────────────────────────────────
  // All three show* methods resolve their JSON config and delegate here.

  void _resolveAndShow({
    required BuildContext context,
    required String?
    key, // routeIndex key (route, actionName, or "route/action")
    required List localClick,
    required Map? localFail,
    required int maxFailed,
    required VoidCallback onComplete,
  }) {
    final mainJson = context.read<MainJson>();
    final loaderProvider = context.read<AdLoaderProvider>();

    // An empty list (or an index left over from an older, longer config) used
    // to throw a RangeError and leave the loader overlay stuck on screen.
    if (localClick.isEmpty) {
      loaderProvider.isAdLoading = false;
      onComplete();
      return;
    }
    final int rawIndex = key != null ? (routeIndex[key] ?? 0) : currentAdIndex;
    final int index = rawIndex < localClick.length ? rawIndex : 0;
    final int adTypeIndex = localClick[index];
    final int listMax = localClick.length - 1;
    final v = mainJson.data?['version_config']?[mainJson.version];
    failCounter = 0;

    // Whatever happens first (ad closed, ad failed, timeout) completes the
    // flow exactly once - a late ad finishing after the timeout fired used to
    // call onComplete a second time (double navigation).
    bool finished = false;
    void finish() {
      if (finished) return;
      finished = true;
      loaderProvider.isAdLoading = false;
      timer?.cancel();
      onComplete();
    }

    if (_isInterstitialType(adTypeIndex) &&
        (v?['globalConfig']?['globalInterstitial'] ?? true) == false) {
      loaderProvider.isAdLoading = false;
      onComplete();
      return;
    }
    if (_isRewardedType(adTypeIndex) &&
        (v?['globalConfig']?['globalRewarded'] ?? true) == false) {
      loaderProvider.isAdLoading = false;
      onComplete();
      return;
    }

    // Cooldown: fire onComplete if ad hasn't loaded within overrideTimer seconds.
    final int timeout = v?['globalConfig']?['overrideTimer'] ?? 30;
    timer?.cancel();
    timer = Timer(Duration(seconds: timeout), finish);

    _dispatchAd(
      adTypeIndex: adTypeIndex,
      context: context,
      onLoaded: () => timer?.cancel(),
      onComplete: () {
        indexIncrement(key, listMax);
        finish();
      },
      onFailed: () => _retryAd(
        context: context,
        from: adTypeIndex,
        key: key,
        listMax: listMax,
        localFail: localFail,
        maxFailed: maxFailed,
        onComplete: finish,
      ),
    );
  }

  void _retryAd({
    required BuildContext context,
    required int from,
    required String? key,
    required int listMax,
    required Map? localFail,
    required int maxFailed,
    required VoidCallback onComplete,
  }) {
    if (localFail?[from.toString()] == null) {
      onComplete();
      return;
    }
    if (loopBreaker(maxFailed)) {
      onComplete();
      return;
    }

    final int fallback = localFail![from.toString()];
    _dispatchAd(
      adTypeIndex: fallback,
      context: context,
      onLoaded: () => timer?.cancel(),
      onComplete: () {
        indexIncrement(key, listMax);
        timer?.cancel();
        onComplete();
      },
      onFailed: () => _retryAd(
        context: context,
        from: fallback,
        key: key,
        listMax: listMax,
        localFail: localFail,
        maxFailed: maxFailed,
        onComplete: () {
          timer?.cancel();
          onComplete();
        },
      ),
    );
  }

  // ── Guard helper ──────────────────────────────────────────────────────────

  bool _isInterstitialType(int index) => index == 0 || index == 3;
  bool _isRewardedType(int index) => index == 1 || index == 2 || index == 4;

  bool _blocked(MainJson m, AdLoaderProvider l, VoidCallback onComplete) {
    final v = m.data?['version_config']?[m.version];
    if (!m.isAdsOn || (v?['globalConfig']?['globalAdFlag'] ?? true) == false) {
      l.isAdLoading = false;
      onComplete();
      return true;
    }
    return false;
  }

  // ── Public API ────────────────────────────────────────────────────────────

  void showFullScreen({
    required BuildContext context,
    required VoidCallback onComplete,
  }) {
    final mainJson = context.read<MainJson>();
    final loaderProvider = context.read<AdLoaderProvider>();
    final String? route = ModalRoute.of(context)?.settings.name;
    loaderProvider.isAdLoading = true;

    if (_blocked(mainJson, loaderProvider, onComplete)) return;
    final v = mainJson.data?['version_config']?[mainJson.version];
    final screenConfig = v?['screens']?[route];

    if (screenConfig == null ||
        (screenConfig['localAdFlag'] ?? true) == false) {
      loaderProvider.isAdLoading = false;
      onComplete();
      return;
    }

    _resolveAndShow(
      context: context,
      key: route,
      localClick: screenConfig['localClick'] ?? [],
      localFail: screenConfig['localFail'] ?? {},
      maxFailed: v?['globalConfig']?['maxFailed'] ?? 0,
      onComplete: onComplete,
    );
  }

  void showActionBasedAds({
    required BuildContext context,
    required String actionName,
    required VoidCallback onComplete,
  }) {
    final mainJson = context.read<MainJson>();
    final loaderProvider = context.read<AdLoaderProvider>();
    loaderProvider.isAdLoading = true;

    if (_blocked(mainJson, loaderProvider, onComplete)) return;
    final v = mainJson.data?['version_config']?[mainJson.version];
    final actionConfig = v?['actions']?[actionName];

    if (actionConfig == null ||
        (actionConfig['localAdFlag'] ?? true) == false) {
      loaderProvider.isAdLoading = false;
      onComplete();
      return;
    }

    _resolveAndShow(
      context: context,
      key: actionName,
      localClick: actionConfig['localClick'] ?? [],
      localFail: actionConfig['localFail'] ?? {},
      maxFailed: v?['globalConfig']?['maxFailed'] ?? 0,
      onComplete: onComplete,
    );
  }

  void showScreenActionBasedAds({
    required BuildContext context,
    required String actionName,
    required VoidCallback onComplete,
  }) {
    final mainJson = context.read<MainJson>();
    final loaderProvider = context.read<AdLoaderProvider>();
    final String? route = ModalRoute.of(context)?.settings.name;
    loaderProvider.isAdLoading = true;

    if (_blocked(mainJson, loaderProvider, onComplete)) return;
    final v = mainJson.data?['version_config']?[mainJson.version];
    final screenConfig = v?['screens']?[route];
    final actionConfig = screenConfig?['actions']?[actionName];

    if (screenConfig == null ||
        (screenConfig['localAdFlag'] ?? true) == false ||
        actionConfig == null ||
        (actionConfig['localAdFlag'] ?? true) == false) {
      loaderProvider.isAdLoading = false;
      onComplete();
      return;
    }

    _resolveAndShow(
      context: context,
      key: '$route/$actionName',
      localClick: actionConfig['localClick'] ?? [],
      localFail: actionConfig['localFail'] ?? {},
      maxFailed: v?['globalConfig']?['maxFailed'] ?? 0,
      onComplete: onComplete,
    );
  }
}
