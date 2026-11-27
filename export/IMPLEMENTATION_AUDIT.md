# Italir Pothe Android Advertisement Implementation Audit

## Status

- Flutter branch: `release/android-ads`
- Flutter implementation commit: `30743d2c4b05d18cc82f68e429049bac57f52968`
- Backend branch: `release/android-ads-ssv`
- Backend implementation commit: `14266cc1113c1cd02178e4dd0a924d3ae298e30d`
- Flutter tests: **NOT RUN**
- Flutter analysis: **NOT RUN**
- Android builds: **NOT RUN**
- Backend tests: **NOT RUN**
- Backend builds: **NOT RUN**
- Database migrations: **NOT RUN**
- Device/emulator testing: **NOT RUN**
- Deployment: **NOT RUN**

## Implementation changes

### Flutter

- Re-enabled `MobileAdvertisingPolicy.enabled` while retaining build number 29.
- Preserved the Dio/GetX `hide Response` import fix.
- Centralized Android and iOS banner, native, and rewarded ad-unit selection.
- Added release validation that rejects missing, malformed, or Google test ad-unit IDs.
- Strengthened the existing Gradle release guard for `ADMOB_ANDROID_APP_ID`.
- Added Google UMP consent-information updates, required consent-form display,
  `canRequestAds` gating, safe error handling, and privacy-options support.
- Delayed Google Mobile Ads SDK initialization until UMP permits ad requests.
- Exposed required advertising privacy options under Settings > Privacy & legal.
- Restored backend-controlled native ads, adaptive banners, and rewarded ads.
- Preserved backend `adsEnabled` and verified ad-free entitlement behavior.
- Added SSV `userId` alongside the backend session UUID in `customData`.
- Increased release SSV polling from roughly 30 seconds to roughly 60 seconds.
- Increased the rewarded display/verification operation timeout to five minutes.
- Preserved the Meta Audience Network mediation dependency.
- Documented the unresolved Android advertising-identifier permission decision.

### Backend

- Added a production startup guard for a valid rewarded ad-unit allowlist.
- Requires signed SSV callbacks to include `ad_unit`, `custom_data`,
  `transaction_id`, and `user_id`.
- Verifies the Google signature before trusting those callback fields.
- Rejects signed callbacks from an ad unit outside the configured allowlist.
- Returns the authenticated session owner as `ssvUserId` to bind the mobile SSV
  request to the backend-owned reward session.
- Verifies the signed SSV user ID against the session owner.
- Preserves pessimistic row locking, unique transaction IDs, atomic grants, and
  duplicate-callback idempotency.
- Accepts authoritative signed callbacks after the short client-session expiry,
  within a configurable bounded delay window of 1–168 hours (default 24).
- Preserves stricter expiry/cancellation behavior for non-SSV development grants.

## Modified source files

### Flutter implementation commit

- `android/app/build.gradle.kts`
- `docs/android-advertising-compliance.md`
- `lib/core/bootstrap/app_bootstrap_controller.dart`
- `lib/core/config/mobile_advertising_policy.dart`
- `lib/core/config/mobile_ads_configuration.dart`
- `lib/core/services/banner_ads/banner_ads_service.dart`
- `lib/core/services/mobile_ads/mobile_ads_consent_service.dart`
- `lib/core/services/native_ads/native_ads_service.dart`
- `lib/core/services/rewarded_ads/rewarded_ads_service.dart`
- `lib/features/drawer_features/settings/models/settings_localization.dart`
- `lib/features/drawer_features/settings/settings_controller.dart`
- `lib/features/drawer_features/settings/settings_view.dart`
- `test/core/services/rewarded_ads_service_test.dart`

### Backend implementation commit

- `.env.example`
- `src/rewarded-ads/services/rewarded-ads.service.ts`
- `src/rewarded-ads/services/rewarded-ads.service.spec.ts`

## Required manual configuration

### Android build configuration

Configure a production `ADMOB_ANDROID_APP_ID` in a non-exported project or
user Gradle properties file. Do not commit it to this source package.

Supply these production values to the Flutter release build with
`--dart-define`:

