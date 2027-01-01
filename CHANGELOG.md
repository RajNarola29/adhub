## 0.2.14

* Feat: `globalConfig.bannerSource` / `nativeSource` accept `"rotation"`, which steps through `bannerRotation` / `nativeRotation` (a list of `"google"`, `"applovin"`, `"house"`, `"none"`) across all screens. Older versions treat `"rotation"` as `"perScreen"`.
* Feat: house ads can promote more than apps. An entry with `"type"` set to `"website"`, `"youtube"`, `"video"` or `"discord"` shows no star rating. A missing `type` means `"app"`.
* Change: an app entry with no `rating` (or an empty one) now shows no stars instead of 4.5.
* Fix: a `rating` above 5 crashed the house ad widget. It is now limited to 0-5.

## 0.2.13

* Feat: `globalConfig.bannerSource` and `globalConfig.nativeSource` can force every screen's banner / native ad to `"google"`, `"applovin"` or `"house"` (house ads only, no Google or AppLovin request). Missing, `"perScreen"` or an unknown value keeps the old behaviour, so existing configs and older panel versions are unaffected. `globalBanner` / `globalNative` = `false` still turns the ad type off and wins over the source. A screen set to no ad stays empty, and a forced Google / AppLovin ad that fails to load still falls back to a house ad as before.
* Tests: added unit tests for the new source resolver (`test/ad_source_test.dart`).

## 0.2.12

* Feat: setting `globalConfig.rateUsTimer` to `-1` in the version config turns the rate-us timer off completely (no timer, no dialog). Missing value still defaults to 30 seconds.
* Chore: Bumped dependencies to latest - `firebase_core` ^5.3.0, `firebase_messaging` ^17.2.0, `flutter_local_notifications` ^23.2.0, `google_mobile_ads` ^9.3.0, `onesignal_flutter` ^5.9.1, `flutter_svg` ^2.6.0, `permission_handler` ^13.1.1, `provider` ^6.1.6.
* Chore: Android - `play-services-ads` 25.6.0, AppLovin adapter 13.7.1.0, Meta adapter 6.22.1.0, Unity adapter 4.22.0.0 and `unity-ads` 4.22.0.
* Chore: iOS - Swift Package Manager adapters AppLovin 13.7.100, Meta 6.22.101, Unity 4.22.000; podspec version synced to 0.2.12.

## 0.2.11

* Chore: Bumped dependencies to latest - `firebase_core` ^5.2.0, `firebase_messaging` ^17.1.0, `flutter_local_notifications` ^23.0.2, `google_mobile_ads` ^9.2.0, `onesignal_flutter` ^5.8.0, `flutter_svg` ^2.4.0, `flutter_hooks` ^0.21.4.
* Chore: Android - AppLovin mediation adapter 13.7.0.0 (other Android ad SDKs were already latest).
* Chore: iOS - Swift Package Manager adapters AppLovin 13.7.000 and Meta 6.22.100 (Unity 4.21.000 already latest); podspec version synced to 0.2.11.

## 0.2.10

