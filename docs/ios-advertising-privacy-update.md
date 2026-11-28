# iOS advertising privacy update

Date: 2026-11-29

## Published policy review

The repository points to the published policy at https://www.italirpothe.com/privacy-policy. The live policy reviewed on 2026-11-29 states an effective date of 2026-07-23 and an update date of 2026-11-19.

Section 2.13 already describes advertising/rewarded-ad information, IP address, device/network information, ad interactions, diagnostics, and consent choices. It is incomplete for this iOS release because it identifies only Android advertising identifiers and does not clearly name Apple IDFA/ATT, SKAdNetwork, Google AdMob, Meta Audience Network bidding, the relevant third-party sharing, or the in-app inappropriate-ad reporting path.

Do not publish this draft automatically. Legal/product owners must approve it and update the live page before App Store submission.

## Proposed replacement/addition for the policy

### Advertising and rewarded ads

Free users may see banner and native advertisements and may choose, or in clearly identified free-content flows be asked, to watch a rewarded advertisement for the stated benefit. Premium users, users with an active ad-free entitlement, and paid-course content do not receive advertisements where those exclusions apply.

We use Google AdMob to provide banner, native, and rewarded advertisements. Meta Audience Network may participate through bidding for banner and native advertisements only. Rewarded advertisements are served through AdMob and are verified by our server before a reward or access entitlement is granted.

Depending on your device, region, consent choices, and the advertising provider, these services may process IP address and coarse location derived from IP address; device, application, or advertising identifiers; advertisements viewed; interactions with advertisements and the app; consent and privacy signals; fraud-prevention information; crash logs; performance data; and other diagnostics. On iOS, the Identifier for Advertisers (IDFA) is available only when you authorize tracking through Apple's App Tracking Transparency prompt. Apple SKAdNetwork may be used for privacy-preserving attribution.

Where required, Google's User Messaging Platform asks for consent and provides privacy choices. You can revisit available advertising privacy choices from Settings. Declining App Tracking Transparency does not prevent normal app use, does not remove eligibility for a rewarded benefit after successful ad verification, and does not prevent contextual advertisements that do not use IDFA.

For a free-course video, the initial portion and remaining portion are separate rewarded gates. When the timed-unlock feature is enabled, each successfully verified gate remains unlocked for three hours for that user and video stage. After it expires, the same gate may require another rewarded advertisement. Other rewarded placements follow their separately stated frequency, reward, and daily-limit rules.

You can report an inappropriate or age-inappropriate advertisement from Settings > Report inappropriate ad. Include a screenshot and the approximate time of the advertisement when possible so we can investigate with the provider.

Google and Meta process information under their own privacy terms. Add direct links to the current Google Privacy Policy, Google's advertising controls, Meta Privacy Policy, and Meta ad preferences when publishing this section.

## Proposed App Store Connect privacy answers

These answers cover the advertising SDKs only and must be combined with the app's existing Firebase, authentication, calling, payments, analytics, and content disclosures.

- Tracking: **Yes**. ATT is requested and Meta's privacy manifest declares tracking domains.
- Device ID: used for third-party advertising, developer advertising/marketing, and analytics; linked to the user; used for tracking when ATT is authorized.
- Advertising Data: used for third-party advertising, developer advertising/marketing, and analytics; linked to the user; used for tracking.
- Product Interaction: used for advertising and analytics; linked to the user; normally not independently marked as tracking unless the final privacy report indicates otherwise.
- Coarse Location: derived from IP address and used for advertising/analytics; verify the final SDK configuration and privacy report before marking linkage/tracking.
- Crash Data and Other Diagnostic Data: used for analytics, app functionality, and advertising SDK reliability; generally not linked according to SDK manifests, but verify the final privacy report.
- Performance Data: may be user-associated and used for analytics/advertising according to Google's disclosure; verify linkage against the generated Xcode privacy report.

Google explicitly states that developers remain responsible for accurate disclosure, especially when mediation is used. Recheck the answers whenever SDK or mediation versions change.

## Proposed App Review notes

> The app displays advertisements only to eligible free users. Banner and native ads use Google AdMob with Meta Audience Network bidding mediation; rewarded ads use AdMob only and rewards are verified by our server. Premium/ad-free users and paid-course content are suppressed according to backend eligibility. UMP consent is refreshed on launch. ATT is requested only after consent permits ad requests; denying ATT does not block app functionality or reward eligibility and ads can operate without IDFA. Users can revisit required privacy options in Settings and report inappropriate or age-inappropriate ads at Settings > Report inappropriate ad. Debug builds use Google's official test ad units. Production identifiers are injected only in release configuration. Please use the supplied review account and the documented free-content placements to test ads and rewards.

Add the actual reviewer account, navigation steps, and production/test environment notes before submission.

## Official sources

- Google Mobile Ads data disclosure (SDK 13.12.0): https://developers.google.com/admob/ios/privacy/data-disclosure
- Google UMP iOS guidance: https://developers.google.com/admob/ios/privacy
- Google Meta mediation guidance: https://developers.google.com/admob/flutter/mediation/meta
- Apple privacy/data use and ATT: https://developer.apple.com/app-store/user-privacy-and-data-use/
- Apple App Review Guideline 2.5.18: https://developer.apple.com/app-store/review/guidelines/
- Meta advertiser tracking field: https://developers.facebook.com/docs/marketing-api/app-event-api/v2.6
