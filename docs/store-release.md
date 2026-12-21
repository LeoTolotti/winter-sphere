# Store release

How WinterSphere gets from this repository to the App Store and Google Play. Nothing here is done yet; the order matters, because a few choices (ids, signing keys) cannot be changed after the first upload.

## 1. Decide once, before the first upload

| Choice | Today | Notes |
|---|---|---|
| iOS bundle id | `com.leotolotti.snowGlobe` | Permanent once the app exists in App Store Connect. |
| Android application id | `com.leotolotti.snow_globe` | Permanent once uploaded to Play. Worth aligning both, for example `com.leotolotti.wintersphere`. |
| Store name | WinterSphere | Check it is free in both stores. |
| Devices | iPhone and iPad (`TARGETED_DEVICE_FAMILY = 1,2`) | iPad means iPad screenshots and review on iPad. iPhone only is simpler for a first release. |
| Orientation | Locked to portrait in code, but `Info.plist` also lists landscape | List portrait only in `Info.plist`, so the store and the system agree with the app. |
| Version | `1.0.0+1` in `pubspec.yaml` | The number after `+` must go up on every upload to either store. |

## 2. Accounts

- **Apple Developer Program**: 99 USD a year. The team used for device builds (`A683H7NH6A`) is the one that signs the release.
- **Google Play Console**: 25 USD once. New personal accounts must run a closed test with a minimum number of testers for a set period before going to production; check the current rule in Play Console when the account is created.

## 3. Android signing

Release builds are signed with the debug key today (`android/app/build.gradle.kts`). Before the first upload:

1. Create an upload key: `keytool -genkey -v -keystore ~/keys/wintersphere-upload.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload`.
2. Write `android/key.properties` (already ignored by git) with the store path, passwords and alias.
3. Read it in `build.gradle.kts` and use it for the `release` signing config.
4. Turn on **Play App Signing**, so Google keeps the app signing key and the upload key can be replaced if lost.
5. Keep the keystore and its passwords in a password manager. They never go in the repository.

## 4. Store listing

Both stores need the same material; the headless capture used for the README can produce it at store sizes.

- **Icon**: 1024×1024 for iOS (already in `assets/branding/icon.png`), 512×512 for Play.
- **Screenshots**: iPhone 6.9" (1320×2868) for iOS; at least two phone screenshots for Play. Suggested set: Paris with snow on the roofs, the city menu, the send sheet, a received gift message, Rio.
- **Play feature graphic**: 1024×500.
- **Texts**: name, subtitle (iOS, 30 characters), short description (Play, 80 characters), full description, keywords (iOS).
- **Privacy policy URL**: required by both. A short page on GitHub Pages is enough: the app collects nothing, stores only the last city on the device, and a gift message travels only inside the link.
- **Privacy answers**: App Store "Data Not Collected"; Play Data safety "No data collected or shared".
- **Age rating**: 4+ / Everyone.
- **Export compliance**: set `ITSAppUsesNonExemptEncryption` to `false` in `Info.plist`, so every build skips the encryption question.

## 5. Build and upload

**iOS**

```bash
flutter build ipa --release
```

Upload `build/ios/ipa/*.ipa` with the Transporter app or the Xcode Organizer, then add the build to TestFlight. Test it internally, then submit it for review from App Store Connect.

**Android**

```bash
flutter build appbundle --release
```

Upload `build/app/outputs/bundle/release/app-release.aab` to an internal testing track, then closed testing, then production.

## 6. Before submitting

- Run it on a real iPhone and a real Android phone: tilt, shake, parallax, snow on the roofs, every city in the menu, send and open a gift.
- Check the size: the thirteen cities add about 17 MB. App Store and Play both show the download size; WebP layers would cut it if it matters.
- Bump the version in `pubspec.yaml` and tag the commit (`v1.0.0`).

## 7. Later: release from CI

Once the first manual release has gone through, a `release.yml` workflow on tags can build and upload both apps:

- **iOS**: an App Store Connect API key and the signing certificate as GitHub secrets; fastlane `match` or Xcode cloud signing.
- **Android**: the upload keystore as a base64 secret; upload with the Play Developer API (fastlane `supply` or `r0adkll/upload-google-play`).
- Build numbers from the workflow run number, so they always go up.
