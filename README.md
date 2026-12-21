# WinterSphere

The whole phone becomes a snow globe. Pick one of twelve capitals, or Rio de Janeiro, under a winter night, then tilt, shake or drag to stir the snow. Write a message and send the globe to someone as a link.

**Try it on your phone:** https://leotolotti.github.io/winter-sphere/

## What it does

- **Real snow physics.** About 220 flakes fall with gravity, drag and a little drift, then settle into a layer on the ground. Tilting the phone moves the snow toward the low side; shaking throws it back into the air.
- **Snow with depth.** The flakes sit in three layers. Far ones are small, faint and slow and barely follow a tilt; near ones are large, fall faster and swing the most.
- **Twelve snowy capitals and Rio.** Paris, London, Rome, Tokyo, Washington D.C., Moscow, Berlin, Brasília, Madrid, Beijing, Ottawa and Buenos Aires, plus Rio de Janeiro. Paris and Rio are layered pixel art: tilt the phone and the sky and landmarks slide one way while the city and the trees in front slide the other, and snow settles on their roofs, trees and monuments; the other landmarks are drawn with `CustomPainter` paths, with no images.
- **Send a globe.** Write up to 140 characters and copy a link. Whoever opens it lands on your city with your message on top.
- **Works in the browser.** The web demo reads the phone's motion through the standard `devicemotion` event and shows an "Enable motion" button where Safari on iPhone asks for permission. Browsers on iPhone report the axes with the opposite sign, so the demo flips them there.

## Technical decisions

- **One drawing for every size.** Each scene measures everything as a fraction of the screen width, so the same painter draws the full screen and the 80 px thumbnails in the city menu.
- **Snow and scene share the ground.** The physics works in screen widths and puts the floor at 84% of the height, the same line the scene paints its snow on, so flakes land on the drawn ground on any phone. A scene can move that line, as Paris does to keep snow off its river. A pixel-art scene can also give each depth of snow the outline of one of its layers, taken from the images' transparency by `tool/extract_contours.py`: far flakes land on the landmarks, middle ones on the roofs and near ones on the bank, and they ride along when the layers slide.
- **Cheap to draw.** The scene and the snow are separate `RepaintBoundary` layers. Only the snow repaints each frame, driven by a `Ticker` and a `ValueNotifier` instead of `setState`, and each snow layer is a single `drawRawPoints` call.
- **Motion behind an interface.** `MotionSource` is the phone's sensors in the app, `devicemotion` in a browser and nothing in tests, picked with a conditional import. Shake detection is a plain function over a stream, tested on its own.
- **No server for gifts.** The city and message travel in the link's query string, are cleaned and capped on the way in, and an unknown city simply opens the app.

## Stack

Flutter 3.44 · Dart 3.12 · `sensors_plus` · `shared_preferences` · `package:web` · GitHub Actions (tests and GitHub Pages)

## Run it

```bash
flutter pub get
flutter test
flutter run            # on a phone, to use the accelerometer
flutter run -d chrome  # in a browser: drag and Shake work, tilt needs a phone
```

## Limitations

- The iOS simulator has no accelerometer; tilt and shake need a real device.
- Not in the App Store or Google Play yet.
