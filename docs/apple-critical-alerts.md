# Applying for iOS critical alerts

Critical alerts sound even when the iPhone is on silent or Do Not Disturb. Apple grants the
entitlement per app, on request, to apps where an alert can matter for someone's safety. Only
the Apple Developer account holder can apply.

## Where

Apple Developer › Contact › "Request a Critical Alert Notifications Entitlement"
(https://developer.apple.com/contact/request/notifications-critical-alerts-entitlement/).
You need the app's bundle ID (`dev.sconce.sconce` until the real one is chosen) and a short
description. Approval can take a few weeks, so apply before release.

## Suggested text

> **App:** Sconce, a home security camera app for households in India. Customers buy a small
> hub and up to a few outdoor cameras; the app shows live video and alerts them when someone
> comes while they are away.
>
> **Why critical alerts:** The alert tells a person that someone is at their home while it is
> armed (Away or Night), or that a camera has been moved or covered. These are the moments a
> customer most needs to know at once, including at night when the phone is on silent: a person
> at the gate at 2 am, or a camera covered by someone about to break in.
>
> **How we limit them:** Off by default. Each person turns them on for themselves in the app
> ("Break through silent mode") and the app explains what it does first. Only security alerts
> (movement, a person, tampering) and only while the home is armed in Away or Night mode are
> sent as critical; everything else (camera offline, storage, data usage, everyday movement while
> people are home) stays a normal notification. The hub limits repeat alerts from the same
> camera, and people can snooze a camera.
>
> **Volume:** A typical home gets a few armed security alerts a week.

## After approval

1. In Xcode, add the `com.apple.developer.usernotifications.critical-alerts` entitlement to the
   Runner target (an example is in `app/ios/Runner/CriticalAlerts.entitlements.example`), and
   enable it on the app ID in the developer portal; regenerate the provisioning profile.
2. Build with `--dart-define=CRITICAL_ALERTS=true`. The "Break through silent mode" switch then
   appears in Notifications on iPhones and asks iOS for critical-alert permission when turned on.
3. The relay already sends `interruption-level: critical` for these alerts (contract §9).
