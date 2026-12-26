# Changelog

## 1.2.2 – unreleased
- Offline demo mode: "Try Demo" shows sample projects without a GitHub account (also used by App Review)
- Toolbar button opens the selected project on GitHub
- Fix: projects added by deep link could get lost
- Fix: the project list only showed the first 30 repositories of an account
- Typo fixes on the welcome screen and the Pro hint
- Fix: the failed workflow count in the toolbar was cut off at the right edge

## 1.2.1 – 2026-12-06
- Security: GitHub login via device flow, no client secret shipped in the app
- Security: GitHub tokens stored in the Keychain (existing tokens migrate automatically); exports no longer contain tokens
- Pro status is read from StoreKit on every launch
- Launch at login uses the system `SMAppService`
- Removed dependencies: OAuthSwift, Alamofire, LaunchAtLogin
- Removed unused push notification entitlement

## 1.2.0 – 2024-01-19
- Last release before the project paused
