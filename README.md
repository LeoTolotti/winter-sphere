# WinterSphere

[![CI](https://github.com/LeoTolotti/winter-sphere/actions/workflows/ci.yml/badge.svg)](https://github.com/LeoTolotti/winter-sphere/actions/workflows/ci.yml)
[![Web demo](https://github.com/LeoTolotti/winter-sphere/actions/workflows/pages.yml/badge.svg)](https://leotolotti.github.io/winter-sphere/)
![Flutter 3.44](https://img.shields.io/badge/Flutter-3.44-02569B?logo=flutter)
![Platforms](https://img.shields.io/badge/platforms-iOS%20%C2%B7%20Android%20%C2%B7%20Web-0B1C2C)

The whole phone becomes a snow globe. Pick one of twelve capitals, or Rio de Janeiro, painted in layered pixel art under a winter night, then tilt, shake or drag to stir the snow. Write a message and send the globe to someone as a link.

**Try it on your phone:** https://leotolotti.github.io/winter-sphere/ · **A globe sent from Rome:** [open the gift](https://leotolotti.github.io/winter-sphere/?city=rome&msg=Buon%20Natale%20da%20Roma!)

<table>
  <tr>
    <td align="center"><img src="docs/media/demo.gif" width="300" alt="Paris: the snow is shaken into the air, then the phone tilts left and right and the layers slide at different depths"><br><sub>Shake, then tilt: the layers slide in depth</sub></td>
    <td align="center"><img src="docs/media/menu.jpg" width="300" alt="The city menu with a thumbnail of each of the thirteen cities"><br><sub>Thirteen cities in the menu</sub></td>
  </tr>
</table>

## The cities

<table>
  <tr>
    <td><img src="docs/media/paris.jpg" width="220" alt="Paris"></td>
    <td><img src="docs/media/london.jpg" width="220" alt="London"></td>
    <td><img src="docs/media/rome.jpg" width="220" alt="Rome"></td>
  </tr>
  <tr>
    <td><img src="docs/media/tokyo.jpg" width="220" alt="Tokyo"></td>
    <td><img src="docs/media/brasilia.jpg" width="220" alt="Brasília"></td>
    <td><img src="docs/media/rio.jpg" width="220" alt="Rio de Janeiro"></td>
  </tr>
</table>

Paris, London, Rome, Tokyo, Washington D.C., Moscow, Berlin, Brasília, Madrid, Beijing, Ottawa and Buenos Aires, plus Rio de Janeiro. The scenes are artistic compositions of each city's landmarks, not exact geography.

## What it does

- **Real snow physics.** About 220 flakes fall with gravity, drag and a little drift. Tilting the phone moves the snow toward the low side; shaking throws it back into the air.
- **Snow with depth.** The flakes sit in three layers. Far ones are small, faint and slow and barely follow a tilt; near ones are large, fall faster and swing the most.
- **Parallax.** Each city is five layers, from the sky to the trees in front. Tilt the phone and the sky and landmarks slide one way while the city and the foreground slide the other.
- **Snow that lands on the city.** Far flakes settle on the monuments, middle ones on the roofs and near ones on the trees and the bank. They ride along when the layers slide, and a flake sliding sideways stops at a wall instead of climbing it.
- **Send a globe.** Write up to 140 characters and copy a link. Whoever opens it lands on your city with your message on top.
- **Works in the browser.** The web demo reads the phone's motion through the standard `devicemotion` event and shows an "Enable motion" button where Safari on iPhone asks for permission.

## How the snow finds the roofs

Every layer of a city is a 1440×3200 PNG with real transparency, so the picture already says where the solid things are. `tool/prepare_scenes.py` walks down each of 360 columns of the three front layers and records the first solid pixel: the outline of the monuments, the roofs and the foreground.

In the app, each depth of snow gets one of those outlines, mapped onto the screen with the same scale, crop and parallax shift as the picture it belongs to. A falling flake lands when it reaches its outline. A flake moving sideways into an outline much higher than itself has hit a wall, so it stays on its side. When the layer slides on a tilt, the snow resting on it moves with it.

Pairing one depth of snow with one layer is what makes the depth read: the near flakes fall in front of the city and settle on the trees, instead of piling up on the rooftops behind them.

## Technical decisions

- **Five layers, one canvas.** Every layer is scaled by one factor to cover the screen and cropped at the centre, so they always line up. Layers are decoded at the size drawn rather than full size (five full layers would take about 90 MB), and the city menu shows a 27 KB thumbnail per city instead of loading every layer.
- **Cheap to draw.** The scene and the snow are separate `RepaintBoundary` layers. Only the snow repaints each frame, driven by a `Ticker` and a `ValueNotifier` instead of `setState`, and each depth of snow is a single `drawRawPoints` call. The layers slide with a `Transform`, so a tilt never rebuilds the images.
- **Physics without Flutter.** `SnowSystem` is plain Dart in screen-width units, so its rules (falling, settling, depth, landing on outlines, walls, riding along with the parallax) are unit-tested. The depth and outline tests were each checked to fail when their rule is broken.
- **Motion behind an interface.** `MotionSource` is the phone's sensors in the app, `devicemotion` in a browser and nothing in tests, picked with a conditional import. Browsers on iPhone report the axes with the opposite sign, so the web source flips them there.
- **No server for gifts.** The city and message travel in the link's query string, are cleaned and capped on the way in, and an unknown city simply opens the app.

## Add or change a city

1. Put the five layers in `assets/scenes/<id>/` as `01_sky.png` to `05_foreground.png`, all 1440×3200 RGBA, and list the folder in `pubspec.yaml`.
2. Run `python3 tool/prepare_scenes.py` (needs Pillow). It writes the snow outlines of every city to `lib/scenes/scene_contours.dart` and a `thumb.jpg` for the menu.
3. Add the city to `lib/scenes/catalog.dart`. The id goes into gift links, so keep it once published.

To see where each depth of snow lands, build with `--dart-define=SNOW_LAYER_COLORS=true`: far flakes turn green, middle ones red and near ones yellow.

## Architecture

```
lib/
├── main.dart          App entry: wires the real sensors, storage and gift link
├── home/              Home screen, city menu, last-city storage
├── globe/             The globe widget: ticker, outlines on screen, snow painter
├── snow/              SnowSystem: the physics, plain Dart, no Flutter
├── scenes/            City catalog, pixel-art layers and parallax, generated outlines
├── motion/            Tilt and shake: sensors in the app, devicemotion on the web
├── gift/              Gift links: build, parse and clean, the send sheet, the message card
└── theme/             Colours
```

Every outside dependency (sensors, browser permission, storage) sits behind a small interface and is passed into the app, so the widget tests drive the whole home screen with fakes, no plugins and no device.

## Tests

`flutter test` runs about 70 tests in a few seconds:

- **Snow physics:** falling, settling, depth layers, landing on outlines, walls, gaps and riding along with the parallax.
- **Outline mapping:** the snow lands where the picture is drawn on screen, and empty columns let it through.
- **Cities:** every city in the catalog has its five layers at canvas size, a thumbnail, outlines for each snow depth, and a folder in `pubspec.yaml`.
- **Gift links:** round trip, unknown cities, control characters and length cap.
- **Motion:** shake detection and the iPhone browser axis fix.
- **Home screen:** restoring the last city, opening from a gift, the motion permission button, sending a link.

CI checks formatting, runs the analyzer with strict casts, inference and raw types, runs the tests and builds the web demo on every push and pull request.

## Stack

Flutter 3.44 · Dart 3.12 · `sensors_plus` · `shared_preferences` · `package:web` · Python and Pillow for the scene tool · GitHub Actions (tests and GitHub Pages)

## Run it

```bash
flutter pub get
flutter test
flutter run            # on a phone, to use the accelerometer
flutter run -d chrome  # in a browser: drag and Shake work, tilt needs a phone
```

## Limitations

**Platform and release**

- Not in the App Store or Google Play yet, and Android release builds are still signed with the debug key.
- Tested on a real iPhone, the Android emulator and desktop Chrome. Not yet on a real Android phone or an iPad, although the iOS project allows iPad.
- The iOS simulator and desktop browsers have no accelerometer: tilt and shake need a phone. Drag and the Shake button work everywhere.
- Safari on iPhone only sends motion after the "Enable motion" tap and its permission prompt.

**Snow and scenes**

- Snow lands on the top outline of each layer, read from above. It cannot settle under an overhang or inside an arch, and it rests in a single line instead of piling up.
- The flake count is fixed (about 220) and does not adapt to slower phones.
- The scenes are artistic compositions of each city's landmarks, not real geography.
- The thirteen cities add about 17 MB of PNG images; the web demo downloads a city's layers when it is first shown.

**Gifts and links**

- A gift link always opens the web demo, even when the app is installed. Links that open the app are planned (see below).
- The message travels in plain text inside the link: anyone who has the link can read it. Nothing is stored on a server, so a sent message cannot be edited or deleted.

**Product**

- English only, with no translations.
- Portrait only.

## Next steps

The plans for what comes next are in `docs/`:

1. **[Store release](docs/store-release.md):** the ids to settle before the first upload, Android signing, the store listing, building and uploading, and later releasing from CI.
2. **[Links that open the app](docs/app-links.md):** Universal Links on iOS and App Links on Android, so the same gift link opens the app when it is installed and the web demo when it is not. Done together with the store release, since both need the release signing.
3. **After launch:** test on a real Android phone, adapt the flake count to the phone's speed, and translate the app (Portuguese and Italian first).
