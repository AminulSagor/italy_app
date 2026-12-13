# App Store privacy answers

Last audited: 2026-11-29

These answers cover the iOS app and the third-party SDKs included in its archive. Keep them synchronized with `ios/Runner/PrivacyInfo.xcprivacy` and the public privacy policy whenever data handling or SDKs change.

## Tracking

- **Does this app use data for tracking?** Yes.
- The advertising implementation requests App Tracking Transparency authorization after the UMP consent flow permits ad requests. When authorized, Google AdMob and Meta Audience Network bidding may use IDFA and advertising data for cross-app advertising and measurement.
- Mark **Device ID** and **Advertising Data** as used for tracking. Reconcile Product Interaction, Coarse Location, and any additional advertising-SDK declarations with Xcode's privacy report from the exact archive.
- ATT denial does not block normal app functionality or rewarded-ad eligibility. Ads may still be contextual, limited, or measured without IDFA where permitted.

## Data collected and App Store Connect selections

For each row below, select the data type, all listed purposes, the linked status, and the tracking status shown. The table must be reconciled with the final archive privacy report and the current mediation-partner disclosures before publishing.

| App Store Connect data type | Purposes | Linked to identity | Tracking |
| --- | --- | --- | --- |
| Name | App Functionality; Product Personalization | Yes | No |
| Email Address | App Functionality | Yes | No |
| Phone Number | App Functionality | Yes | No |
| Physical Address | App Functionality | Yes | No |
| Coarse Location | App Functionality; Third-Party Advertising; Analytics | Verify | Verify |
| Emails or Text Messages | App Functionality | Yes | No |
| Photos or Videos | App Functionality | Yes | No |
| Audio Data | App Functionality; Product Personalization | Yes | No |
| Customer Support | App Functionality | Yes | No |
| Other User Content | App Functionality; Product Personalization | Yes | No |
| User ID | App Functionality; Product Personalization; Analytics | Yes | No |
| Device ID | App Functionality; Analytics; Third-Party Advertising; Developer Advertising or Marketing | Yes | Yes |
| Advertising Data | Third-Party Advertising; Developer Advertising or Marketing; Analytics | Yes | Yes |
| Purchase History | App Functionality; Analytics | Yes | No |
| Product Interaction | App Functionality; Product Personalization; Analytics; Third-Party Advertising | Yes | Verify |
| Other Usage Data | App Functionality; Product Personalization; Analytics | Yes | No |
| Crash Data | App Functionality; Analytics | No | No |
| Performance Data | Analytics; App Functionality | Verify | No |
| Other Diagnostic Data | App Functionality; Analytics | Verify | No |
| Other Data Types | App Functionality; Analytics | Yes | No |

Do not select Payment Info when payment details are entered into Apple's purchase sheet and the developer never receives the payment credentials. Purchase History is still collected because the backend stores purchases and entitlements.

Do not select Precise Location, Contacts, Health, Fitness, Browsing History, or Sensitive Info based on the current implementation. Generic CV fields, documents, AI prompts, transcripts, and exam responses are represented by Other User Content. Retained voice recordings are represented by Audio Data.

Live audio/video that is only transmitted to service a call and not retained does not independently count as collection. Stored message attachments, uploaded photos/videos, recordings, and transcripts do count and are declared above.

## Third-party AI disclosure and permission

- On iOS, AI Tutor voice connects directly to Google Gemini for live tutoring, transcripts, session summaries, and language-level evaluation. The iOS AI voice path does not use Pipecat or LiveKit, and the backend rejects the legacy transport for authenticated iOS sessions.
- OpenAI remains in use on iOS for AI Tutor text responses, level-test transcription, language and speech processing, and AI-assisted CV features involving CV text, selected documents or images, and generated or edited content.
- The published legacy Android voice path remains available through Pipecat and may use LiveKit transport plus OpenAI speech recognition, language processing, and speech generation. This Android-only disclosure must remain in the cross-platform privacy policy.
- The app must obtain current, explicit AI data-sharing permission before the backend permits any endpoint that sends data to these providers.
- Users can decline without losing non-AI functionality and can withdraw permission under Settings → AI data sharing.
- Withdrawal immediately stops microphone capture, playback, and the provider socket on that device. The backend invalidates account voice sessions and requests Pipecat worker shutdown. Other signed-in devices revalidate consent every 10 seconds while voice is active; a direct Gemini socket cannot be revoked provider-side by the backend, so cross-device shutdown is bounded by that check rather than claimed as instantaneous.
- UGC moderation uses the server-local keyword filter by default; direct messages and webinar chat are not sent to the OpenAI moderation helper without separate permission.
- Permanent account deletion queues eligible user-owned S3 objects, incomplete or not-yet-confirmed uploads, generated CV assets, and Resume Studio output for durable deletion with automatic retry. Files still shared with other users and narrowly retained report, certificate, or service-record evidence are preserved without retaining ownership by the deleted account.

## SDK audit summary

- Agora RTC: no collected data declared; required-reason APIs for boot time, file timestamps, and disk space are supplied by the SDK manifest.
- Google Sign-In: declares name, email, phone, coarse location, user ID, device ID, other usage data, and other data types. These are covered above.
- Firebase Messaging: declares device ID, other diagnostic data, and other data types. These are covered above.
- Firebase Crashlytics: declares crash data and other diagnostic data. These are covered above; Crashlytics collection is enabled only for release builds.
- Google Mobile Ads and Meta Audience Network mediation: advertising data, device identifiers, coarse location inferred from IP, product interaction, performance, and diagnostics may be collected. ATT governs access to IDFA; UMP governs applicable consent and privacy choices.
- Meta/Facebook Login: iOS login continues to use Limited Login. Advertising mediation is the reason the app-level tracking declaration is now Yes.

## Release check

1. Archive the exact release build in Xcode.
2. In Organizer, select the archive and generate its Privacy Report.
3. Confirm the app manifest is present, tracking is true at app level, and no SDK introduces undeclared data or required-reason APIs.
4. Enter or update the table above in App Store Connect under **App Privacy**, then click **Publish**.
5. Recheck after every SDK upgrade or when adding analytics, ads, marketing attribution, new uploads, or a new data-retention path.
