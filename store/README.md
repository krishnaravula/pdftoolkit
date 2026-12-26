# Play Store assets

Prepare the following before submitting to Google Play:

## Required

- **App name (device):** PDF Tools
- **Play Store title (≤30 chars):** See [play_listing.md](play_listing.md) — e.g. `PDF Tools: Merge & Scan`
- **Short / full description:** See [play_listing.md](play_listing.md)
- **Support email:** `Env.supportEmail` in `lib/core/config/env.dart` (configured)
- **Privacy policy URL:** Host `docs/privacy_policy.md` and set `Env.privacyPolicyUrl` before release
- **App icon:** `store/app_icon_v2.png` — full-color launcher source
- **Adaptive foreground:** `store/app_icon_foreground_v2.png` — transparent foreground source
- **Previous icon:** `store/app_icon.png` — retained as a rollback asset
- **Feature graphic:** 1024 x 500 px (create in Play Console or design tool)
- **Phone screenshots:** Capture each tool flow on a device or emulator (min. 2, recommend 4–8)

## Build release bundle

For GitHub Actions, add these secrets to the `android-release` environment:

- `ANDROID_UPLOAD_KEYSTORE_BASE64` — base64-encoded Play upload keystore
- `ANDROID_UPLOAD_STORE_PASSWORD`
- `ANDROID_UPLOAD_KEY_ALIAS`
- `ANDROID_UPLOAD_KEY_PASSWORD`

**Build signed Android App Bundle** creates the `signed-play-upload-aab`
artifact with the version code in `pubspec.yaml`. Use the existing upload key
for an app already registered with Play. For uploads, use the publishing
workflow below to keep version codes in sequence.

## Automated Play publishing

The `Publish Android release to Google Play` workflow publishes to the **Internal
testing** track when a version tag is pushed. It can also be started manually
with the `internal` or `alpha` track selected. Production publishing is
intentionally not enabled until Play grants production access.

Configure these secrets in the repository's `android-release` environment:

- `PLAY_SERVICE_ACCOUNT_JSON` — the JSON key for a Google Play service account
  with release permissions for this app;
- the four existing `ANDROID_UPLOAD_*` signing secrets listed above.

To publish another internal build, start a **new run** of **Publish Android
release to Google Play** from `master` and select `internal`. Each new run
uses the workflow run number plus 5 as the Android version code, reserving
codes 1–5 for earlier releases. The run summary shows the code. A GitHub
re-run keeps the same number. If Play already used it, start a new run.

Manual and tag publishes share this counter. If you upload outside this
workflow or recreate the workflow, check the highest code in Play Console
and raise the offset in `.github/scripts/build-play-bundle.sh` if needed.

To change the displayed version and publish by tag:

1. Update `version:` in `pubspec.yaml`, for example `1.0.1+6`. Play publishing
   overrides the number after `+` without changing the displayed version.
2. Commit and merge the change to `master`.
3. Push a matching tag, for example `v1.0.1`.

The workflow rejects a tag whose version does not match `pubspec.yaml` and
uploads the resulting signed AAB to Internal testing. Use the workflow's manual
`alpha` option for the closed-testing track. The `user_fraction` input supports
a staged rollout on tracks where Google Play permits it; `halted` stops a
started rollout. Production remains intentionally disabled until Google grants
production access for this application.

The service account must first have the Google Play Android Developer API
enabled and be invited under Play Console **Users and permissions** with only
the app-level release permissions required for this app. Do not commit its JSON
key to the repository.

## Release security controls

- GitHub Actions are pinned to immutable commit SHAs.
- Release and launch artifacts include a CycloneDX SBOM and build-provenance
  attestation.
- OSV dependency scanning runs on pull requests and on the default branch.
- Pull requests are expected to have one independent approval and CODEOWNERS
  review before merging.
- The quality workflow enforces a 30% minimum line-coverage gate. The current
  local baseline is above that threshold.

## Runtime resource and data protection

The app enforces centralized limits for imported PDF bytes, aggregate input
bytes, page counts, image count/size/pixels, rendered pixels, and signature
size. App-private database contents use a key held by Android secure storage,
and reusable signatures are encrypted with AES-GCM before being written to
disk. Existing unencrypted databases/signatures are migrated on first access;
the database migration keeps a temporary local backup until verification
completes.

To build locally:

1. Copy `android/key.properties.example` to `android/key.properties` and create an upload keystore.
2. Release signing is wired in `android/app/build.gradle.kts` when `key.properties` exists.
3. Run:

```bash
flutter pub get
flutter build appbundle --release
```

4. Before a manual upload, verify the bundle's version code is higher than
   all codes in Play Console and coordinate the next automated code as above.
5. Verify on a physical device before promoting to production.

## Regenerating launcher icons

Launcher icons are checked in. Run this from the repository root only when
the source artwork changes. The isolated generator uses the original image
encoder to reproduce the checked-in PNGs. The app uses its own newer encoder.

```bash
dart run -P flutter_launcher_icons:0.14.4 -P image:4.13.1 -e "import 'package:flutter_launcher_icons/main.dart' as icons; Future<void> main() => icons.createIconsFromArguments([]);"
```

## Pre-submit checklist

- [ ] Privacy policy hosted and `Env.privacyPolicyUrl` updated
- [ ] Upload keystore created and `android/key.properties` configured (back up keystore safely)
- [ ] Release AAB tested on Android 11 and on at least one physical Android 16+ device
- [ ] Play Console Data safety form completed (on-device files only for default build)
- [ ] Content rating (IARC) questionnaire completed
- [ ] Store listing text pasted from `play_listing.md`
- [ ] Screenshots and feature graphic uploaded

## Data safety

- Declare **files and docs** processed on-device.
- Confirm that no document content, advertising identifier, or analytics data is collected.

## Content rating

Complete the IARC questionnaire as a utilities/productivity app with no online UGC.

