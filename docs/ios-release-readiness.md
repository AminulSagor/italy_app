# iOS release readiness

Prepared: 2026-11-29

This file is the hand-off checklist for the first advertising-enabled iOS release. It separates verified local or dashboard state from actions that still require an owner, a physical device, or publication approval.

## Release identity

- Branch: `ios` (local branch still tracks `origin/ios-no-ads`; do not merge or push without approval).
- Bundle identifier: `com.shafacode.italirpothe`.
- Apple development team: `YK936M24YF`.
- Version/build in `pubspec.yaml`: `1.0.1+29`. Confirm build 29 has not already been uploaded; increment the build number if it has.
- Deployment target: iOS 15.0.
- Workspace: `ios/Runner.xcworkspace`.
- Scheme/configuration: `Runner`, Archive action `Release`.

## Verified implementation

- Banner and native ads use AdMob ad units with Meta Audience Network bidding configured in AdMob. Rewarded ads use AdMob only.
- Rewarded completion is backend-authoritative: the app creates a reward session, passes the user/session data in AdMob SSV, polls for delayed verification, and rejects duplicate grants.
- Ads are suppressed for premium/ad-free users. Course-detail and video ads are restricted to free-course content.
- UMP consent is refreshed before ads are requested. ATT is requested after the consent flow permits ad requests. ATT denial does not block the application or reward eligibility.
- Advertising initialization begins in an unawaited first post-frame callback after `runApp`; consent, ATT, and SDK operations have timeouts and cannot hold the native splash indefinitely.
- Settings exposes UMP privacy options when required and an inappropriate-ad report route using the existing support flow.
- StoreKit purchase and restore flows remain present. No coupon or external-payment implementation was reintroduced on iOS.
- The experimental three-hour repeated video unlock is configured for three hours but remains disabled in production with `REWARDED_FREE_VIDEO_TIMED_UNLOCK_ENABLED=false`.

## Production advertising configuration

- AdMob app: `ca-app-pub-4284405164744999~4091806050`.
- Rewarded: `ca-app-pub-4284405164744999/5093896531`.
- Banner: `ca-app-pub-4284405164744999/7302303656`.
- Native: `ca-app-pub-4284405164744999/2614063692`.
- Release/Profile include the ignored local `ios/Flutter/AdMobProduction.xcconfig`. It contains the app ID and Base64 `DART_DEFINES` for all three ad-unit IDs. Manual Xcode Archive therefore needs no additional command-line flag.
- Debug builds continue to use Google's official test ad units.
- The production backend allowlist contains both Android and iOS rewarded IDs. The deployment was verified active and healthy after the approved update.
- AdMob and Meta test-device scope is restricted to registered devices. Production users are not targeted by that device scope. Disable Meta test mode before public App Store release after physical-device testing.
- The public App Store listing is `https://apps.apple.com/us/app/italir-pothe/id6789636668`; public metadata reports bundle ID `com.shafacode.italirpothe`, version `1.0.1`, and seller URL `https://www.italirpothe.com`.
- Meta accepted that listing, verified the published Meta app-ads.txt record, and remained `In review` on 2026-11-29.
- AdMob accepted App Store ID `6789636668`, but a fresh app-ads.txt retry on 2026-11-29 still reported a mismatch. AdMob's displayed required record exactly matches the live Google line and the App Store seller URL matches the publication domain. Escalate to AdMob support or retry after another crawler interval rather than changing the correct seller line.
- The European-regulations message `Italir Pothe Android and iOS GDPR Consent` is published for both apps. Both app rows retain `https://www.italirpothe.com/privacy-policy`; Google and Meta are selected ad partners.

## App Store Connect privacy answers

Use `docs/app-store-privacy.md` as the detailed worksheet. Important advertising changes are:

- Tracking: **Yes**.
- Device ID: Third-Party Advertising, Developer Advertising or Marketing, Analytics; linked; used for tracking.
- Advertising Data: Third-Party Advertising, Developer Advertising or Marketing, Analytics; linked; used for tracking.
- Product Interaction, Coarse Location, Performance Data, Crash Data, and Other Diagnostic Data: disclose the applicable advertising/analytics purposes and reconcile linkage/tracking against Xcode's privacy report from the exact archive.
- Preserve all existing non-advertising disclosures for account data, messages, uploads, audio, purchases, AI input, support, diagnostics, and usage data.
- Privacy policy URL: `https://www.italirpothe.com/privacy-policy`.
- Support URL: `https://www.italirpothe.com/contact`.
- Account deletion: `https://www.italirpothe.com/account-deletion`.

Do not publish the App Privacy answers until the exact archive privacy report has been generated and reconciled.

## Age rating worksheet

Answer the current App Store Connect questionnaire from actual content and moderation behavior. At minimum, declare:

- Advertising: present.
- Messaging and Chat: present.
- User-Generated Content: present.
- Contests/rewards: answer from the production feature set.
- Unrestricted Web Access: do not select solely because external privacy/support links open; select only if the app provides unrestricted browsing.
- Mature, sexual, violent, gambling, substance, medical, or other content categories: answer from the actual course/community catalog and ad-content controls, not assumptions.

The Terms require users to be at least 13. If App Store Connect calculates a lower rating, use the available age-rating override so the store presentation does not conflict with the service eligibility rule. Record the reason in the override notes.

## App Review notes draft

> Italir Pothe is an Italian-learning app. Eligible free users may see banner and native advertisements through Google AdMob with Meta Audience Network bidding. Rewarded advertisements use Google AdMob only, and the stated reward is granted only after backend server-side verification. Premium/ad-free users and paid-course content do not receive eligible ads. The app refreshes Google's UMP consent information before requesting ads and requests Apple's App Tracking Transparency permission when appropriate. Denying tracking does not block normal functionality or rewarded-ad eligibility. Users can manage required advertising privacy choices and report inappropriate ads from Settings. StoreKit is used for iOS digital purchases and Restore Purchases is available in Settings/subscription UI. Please use the review account below and open a free course to exercise the two rewarded video gates.