* Chore: Bumped dependencies - `dio` ^5.11.1, `firebase_core` ^4.15.0, `firebase_messaging` ^16.7.0, `flutter_local_notifications` ^22.3.1, `onesignal_flutter` ^5.7.0 (iOS minimum is now 15.0, which adhub already required), `package_info_plus` ^10.2.2, `permission_handler` ^13.0.2, `shared_preferences` ^2.5.6, `url_launcher` ^6.3.3.
* Chore: Android ad SDKs - `play-services-ads` 25.5.0, AppLovin adapter 13.6.4.2, Meta adapter 6.22.0.1, Unity adapter 4.21.0.0 and `unity-ads` 4.21.0.
* Fix: a startup error after the config download (bad JSON, missing keys) escaped as an unhandled error and left the app on a blank screen. It now shows the usual "Network Issue" dialog with Retry. A non-200 or empty response and a JSON body served as `text/plain` are handled the same way.
* Fix: a config without `adNetwork` or `ad_config` threw during ad setup and the app never continued. Ad setup is now null-safe and the app always continues, with ads switched off if setup failed.
* Fix: full-screen ads - an empty `localClick` list or an index left over from an older config threw a RangeError and left the loader overlay up. `onComplete` could also fire twice when an ad finished after the timeout. It now completes exactly once, and the retry counter resets for every flow.
* Fix: rewarded and rewarded-interstitial ads disposed the ad while it was still on screen, and `onComplete` could run twice with `rewardOverRide`. They now dispose on dismiss and complete once.
* Fix: AppLovin interstitial and rewarded ads never reported a display failure, so the loader overlay stayed up forever. They now call `onFailed`.
* Fix: Google banner ads were never disposed when the screen closed (leak); banner, native and AppLovin widgets no longer touch state after being disposed, and the AppLovin banner/native no longer call `onFailed` while building.
* Fix: `AdhubFcm.initialize()` stayed marked as initialized after a failure, so FCM stayed off until the next app restart. A later call can now retry.
* Docs: README now lists the Android and iOS requirements and the `compileSdk` override older plugins need; `pubspec.yaml` has a `repository` link.
* Tested: Flutter 3.47.0 with Android Gradle Plugin 9.4.1, Gradle 9.8.0, Kotlin 2.4.20 (debug apk and release bundle) and iOS 15+ (release build), inside the Brawl Tools app.
* Fix: all `use_build_context_synchronously` analyzer warnings (context is now read before awaits or re-checked after them). `Ads.dart` keeps its file name so existing imports keep working.

## 0.2.9

* Feat: House ad entries now support an optional `cta` field to override the action-button label (e.g. `"VISIT"`, `"PLAY"` for a website promo). Falls back to the existing `GET`/`INSTALL` (banner) and `GET APP`/`INSTALL APP` (native) device defaults when absent.
* Change: `HouseAdManager` no longer filters house ad entries by device platform. Each app's remote config is already platform-scoped, so the per-entry `platform` field was redundant; it is retained in the JSON for panel-side identification only. Entries are now filtered on `enabled` alone and rotated round-robin as before.
* Chore: Bumped `firebase_core` to `^4.14.0` (from `^4.13.0`) and `firebase_messaging` to `^16.6.0` (from `^16.5.0`) - patch/minor updates, no breaking API changes.

## 0.2.8

* Chore: Bumped `google_mobile_ads` to `^9.1.0` (from `^9.0.0`) - purely additive on the Dart side (Ad Preloading APIs, `ConsentRequestParameters.setConsentSyncId()`, `RequestConfiguration.ageRestrictedTreatment`, `AdManagerBannerAd.isMounted`), no breaking API changes. Bumps the underlying native SDKs to Google Mobile Ads 25.4.0 (Android) and 13.7.0 (iOS).

## 0.2.7

* Chore: Bumped Android toolchain (AGP 9.3.1, Gradle 9.7.1, Kotlin 2.4.10, `compileSdk` 37, Java 21) and AppLovin/Unity mediation adapters to latest. Consuming apps now need `compileSdk >= 37` and JDK 21.
* Fix: `ios/adhub.podspec`'s version was stuck at `0.2.3` for three releases, out of sync with `pubspec.yaml`. Now kept in sync.
* Fix: consuming apps on Flutter 3.47+/Xcode 26+ may hit iOS build failures unrelated to any dependency version - deployment target below 15.0, dynamic `use_frameworks!` conflicting with AppLovin/Meta/Unity's static xcframeworks, OneSignal's SPM+CocoaPods double-embed, and Xcode 26's stricter explicit-module header checks against Google Mobile Ads. See commit `ffb89d9` for the exact fixes.
* Fix: `android/build.gradle.kts` applied the Kotlin Gradle Plugin via the legacy `id("kotlin-android")` alias, which Flutter now warns "will cause build failures in future versions of Flutter." Switched to the fully-qualified `id("org.jetbrains.kotlin.android")`.

