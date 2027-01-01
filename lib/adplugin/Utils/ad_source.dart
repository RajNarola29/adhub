/// Which ad a banner or native slot should show.
enum AdChoice { google, applovin, house, none }

const _rotationSteps = {
  'google': AdChoice.google,
  'applovin': AdChoice.applovin,
  'house': AdChoice.house,
  'none': AdChoice.none,
};

/// Where each rotation has got to. Banner and native count separately, across
/// all screens, and start again when the app restarts.
class AdTurns {
  static int _banner = 0;
  static int _native = 0;

  static int nextBanner() => _banner++;
  static int nextNative() => _native++;
}

/// Picks the ad for a banner or native slot.
///
/// With `"rotation"`, the slot takes the next step of [rotation]
/// (`bannerRotation` / `nativeRotation`: a list of `"google"`, `"applovin"`,
/// `"house"` or `"none"`), repeating from the start. [nextTurn] is called only
/// when a step is really used, so screens with no ad never use up a turn.
/// Unknown steps are skipped; an empty list means "follow the screen".
///
/// [globalSource] is `globalConfig.bannerSource` / `globalConfig.nativeSource`:
/// `"google"`, `"applovin"` or `"house"` force that ad on every screen that
/// shows this ad type. Anything else (missing, `"perScreen"`, a typo, an old
/// config) means "follow the screen", which is how adhub always worked.
///
/// [screenValue] is the screen's own `banner` / `native` number
/// (0 = Google, 1 = AppLovin, anything else = no ad). A screen set to no ad
/// stays empty even when a source is forced, so the global setting only
/// changes WHICH ad shows, never WHERE ads show.
AdChoice resolveWidgetAdChoice({
  required Object? globalSource,
  required Object? screenValue,
  Object? rotation,
  int Function()? nextTurn,
}) {
  if (screenValue != 0 && screenValue != 1) return AdChoice.none;
  if (globalSource == 'rotation' && rotation is List && nextTurn != null) {
    final steps = [
      for (final step in rotation)
        if (_rotationSteps.containsKey(step)) _rotationSteps[step]!,
    ];
    if (steps.isNotEmpty) return steps[nextTurn() % steps.length];
  }
  switch (globalSource) {
    case 'google':
      return AdChoice.google;
    case 'applovin':
      return AdChoice.applovin;
    case 'house':
      return AdChoice.house;
    default:
      return screenValue == 0 ? AdChoice.google : AdChoice.applovin;
  }
}
