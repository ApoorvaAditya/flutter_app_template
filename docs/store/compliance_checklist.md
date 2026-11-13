# Store compliance checklist

What Apple and Google ask for before an app can ship, and where this template
helps. Tick these per app; the template cannot know what your app collects.

## Both stores
- [ ] **Privacy policy URL** (public, covers every data type you collect,
      analytics and crash reporting included). Link it in the stores and in the app.
- [ ] **Account deletion in the app** if users can create an account (Apple
      guideline 5.1.1(v); Google Play policy). Use `AccountDeletionFlow` in
      `packages/app_privacy`: confirmed by typing a phrase, server first, then
      `LocalDataEraser`. Also offer a web link for deletion for Google Play.
- [ ] **Consent where the law requires it** (EU/UK: analytics, marketing,
      personalisation). `ConsentService` defaults to "no"; wire analytics and
      crash reporting to `ConsentSnapshot.allows(...)`.
- [ ] **Permission explanations** are specific and localized
      (`NS*UsageDescription` on iOS; runtime rationale on Android). Request a
      permission only when the feature needs it.
- [ ] **Data deletion/export on request** (GDPR/CCPA) is possible for the data
      you hold on the server.

## Apple
- [ ] **Privacy manifest** (`PrivacyInfo.xcprivacy`): start from
      `docs/store/PrivacyInfo.xcprivacy.template` for the iOS and macOS targets.
- [ ] **App Privacy "nutrition labels"** in App Store Connect match the manifest
      and the SDKs you ship (Sentry, analytics, push).
- [ ] **App Tracking Transparency** prompt (`app_tracking_transparency`) *only*
      if you track users across other companies' apps/sites (ads attribution,
      cross-app identifiers). Not needed for first-party analytics.
- [ ] **Sign in with Apple** if you offer other third-party social logins.
- [ ] **Export compliance** answer (`ITSAppUsesNonExemptEncryption` in
      `Info.plist`); standard HTTPS usually qualifies for the exemption.

## Google Play
- [ ] **Data safety form** matches what the app and its SDKs collect/share.
- [ ] **Target API level** is current (the Flutter template tracks the SDK's
      default; check before each release).
- [ ] **Families / children** programs have extra rules if the app targets
      children.

## Not covered by the template
Legal text, age gating, regional rules (for example DMA, COPPA), ad
consent frameworks (UMP/IAB TCF), and the content of your privacy policy.