## 0.2.6

* Fix: Android notification tray icon now uses `@drawable/ic_stat_notify_default` instead of `@mipmap/ic_launcher`. Android strips all color from the tray icon and reads only the alpha channel, so a full-color launcher icon rendered as a solid white blob on stock/near-stock Android (confirmed on Motorola) or, on some OEM skins like Samsung One UI, silently fell back to showing the full-color app icon instead - neither is correct. Every consuming app must now provide its own `ic_stat_notify_default` drawable (white silhouette, transparent background, at `drawable-{m,h,xh,xxh,xxxh}dpi`) and a matching `com.google.firebase.messaging.default_notification_icon` meta-data entry in its own `AndroidManifest.xml` - mirrors the convention OneSignal itself used (`ic_stat_onesignal_default`).

## 0.2.5

* Fix: `HouseNativeAd` (the self-promo fallback shown when a Google/AppLovin native ad fails to load) now matches `GoogleNative`/`ApplovinNative` styling - uses `margin ?? MainJson.nativeMargin` (previously a hardcoded `EdgeInsets.all(10)`, ignoring both the app-wide default and any per-slot override) and `MainJson.nativeColor`/`nativeBorderColor` at radius 6 (previously its own theme-brightness-derived colors at radius 12). Intentionally still excludes the "Ad" badge and the 270-402 height constraint used by the other two, since its own icon+title+stars+description+button layout doesn't fit that.
* Fix: `HouseNativeAd`'s title/description text and logo asset could render as white-on-white in a dark-themed app - their light/dark choice was driven by `Theme.of(context).brightness` (the app's ambient theme) instead of the card's actual background color (`MainJson.nativeColor`, which defaults to white independent of app theme). Now derived via `ThemeData.estimateBrightnessForColor(MainJson.nativeColor)` so text always contrasts against the real background.

## 0.2.4

* Fix: `android/build.gradle.kts`'s `kotlinOptions { jvmTarget = ... }` block used the deprecated Kotlin Gradle Plugin DSL, which newer Kotlin/AGP toolchains (as found rolling this out to a consuming app) treat as a hard build error, not just a warning - `flutter build apk` failed entirely with "'var jvmTarget: String' is deprecated". Replaced with the modern `kotlin { compilerOptions { jvmTarget.set(JvmTarget.JVM_17) } }` DSL.

## 0.2.3

