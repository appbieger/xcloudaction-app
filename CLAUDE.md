# Xcloud Action – notes for maintainers

Goal: **low maintenance + portfolio**. Prefer deleting code and dependencies over adding them.
Remaining packages: swiftui-cached-async-image, MacControlCenterUI (pulls in MenuBarExtraAccess). Don't add new ones without a strong reason.

- Branching: short branches off `main` named as below, release by tag `vX.Y.Z` (see README).
- Build/test: see README. CI (`.github/workflows/macos.yml`) runs unsigned: `main` on our own Mac mini runner (`mac-mini-public`), pull requests on GitHub-hosted macOS runners.
- A SwiftLint build phase runs `swiftlint --autocorrect` when SwiftLint is installed; it can touch unrelated files – check `git status` after building.
- Networking: `XCConnectorGithub.get(_:_:token:session:)` on `URLSession`. GitHub error bodies are mapped to `GitHubError` in `processSpecialError`.
- Tokens: `XCServerAccount.accessToken` (Keychain). The SwiftData column `token` only holds a marker or a legacy plaintext token – never read it directly.
- Pro status: `MainViewCont.isPro` is in-memory, set by `subscriptionStatusTask` in `Xcloud_ActionApp`.
- Yearly routine after WWDC: build with the new Xcode, test on the new macOS, ship an update.

## appbieger Mac app standards

Follows https://github.com/appbieger/mac-app-kit/blob/v1/STANDARDS.md only where listed here (legacy app, low upkeep):

- Adopted: the **Principles** for every change (keep it simple; for logic, data, and bug fixes write the failing test first), MIT source code, Keychain for credentials, branch names `<prefix>/<description>` (`bugfix/`, `feature/`, `doc/` …), App Store texts in `fastlane/metadata/` (see `fastlane/README.md`), release through the shared fastlane pipeline (`release.yml`, `fastlane/Fastfile`), support via GitHub Issues only.
- Not adopted: shared `tests.yml` (needs signing; our unsigned `macos.yml` is enough), String Catalog DE/EN, snapshot tests, user guides, screenshot pipeline, ADRs for past decisions.
- Demo mode: an account with token `XConnectorDemo.token` is answered offline by `XConnectorDemo` (guards in `XCConnectorGithub`). "Try Demo" buttons and App Review use it.