- `ADMOB_REWARDED_ANDROID_ID`
- `ADMOB_BANNER_ANDROID_ID`
- `ADMOB_NATIVE_ANDROID_ID`

All values must belong to the intended production AdMob application. The
release guards reject absent, malformed, sample, or test identifiers.

### Backend configuration

- Set `NODE_ENV=production`.
- Set `ADS_ENABLED` deliberately; do not rely on the fallback.
- Set `NATIVE_ADS_ENABLED` deliberately.
- Set `ADMOB_REWARDED_ALLOWED_AD_UNIT_IDS` to the production rewarded unit ID,
  or a comma-separated allowlist if multiple production rewarded units are used.
- Optionally set `REWARDED_SSV_MAX_DELAY_HOURS` from 1 through 168; default 24.
- Keep `REWARDED_CALL_LIMIT_ENABLED=false` until the compatible client is live
  and the rollout is explicitly approved.
- Configure AdMob SSV to call the production HTTPS endpoint ending in
  `/rewarded-ads/ssv`.
- Confirm the rewarded-ad and lifecycle database migrations are applied before
  deploying this backend code.

### AdMob, Meta, privacy, and Play Console

- Publish the appropriate Google UMP consent message for the served regions.
- Configure the Meta Audience Network mediation/bidding mapping in AdMob.
- Confirm Meta and AdMob accounts, apps, ad units, and payment/approval status.
- Decide whether to keep the manifest removals for `AD_ID` and Android Privacy
  Sandbox permissions. See `docs/android-advertising-compliance.md`.
- Reconcile that decision with the privacy policy and Play Data safety form.

## Manual testing checklist

- Install a debug build using only Google test IDs and a non-production backend.
- Exercise EEA consent-required, consent-not-required, consent-error, and
  previously-stored-consent paths.
- Confirm the privacy-options entry appears only when UMP requires it.
- Confirm revoking consent stops new banner, native, and rewarded requests.
- Confirm backend `ADS_ENABLED=false` suppresses every ad format.
- Confirm an active ad-free entitlement suppresses every ad format while paid
  content and balances remain available.
- Verify adaptive banners load, resize, dispose, and recover across navigation.
- Verify native placements, insertion cadence, scrolling, caching, and disposal.
- Verify Ad Inspector reports the Google and Meta adapters expected in release.
- Verify rewarded load failure, show failure, cancellation, completion, delayed
  SSV, app backgrounding, process restart, and network-loss behavior.
- Confirm no balance, XP, CV credit, call credit, or content unlock is granted
  solely from the mobile `onUserEarnedReward` callback.
- Confirm a valid signed SSV callback grants exactly once.
- Confirm duplicate callbacks are idempotent.
- Confirm wrong signatures, user IDs, session IDs, transaction IDs, and ad-unit
  IDs are rejected.
- Confirm delayed signed callbacks inside the allowed window grant exactly once
  and callbacks outside the allowed window are rejected.
- Confirm ad-free purchase and restore update ad eligibility immediately.
- Verify the final merged manifest and Play Data safety declarations.

## Required manual build steps

1. Configure the production Gradle properties and Dart defines outside source control.
2. Confirm backend environment variables and migration state.
3. Run Flutter formatting verification, analysis, and the focused ad test suite.
4. Run backend linting, unit tests, and database-backed SSV concurrency tests.
5. Run a controlled staging SSV callback using the real AdMob configuration.
6. Build a signed Android release AAB with the three production Dart defines.
7. Inspect the merged Android manifest and dependency/mediation adapter report.
8. Upload only to an internal testing track and complete device testing first.

## Outstanding and unverified items

- No source in this package proves that the AdMob or Meta console configuration
  is complete or approved.
- No source in this package proves that Railway has the required environment
  variables or database migrations.
- The Android advertising-identifier permission decision remains intentionally
  unresolved and requires product/legal/privacy review.
- Real consent-form availability and messages depend on AdMob console setup.
- Real Meta fill and rewarded SSV behavior require network/device testing.
- The source was formatted and reviewed with Git diff checks only.
- **ALL TESTS, ANALYSIS, BUILDS, MIGRATIONS, AND DEPLOYMENTS WERE NOT RUN.**
