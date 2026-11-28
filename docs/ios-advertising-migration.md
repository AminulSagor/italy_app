# iOS advertising migration report

Date: 2026-11-29

## Git preparation

- Android source branch: `main` at `078f760` (`Harden advertising and application startup`). It was pushed to `origin/main` before iOS work began.
- The existing local `ios-no-ads` branch was renamed to `ios` with its history preserved.
- Local `ios` still tracks `origin/ios-no-ads`. The old remote branch was not deleted and the local iOS implementation was not pushed.
- Advertising was migrated selectively. The branches were not merged.
- The iOS coupon-removal commit and the later StoreKit/payment-compliance commits remain in history. No coupon implementation was added by this migration.

## Completed implementation

- Restored banner, native, and rewarded placements from `main`, including free-user eligibility, premium/ad-free suppression, paid-course suppression, server-controlled placement settings, frequency rules, reward amounts, and daily limits.
- Restored the two independent rewarded gates for a free-course video: the initial 0-60% gate and the remaining 40% gate.
- Preserved backend-authoritative SSV verification, delayed callback polling, restart recovery, durable video entitlements, and duplicate reward prevention.
- Kept the three-hour video entitlement server-controlled. The existing backend switches are:
  - `REWARDED_FREE_VIDEO_TIMED_UNLOCK_ENABLED=true`
  - `REWARDED_FREE_VIDEO_UNLOCK_HOURS=3`
- Moved consent and advertising initialization to the first post-frame callback after `runApp`. UMP, ATT, and SDK calls are bounded by timeouts and are detached from startup navigation.
- Added UMP consent refresh on launch, UMP privacy options, ATT permission handling, and Meta advertiser-tracking state synchronization. ATT denial does not deny app functionality or reward eligibility; eligible contextual/rewarded ads can continue without IDFA.
- Added the current Google iOS SKAdNetwork list, including Meta's identifier, and completed the app privacy manifest for advertising/tracking data.
- Added an in-app Settings route for reporting inappropriate or age-inappropriate ads through the existing support flow.
- Updated Meta mediation to `gma_mediation_meta 1.7.2`, which resolves to Google Mobile Ads Mediation Facebook adapter `6.22.1.0` and Meta Audience Network `6.22.1`.
- Preserved StoreKit purchases, restore purchases, calling, Agora, CallKit, PushKit, Firebase, notifications, and background modes.

## Configuration required before release

The production identifiers were verified in AdMob on 2026-11-29. They are stored in the ignored local files `ios/Flutter/AdMobProduction.xcconfig` and `ios/Flutter/AdMobProduction.dart-defines.json`; no production identifier is committed in a tracked configuration file. The checked-in `.example` files document the required shape.

Verified iOS AdMob configuration:

- App ID: `ca-app-pub-4284405164744999~4091806050`
- Rewarded: `ca-app-pub-4284405164744999/5093896531`
- Banner: `ca-app-pub-4284405164744999/7302303656`
- Native advanced: `ca-app-pub-4284405164744999/2614063692`

The release validator rejects missing identifiers and Google's sample identifiers. Debug builds continue to use Google's official iOS test identifiers.

AdMob dashboard verification:

- The iOS app exists with three active ad units. AdMob currently marks it `Requires review` and limits serving until its App Store listing is linked.
- Banner and Native mediation groups are enabled for iOS, target all IDFA states and all countries, and contain AdMob plus active Meta bidding mappings.
- Rewarded has zero mediation groups and remains AdMob-only.
- The rewarded SSV callback was verified successfully and saved as `https://italir-pothe-backend-production.up.railway.app/rewarded-ads/ssv`.
- European regulations has one published message, but it is named `Italir Pothe Android GDPR Consent`; iOS targeting could not be confirmed and must be added or separately published before release.
- No IDFA explainer message exists in AdMob. The native ATT explanation remains implemented in the app; an AdMob IDFA pre-prompt is optional.

Meta dashboard verification:

- Property `Italir Pothe` includes Android and iOS.
- The iOS app has one ad space with exactly two placements: Banner `1654225763019198_1677405364034571` and Native `1654225763019198_1677405524034555`.
- Those placement IDs match the active AdMob mappings.
- No Meta rewarded placement exists.
- Both Meta placements are currently `Idle` until production requests begin.
- The Meta iOS app is missing its App Store URL; add it only after the listing has a valid public URL.