* Fix: AppLovin interstitial/rewarded/banner loaders no longer crash when `applovin_fullscreen`/`applovin_reward`/`applovin_banner` is missing from an app's remote config - they now fail gracefully via `onFailed()` instead of force-unwrapping a null ad unit ID into the native SDK.
* Feat: AppLovin Native ad support - new `ApplovinNative` widget (`ad_config.applovin_native`), wired into the `NativeAd` dispatcher as `screenConfig['native'] == 1`, alongside the existing Google (`0`) option. Matches `GoogleNative`'s visual styling (`MainJson.nativeColor`/`nativeBorderColor`/`nativeMargin`, rounded border, "Ad" badge) so native ads look identical regardless of which network served them. Falls back to the House Ad system on load failure, same as every other AppLovin/Google ad widget.
* Fix: AppLovin banner/native ad views no longer mount before `AppLovinMAX.initialize()` completes - new `AppLovinInit` (mirroring `GoogleInit`'s `ready` Completer) is now awaited by all 4 AppLovin loaders, fixing an "Attempted to load ad before SDK initialization" failure.
* Fix: `ApplovinBanner` rendered at zero height until its ad loaded, but `MaxAdView` (a platform view) only starts loading once it has real layout constraints - it could never load. Now renders at full banner height as soon as the SDK is ready.
* Chore: adhub is now a real Flutter plugin (was pure-Dart) - added `android/build.gradle.kts` (declares AppLovin/Meta/Unity AdMob mediation adapters + `play-services-ads`), `android/src/main/AndroidManifest.xml`, `android/src/main/kotlin/com/adhub/adhub/AdhubPlugin.kt`, `ios/adhub.podspec` (declares `GoogleMobileAdsMediationAppLovin`/`Facebook`/`Unity` pods, iOS 15.0+), `ios/Classes/AdhubPlugin.swift`, and registered both platforms under `flutter.plugin.platforms` in `pubspec.yaml`. Required so consuming apps' AdMob mediation can actually route to AppLovin/Meta/Unity as bidding/waterfall sources.

## 0.2.2

* Fix: `AdhubFcm.initialize()` and `maybeReRequestPermission()` no longer block app startup - Firebase init, the notification permission prompt, and topic subscriptions used to be awaited before the app's content was shown, adding 1.5-2s to every launch. They now run non-blocking in the background, mirroring the existing `GoogleInit`/`AppLovinMAX` pattern.

## 0.2.1

* Fix: `AdhubFcm.enableNotifications()` and `AdhubNotifications.enableNotifications()` now actually check and request OS notification permission instead of assuming it was already granted - if the OS already refused before, shows adhub's existing settings-deeplink dialog. Both now return `Future<bool>` (previously `Future<void>`) reporting whether the user actually ended up opted in.

## 0.2.0

* Feat: Firebase Cloud Messaging (FCM) support via a new `firebaseOptions` param on `Adhub` - FCM is now the primary push channel, with OneSignal kept installed as a fallback for apps not yet configured with Firebase. Handles topic subscription (broadcast + per-app), foreground/background message display, notification tap deep-linking, and a re-ask flow for denied OS notification permission.
* Feat: Native ad styling is now centralized - `Adhub`/`MainJson` expose `nativeBorderColor` and `nativeMargin` (alongside the existing `nativeColor`), and `GoogleNative` now renders a rounded border plus a unified "Ad" badge overlay for both Android and iOS.
* Feat: `NativeAd` accepts an optional per-call `margin` override on top of the app-wide `MainJson.nativeMargin` default.
* Breaking: `AdhubNotifications.isOptedIn`, `enableNotifications()`, and `disableNotifications()` are now `Future`-based (previously synchronous) since they may need to check/update FCM topic subscription state.
* Fix: `GoogleNative`'s loaded native ad is now disposed on widget unmount - previously leaked native ad memory every time a native ad slot recycled (e.g. inside a `ListView.builder`).
* Chore: Added `firebase_core`, `firebase_messaging`, `flutter_local_notifications`, and `permission_handler` dependencies; upgraded `onesignal_flutter` to ^5.6.7.

## 0.1.3

* Chore: Upgraded dependencies - `dio` to ^5.10.0, `package_info_plus` to ^10.2.0, `onesignal_flutter` to ^5.6.4.

## 0.1.2

* Chore: Upgraded dependencies - `google_mobile_ads` to ^9.0.0, `applovin_max` to ^4.6.4, `app_tracking_transparency` to ^2.0.7, `onesignal_flutter` to ^5.6.2.

## 0.1.1

* Fix: House ad banner and native text styles no longer inherit the host app's theme (shadows, fonts, etc.) — ads now look consistent across all apps.

## 0.1.0

* Feat: House ads system — show your own apps as fallback banner and native ads when real ads fail.
* Feat: SVG branding (logo + name) in house ad widgets with dark/light mode support.
* Fix: Banner and native ads now load correctly on the home screen.
* Fix: Several stability improvements and crash fixes.
* Improvement: All dialogs now support dark and light theme automatically.
* Docs: Added Google AdMob test IDs for Android and iOS to README.

## 0.0.16

* Fix: Implemented Google UMP (User Messaging Platform) consent flow before MobileAds initialization — resolves AdMob "Consent requirement: No CMP" and "Low coverage" policy violations.
* Fix: ATT (App Tracking Transparency) on iOS now runs before UMP consent and MobileAds init — correct order per Google's guidelines.
* Chore: Removed duplicate ATT request from the post-init callback; ATT is now handled exclusively in `BaseClass.initAdNetworks`.
* Fix: OneSignal notification permission is now requested only once — if the user taps "Don't Allow", the prompt will not appear again on subsequent launches.
* Fix: Tapping "Rate" on Android now opens the Play Store listing directly when the in-app review API is unavailable (debug build, quota exhausted, etc.).

## 0.0.15

* Fix: App Tracking Transparency (ATT) dialog now reliably appears on the very first launch on iOS.
* Fix: ATT request is now made **before** OneSignal notification permission to avoid iOS silently dropping the dialog when two system permission prompts collide.
* Fix: Added `trackingAuthorizationStatus` check — ATT is only requested when status is `notDetermined`, preventing unnecessary calls on subsequent launches.
* Improvement: Added a 500ms settle delay before presenting the ATT dialog to ensure the root view is fully rendered when iOS shows the prompt.

## 0.0.14

* Refactor: Extracted all dialog UI definitions into a centralized utility class `AdhubDialogs` to improve maintainability and reduce main file size.
* Optimization: Replaced legacy inline dialog functions with clean calls to static utility methods.

## 0.0.13

* Documentation: Simplified README and updated installation instructions.
* Fix: Quick fixes and stability improvements.

## 0.0.12

* Removed unused `get` package dependency to reduce package size.

## 0.0.11

* Cleaned up console output by removing unnecessary `print()`, `debugPrint()`, and `Logger` statements throughout the package.
* Removed `logger` package dependency.
* Upgraded dependencies to latest versions (`google_mobile_ads: ^8.0.0`, `package_info_plus: ^10.1.0`, `onesignal_flutter: ^5.5.1`).

## 0.0.10

* Fix: Added `GoogleInit.ready` Completer — all Google ad loaders now await AdMob init before loading. Splash screen ads now work correctly with non-blocking startup.

## 0.0.9

* Performance: `MobileAds.instance.initialize()` is now non-blocking to eliminate 2-3 second startup delay caused by waiting for all mediation adapters (including AppLovin) to finish.

## 0.0.8

* Performance: `AppLovinMAX.initialize()` is now non-blocking (fire-and-forget) to eliminate 4-5 second startup delay.
* Fix: Added null-safe `?? false` check on `appLovin` ad network flag to prevent crashes when the key is missing.

## 0.0.7


* Hotfix: Prevented a crash inside `initAdNetworks` by checking the app version and checking for forced update explicitly before execution.

## 0.0.6

* Hotfix: resolved a compilation error by ensuring `<bool>` return type safety on OneSignal's `isOptedIn` method.

## 0.0.5

* Added fallback logic to show the update dialog with `appUrl` if the specified app version isn't found in JSON.
* Optimized `RateUs` dialog to not repeatedly show in the same session after the user interacts with it.
* Added `AdhubNotifications` utility class to easily allow developers to toggle OneSignal push notifications on and off for the end-user.
* Upgraded underlying package dependencies to the newest stable versions.

## 0.0.4

* Major refactor of `Ads` singleton (reduced 1200+ lines of duplicate code).
* Unified ad type indexing (0: Google Inter, 1: Google Rewarded, 2: Google Rewarded Inter, 3: AppLovin Inter, 4: AppLovin Rewarded).
* Added AppLovin Rewarded ad support.
* Added descriptive logging for ad lifecycle events.
* Removed `GlobalBannerAd` (logic unified into screen-level banners).

## 0.0.3

* Added multi-platform support (Android & iOS).
* Stability improvements and bug fixes.

## 0.0.2

* TODO: quick fixes.

## 0.0.1

* TODO: Describe initial release.