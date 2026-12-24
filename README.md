# Xcloud Action

Native macOS client for monitoring GitHub Actions workflows (SwiftUI, SwiftData, macOS 14+).

- App Store: https://apps.apple.com/app/xcloud-action/id6467277650
- Website: https://xcloudaction.com (repo `xcloudaction/xcloudaction-web`)

## Build & test

```bash
xcodebuild test -project "Xcloud Action.xcodeproj" -scheme "Xcloud Action" -only-testing:"Xcloud ActionTests" -destination "platform=macOS" CODE_SIGN_IDENTITY=- CODE_SIGNING_REQUIRED=NO CODE_SIGN_ENTITLEMENTS=
```

Or open the project in Xcode and press ⌘U.

## Release

1. Add an entry to `CHANGELOG.md`, update `fastlane/metadata/` if needed, merge into `main`.
2. Tag `main`: `git tag v1.x.y && git push origin v1.x.y`.
3. `.github/workflows/release.yml` builds, signs and uploads build, texts and screenshots (`fastlane/store/`) through the shared [mac-app-kit](https://github.com/appbieger/mac-app-kit) pipeline. Version comes from the tag, build number is the run number + 100.
4. Submit for review in App Store Connect (manual).

Signing certificates and App Store Connect API key are secrets in the repo's `app-store` environment, set with mac-app-kit's `scripts/set-release-secrets.sh appbieger/xcloudaction-app`. The provisioning profile is fetched with the API key.

## GitHub login

Uses the GitHub OAuth **device flow** with the app's public client ID (no client secret in the app).
"Enable Device Flow" must stay switched on in the OAuth app settings on GitHub.
Tokens are stored in the Keychain.

## App Store screenshots

The release uploads `fastlane/store/en-US/` and replaces the screenshots in App Store Connect. `Scripts/export_screenshots.sh` exports new raw screenshots from the `XCScreenshot` UI tests (needs [xcparse](https://github.com/ChargePoint/xcparse)).

## Support

Bugs and feature requests: [GitHub Issues](https://github.com/appbieger/xcloudaction-app/issues). There is no email support.

## License

The source code is MIT licensed, see [LICENSE](LICENSE). You can build the app yourself for free; the App Store version supports its development.
The name "Xcloud Action" and the app icon are not covered by the MIT License.