Railway production currently has only the Android rewarded ID in `ADMOB_REWARDED_ALLOWED_AD_UNIT_IDS`. After explicit approval, replace its value with `ca-app-pub-4284405164744999/3401029196,ca-app-pub-4284405164744999/5093896531`. The existing timed-unlock variables are `REWARDED_FREE_VIDEO_TIMED_UNLOCK_ENABLED=false` and `REWARDED_FREE_VIDEO_UNLOCK_HOURS=3`. This is an environment update only; no backend code change or database migration is required.

## External dashboard requirements

1. Create/link the iOS app and three iOS ad units in AdMob.
2. Configure SSV for the iOS rewarded unit to the existing production callback URL and key.
3. Keep the rewarded unit out of Meta mediation groups. Rewarded ads must remain AdMob-only.
4. Enable Meta bidding for only banner and native inventory, map the iOS app/placements, and complete Meta partner/property verification.
5. Add Meta to the AdMob GDPR and applicable US-state privacy-message partner lists, then publish the messages.
6. Publish and verify `app-ads.txt` for both AdMob and Meta sellers.
7. Enable `REWARDED_FREE_VIDEO_TIMED_UNLOCK_ENABLED=true` only when the timed repeat behavior should go live. Keep `REWARDED_FREE_VIDEO_UNLOCK_HOURS=3`.

## Validation performed

- `flutter pub get`: passed.
- `pod install`: passed; 34 Flutter dependencies and 66 pods installed.
- `plutil -lint ios/Runner/Info.plist ios/Runner/PrivacyInfo.xcprivacy`: passed.
- Dart formatting: passed.
- `flutter analyze --no-fatal-warnings --no-fatal-infos`: no errors. The repository still has 215 pre-existing warnings/information diagnostics.
- Focused startup/advertising/ad-free/splash tests: 24 passed.
- `flutter build ios --simulator --debug`: passed and produced `build/ios/iphonesimulator/Runner.app`.
- `flutter build ios --release --no-codesign --dart-define-from-file=ios/Flutter/AdMobProduction.dart-defines.json`: passed and produced an unsigned `build/ios/iphoneos/Runner.app` with the verified production identifiers. No IPA was built.
- Placement enum usage matches `main`: 44 references on each branch.
- Final migration diff contains no coupon additions.

The simulator build reports that `audio_waveforms`, `flutter_facebook_auth`, `flutter_secure_storage`, and `flutter_tts` do not yet support Flutter's Swift Package Manager integration. CocoaPods still works, but these dependencies require monitoring before a future SPM migration.

## Unverified and release blockers

- Production AdMob and Meta dashboard configuration cannot be verified from the repository.
- The deployed backend allowlist, SSV URL/key, timed-unlock switch, and placement settings must be verified manually; the backend was not modified or deployed.
- ATT, UMP regional messages, real ad fill, SSV callbacks, Meta bidding, privacy options, and ad reporting require testing on a physical iPhone with production-like dashboard configuration.
- App Store Connect privacy answers and the public privacy policy must be updated before submission; see `docs/ios-advertising-privacy-update.md`.
- Generate Xcode's privacy report from the final archive and reconcile it with App Store Connect before submission.

## Manual IPA command

After the production xcconfig and identifiers are supplied, the exact manual command is:

```bash
flutter build ipa --release \
  --dart-define-from-file=ios/Flutter/AdMobProduction.dart-defines.json
```

This command was documented but not run.

## Official references

- Google Mobile Ads iOS setup and SKAdNetwork list: https://developers.google.com/admob/ios/quick-start
- Google UMP iOS consent guidance: https://developers.google.com/admob/ios/privacy
- Google Flutter IDFA guidance: https://developers.google.com/admob/flutter/privacy/idfa
- Google Meta mediation guide: https://developers.google.com/admob/flutter/mediation/meta
- Google Mobile Ads data disclosure: https://developers.google.com/admob/ios/privacy/data-disclosure
- Apple user privacy and data use: https://developer.apple.com/app-store/user-privacy-and-data-use/
- Apple privacy manifests: https://developer.apple.com/documentation/bundleresources/privacy-manifest-files
- Apple App Review Guidelines, including 2.5.18: https://developer.apple.com/app-store/review/guidelines/
- Meta advertiser tracking field: https://developers.facebook.com/docs/marketing-api/app-event-api/v2.6
