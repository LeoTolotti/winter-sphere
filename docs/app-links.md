# Links that open the app

**Goal:** one gift link for everybody. Tapping `https://leotolotti.github.io/winter-sphere/?city=rome&msg=…` opens WinterSphere on Rome with the message when the app is installed, and the web demo when it is not. The link format stays exactly as it is today, so every link already sent keeps working.

This uses the platforms' verified web links: **Universal Links** on iOS and **Android App Links**. The phone checks a file on the website that names the app; when the file and the app agree, the system hands the link to the app instead of the browser. Custom schemes like `wintersphere://` are not part of the plan: they fail with an error when the app is missing, and any app can claim them.

## The catch: the files live at the domain root

Both platforms read their file from the root of the domain:

- `https://leotolotti.github.io/.well-known/apple-app-site-association`
- `https://leotolotti.github.io/.well-known/assetlinks.json`

The demo is a project site under `/winter-sphere/`, so this repository cannot serve them. Two ways out:

| Option | What it takes | Trade-off |
|---|---|---|
| **A. User site** | Create the repository `LeoTolotti.github.io` with a `.nojekyll` file and the two files under `.well-known/`. | Free and quick. GitHub Pages serves the Apple file without a JSON content type; Apple's CDN usually accepts it, but it must be checked (step 5). |
| **B. Own domain** | Point a domain (for example `wintersphere.app`) at GitHub Pages or Cloudflare Pages and serve both files with `application/json`. | Full control and a shorter link, but a yearly cost, and links to the old address only open the web demo. |

Recommendation: start with **A**. If Apple's check fails, move to **B**.

## Steps

### 1. The website files (repository `LeoTolotti.github.io`)

`.well-known/apple-app-site-association` (no extension):

```json
{
  "applinks": {
    "details": [
      {
        "appIDs": ["A683H7NH6A.com.leotolotti.snowGlobe"],
        "components": [{ "/": "/winter-sphere/*", "comment": "Gift links" }]
      }
    ]
  }
}
```

`.well-known/assetlinks.json`:

```json
[
  {
    "relation": ["delegate_permission/common.handle_all_urls"],
    "target": {
      "namespace": "android_app",
      "package_name": "com.leotolotti.snow_globe",
      "sha256_cert_fingerprints": ["<SHA-256 of the Play app signing key>"]
    }
  }
]
```

The fingerprint comes from Play Console, under App signing, once the app is uploaded. Add the upload key's fingerprint too, so builds installed for testing also open links. If the ids change before release (see [store-release.md](store-release.md)), both files change with them.

### 2. iOS

- In Xcode, add the **Associated Domains** capability with `applinks:leotolotti.github.io`. This creates `Runner.entitlements`.
- Set `FlutterDeepLinkingEnabled` to `false` in `Info.plist`, so Flutter does not also try to turn the link into a route.

### 3. Android

In `AndroidManifest.xml`, inside the main activity:

```xml
<meta-data android:name="flutter_deeplinking_enabled" android:value="false" />
<intent-filter android:autoVerify="true">
    <action android:name="android.intent.action.VIEW" />
    <category android:name="android.intent.category.DEFAULT" />
    <category android:name="android.intent.category.BROWSABLE" />
    <data android:scheme="https"
          android:host="leotolotti.github.io"
          android:pathPrefix="/winter-sphere" />
</intent-filter>
```

### 4. The app

Most of the work is already there: `GiftLink.parse` reads a gift from any `Uri`, and `HomeScreen` opens on the gift's city with its message. What changes:

- Add the [`app_links`](https://pub.dev/packages/app_links) package and wrap it in a small `GiftLinks` interface, like `MotionSource`: the link the app was opened with, plus a stream of links that arrive while it is running. A fake in tests, `Uri.base` on the web.
- `main.dart` reads the opening link instead of `Uri.base`.
- `HomeScreen` listens to the stream: a link that arrives while the app is open switches to its city and shows the message.
- Tests: opening from a link, a link arriving while open, and a broken link leaving the current city as it is.

### 5. Check it

- Apple's CDN copy of the file: `https://app-site-association.cdn-apple.com/a/v1/leotolotti.github.io`. If this does not return the JSON, iOS will never open the app (that is when option B is needed).
- Android: `adb shell pm get-app-links com.leotolotti.snow_globe` should show the domain as `verified`.
- On real phones, tap a gift link from Messages, WhatsApp and Notes, with and without the app installed.

## Behaviour to know

- **iOS only opens the app on a tap.** Pasting the link into Safari's address bar opens the website. That is the system's rule, not a bug.
- **Some in-app browsers** (Instagram, sometimes WhatsApp) open links in their own browser first. The web demo still works there.
- **Smart App Banner:** once the app is in the App Store, a `<meta name="apple-itunes-app" content="app-id=…, app-argument=…">` tag in `web/index.html` shows an "Open" or "Get" banner on top of the web demo in Safari.
- **Android without the app** opens the website, the same as today.

## Order

The links depend on the store release: Universal Links need an app signed by the team, and Android needs the Play signing key. Do steps 1 to 4 on a branch while preparing the release, test with TestFlight and an internal Play build, and ship both together.