Before submission, append:

- Review username and password supplied by the product owner.
- Any OTP bypass or exact authentication instructions.
- Exact navigation steps to a free course, ad-free subscription, Restore Purchases, and Delete Account.
- A note if advertising inventory is unavailable in the reviewer's region; do not promise guaranteed live fill.

## Release notes draft

> This update brings the complete Italir Pothe experience to iOS, including free learning supported by privacy-aware advertising, optional rewarded features, ad-free subscriptions, purchase restoration, and stability improvements. It also adds advertising privacy controls and a way to report inappropriate ads.

## Website state

The public site exposes Privacy Policy, Terms & Conditions, Contact, and Account Deletion pages. `app-ads.txt` lists the verified Google publisher and Meta seller entries. The corrected policy was deployed in website commit `515b4e2` and the public page returned HTTP 200 with the November 29, 2026 update, including iOS ATT/IDFA, SKAdNetwork, AdMob, Meta bidding for banner/native only, rewarded SSV, and device privacy controls.

## Manual Xcode archive and upload

1. Sign in to App Store Connect manually; the current Safari session returns `authResult=FAILED` and exposes the Apple Account/passkey login screen.
2. Confirm build 29 is unused, then open `ios/Runner.xcworkspace` in Xcode (not `Runner.xcodeproj`).
3. Select scheme `Runner` and destination `Any iOS Device (arm64)` or the generic iOS device destination.
4. In **Product > Scheme > Edit Scheme > Archive**, confirm Build Configuration is `Release`.
5. In the Runner target, confirm bundle identifier `com.shafacode.italirpothe`, team `YK936M24YF`, automatic signing, and the intended App Store distribution profile/certificate.
6. Confirm Marketing Version `1.0.1` and Build `29`, or increment Build if 29 already exists in App Store Connect.
7. Run **Product > Archive**. In Organizer, generate and inspect the privacy report before upload.
8. Validate the archive. Resolve every signing, entitlement, privacy-manifest, and App Store validation error.
9. Choose **Distribute App > App Store Connect > Upload**. Do not select ad-hoc or development distribution.
10. Wait for processing, assign the build to the intended App Store version, complete export-compliance/content-rights questions, and release first to internal TestFlight.

No final archive, IPA, upload, or submission was performed during preparation.

## Physical iPhone/TestFlight checklist

- Fresh install with ATT not determined: confirm UMP is presented first where applicable, then ATT; splash/startup remains responsive.
- Test Allow Tracking and Ask App Not to Track separately. Both paths must reach the app and remain reward-eligible.
- Confirm the registered device receives safe test ads and Ad Inspector can be opened with the configured shake gesture.
- Verify banner/native fill and Meta adapter status in Ad Inspector without clicking production ads.
- Verify every rewarded placement, including both free-video stages; close one early, finish one, background during dismissal, and confirm exactly one backend grant.
- Relaunch while SSV is delayed and confirm recovery/polling grants once without duplication.
- Confirm premium/ad-free and paid-course content show no banner, native, or rewarded gates.
- Buy the sandbox ad-free subscription, relaunch, restore purchases on a second install/device, and verify ads remain suppressed.
- Open Advertising Privacy Options when UMP requires it and submit an inappropriate-ad report.
- Test Delete Account, notifications, audio/video calls, CallKit/PushKit, background audio, Firebase notifications, and Sign in with Apple.
- Inspect device logs for crashes, privacy-manifest errors, SSV failures, adapter failures, or missing configuration.

## Remaining release blockers

1. Wait for Meta's iOS policy review; the dashboard remains `In review`.
2. Resolve AdMob app-ads.txt verification. The latest retry still reports a mismatch even though AdMob's required line, the live file, and the App Store seller domain match. Do not alter the correct seller records; retry later or contact AdMob support with this evidence.
3. Sign in to App Store Connect manually, confirm build-number availability, and enter the prepared privacy, age-rating, review-note, and release metadata.
4. Keep AdMob/Meta test-device configuration during physical TestFlight testing, then disable Meta test mode before public App Store release.
5. Generate Xcode's privacy report from the final archive and publish accurate App Store Privacy answers.
6. Supply reviewer credentials/instructions and complete the physical-device/TestFlight checklist.

## Official references

- Apple App Review Guidelines: https://developer.apple.com/app-store/review/guidelines/
- Apple user privacy and ATT: https://developer.apple.com/app-store/user-privacy-and-data-use/
- Apple privacy manifests: https://developer.apple.com/documentation/bundleresources/privacy-manifest-files
- Apple App Privacy details: https://developer.apple.com/app-store/app-privacy-details/
- Apple account deletion guideline: https://developer.apple.com/help/app-review/guideline-reference/5-1-1-account-deletion/
- Apple age ratings: https://developer.apple.com/help/app-store-connect/reference/app-information/age-ratings-values-and-definitions
- Google Mobile Ads iOS setup and SKAdNetwork list: https://developers.google.com/admob/ios/quick-start
- Google UMP iOS guidance: https://developers.google.com/admob/ios/privacy
- Google Mobile Ads data disclosure: https://developers.google.com/ad-manager/mobile-ads-sdk/ios/privacy/data-disclosure
- Google Meta mediation guide: https://developers.google.com/admob/flutter/mediation/meta
- Google rewarded-ad policy: https://support.google.com/admob/answer/7313578
- Google app-ads.txt guidance: https://developers.google.com/admob/ios/app-ads
