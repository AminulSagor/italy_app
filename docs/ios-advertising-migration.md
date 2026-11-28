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
- Kept the three-hour video entitlement server-controlled. The verified production backend switches are:
  - `REWARDED_FREE_VIDEO_TIMED_UNLOCK_ENABLED=false`
  - `REWARDED_FREE_VIDEO_UNLOCK_HOURS=3`
- Moved consent and advertising initialization to the first post-frame callback after `runApp`. UMP, ATT, and SDK calls are bounded by timeouts and are detached from startup navigation.
- Added UMP consent refresh on launch, UMP privacy options, ATT permission handling, and Meta advertiser-tracking state synchronization. ATT denial does not deny app functionality or reward eligibility; eligible contextual/rewarded ads can continue without IDFA.
- Added the current Google iOS SKAdNetwork list, including Meta's identifier, and completed the app privacy manifest for advertising/tracking data.
- Added an in-app Settings route for reporting inappropriate or age-inappropriate ads through the existing support flow.
- Updated Meta mediation to `gma_mediation_meta 1.7.2`, which resolves to Google Mobile Ads Mediation Facebook adapter `6.22.1.0` and Meta Audience Network `6.22.1`.
- Preserved StoreKit purchases, restore purchases, calling, Agora, CallKit, PushKit, Firebase, notifications, and background modes.

## Configuration required before release

The production identifiers were verified in AdMob on 2026-11-29. They are stored in the ignored local files `ios/Flutter/AdMobProduction.xcconfig` and `ios/Flutter/AdMobProduction.dart-defines.json`; no production identifier is committed in a tracked configuration file. The checked-in `.example` files document the required shape. The local production xcconfig also supplies Base64 `DART_DEFINES`, so a manual Xcode Release/Profile archive does not depend on a Flutter CLI flag.

Verified iOS AdMob configuration:

- App ID: `ca-app-pub-4284405164744999~4091806050`
- Rewarded: `ca-app-pub-4284405164744999/5093896531`
- Banner: `ca-app-pub-4284405164744999/7302303656`
- Native advanced: `ca-app-pub-4284405164744999/2614063692`

The release validator rejects missing identifiers and Google's sample identifiers. Debug builds continue to use Google's official iOS test identifiers.

AdMob dashboard verification:

- The iOS app exists with three active ad units and is linked to App Store ID `6789636668`. AdMob still marks it `Requires review` with limited serving because its first app-ads.txt verification attempt reported a mismatch. The live seller record exactly matches AdMob's required line and the public App Store metadata declares `https://www.italirpothe.com` as the seller URL, so retry after AdMob's crawler refreshes before changing the file.
- Banner and Native mediation groups are enabled for iOS, target all IDFA states and all countries, and contain AdMob plus active Meta bidding mappings.
- Rewarded has zero mediation groups and remains AdMob-only.
- The rewarded SSV callback was verified successfully and saved as `https://italir-pothe-backend-production.up.railway.app/rewarded-ads/ssv`.
- European regulations has one published message named `Italir Pothe Android and iOS GDPR Consent`. It targets both apps, retains the privacy-policy URL on both rows, and includes Google and Meta as selected ad partners.
- No IDFA explainer message exists in AdMob. The native ATT explanation remains implemented in the app; an AdMob IDFA pre-prompt is optional.

Meta dashboard verification:

- Property `Italir Pothe` includes Android and iOS.
- The iOS app has one ad space with exactly two placements: Banner `1654225763019198_1677405364034571` and Native `1654225763019198_1677405524034555`.
- Those placement IDs match the active AdMob mappings.
- No Meta rewarded placement exists.
- Both Meta placements are currently `Idle` until production requests begin.
- The Meta iOS app is linked to `https://apps.apple.com/us/app/italir-pothe/id6789636668`. Its app-ads.txt ownership check passed and the app is `In review`; Meta states this usually takes less than 72 hours.
- Meta test mode is enabled only for the three registered test devices. It does not target production users. Disable Meta test mode before the public App Store release after device testing is complete, as required by Google's Meta mediation test guidance.

Railway production was updated after explicit approval. `ADMOB_REWARDED_ALLOWED_AD_UNIT_IDS` contains both `ca-app-pub-4284405164744999/3401029196` and `ca-app-pub-4284405164744999/5093896531`. The timed-unlock variables remain `REWARDED_FREE_VIDEO_TIMED_UNLOCK_ENABLED=false` and `REWARDED_FREE_VIDEO_UNLOCK_HOURS=3`. Deployment health was verified active with HTTP 200. No backend code change or database migration was required.

## External dashboard requirements

1. Retry AdMob app-ads.txt verification after its crawler refreshes or escalate to AdMob support. A fresh 2026-11-29 retry still failed, while the store link, public seller domain, live record, and AdMob's displayed required Google seller line match exactly.
2. Keep the verified iOS rewarded SSV callback URL and key unchanged.
3. Keep the rewarded unit out of Meta mediation groups. Rewarded ads are already AdMob-only.
4. Preserve the active Meta bidding mappings for banner and native only; wait for Meta's current app review to complete.
5. Preserve Google and Meta in the published AdMob European-regulations partner list. Review US-state message coverage only if those messages are enabled for this account.
6. Keep the published `app-ads.txt` unchanged while AdMob's crawler refreshes. Meta has verified it; its Google and Meta records match both dashboards.
7. Enable `REWARDED_FREE_VIDEO_TIMED_UNLOCK_ENABLED=true` only when the timed repeat behavior should go live. Keep `REWARDED_FREE_VIDEO_UNLOCK_HOURS=3`.

## Validation performed

- `flutter pub get`: passed.
- `pod install`: passed; 34 Flutter dependencies and 66 pods installed.
- `plutil -lint ios/Runner/Info.plist ios/Runner/PrivacyInfo.xcprivacy`: passed.
- Dart formatting: passed.
- `flutter analyze --no-fatal-warnings --no-fatal-infos`: no errors. The repository still has 215 pre-existing warnings/information diagnostics.
- Focused startup/advertising/ad-free/StoreKit/splash tests: 32 passed.
- `flutter build ios --simulator --debug`: passed and produced `build/ios/iphonesimulator/Runner.app`.
- `flutter build ios --release --no-codesign`: passed and produced an unsigned `build/ios/iphoneos/Runner.app` with the verified production identifiers supplied by the Release xcconfig. No CLI Dart-define flag, archive, or IPA was used.
- Placement enum usage matches `main`: 44 references on each branch.
- Final migration diff contains no coupon additions.

The simulator build reports that `audio_waveforms`, `flutter_facebook_auth`, `flutter_secure_storage`, and `flutter_tts` do not yet support Flutter's Swift Package Manager integration. CocoaPods still works, but these dependencies require monitoring before a future SPM migration.

## Unverified and release blockers

- AdMob still marks the iOS app `Requires review` pending successful app-ads.txt verification and review. Meta is `In review` pending its policy decision.
- The AdMob UMP European-regulations message is published for both Android and iOS with Google and Meta selected.
- ATT, UMP regional messages, real ad fill, SSV callbacks, Meta bidding, privacy options, and ad reporting require testing on a physical iPhone with production-like dashboard configuration.
- The corrected public privacy policy is live. App Store Connect still requires manual sign-in and the prepared privacy answers must be entered before submission.
- Generate Xcode's privacy report from the final archive and reconcile it with App Store Connect before submission.

## Manual IPA command

The production xcconfig and identifiers are supplied locally. A CLI fallback command is:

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
