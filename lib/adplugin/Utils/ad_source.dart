/// Which ad a banner or native slot should show.
enum AdChoice { google, applovin, house, none }

/// Picks the ad for a banner or native slot.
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
}) {
  if (screenValue != 0 && screenValue != 1) return AdChoice.none;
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
