# WinterSphere

The whole phone becomes a snow globe. Pick one of twelve capitals, or Rio de Janeiro, under a winter night, then tilt, shake or drag to stir the snow. Write a message and send the globe to someone as a link.

**Try it on your phone:** https://leotolotti.github.io/winter-sphere/

## What it does

- **Real snow physics.** About 220 flakes fall with gravity, drag and a little drift, then settle into a layer on the ground. Tilting the phone moves the snow toward the low side; shaking throws it back into the air.
- **Snow with depth.** The flakes sit in three layers. Far ones are small, faint and slow and barely follow a tilt; near ones are large, fall faster and swing the most.
- **Twelve snowy capitals and Rio.** Paris, London, Rome, Tokyo, Washington D.C., Moscow, Berlin, Brasília, Madrid, Beijing, Ottawa and Buenos Aires, plus Rio de Janeiro, each in layered pixel art. Tilt the phone and the sky and landmarks slide one way while the city and the trees in front slide the other.
- **Snow that lands on the city.** Far flakes settle on the monuments, middle ones on the roofs and near ones on the trees and the bank, and they ride along when the layers slide.
- **Send a globe.** Write up to 140 characters and copy a link. Whoever opens it lands on your city with your message on top.
- **Works in the browser.** The web demo reads the phone's motion through the standard `devicemotion` event and shows an "Enable motion" button where Safari on iPhone asks for permission. Browsers on iPhone report the axes with the opposite sign, so the demo flips them there.

## Technical decisions

- **Five layers, one canvas.** Every city is five 1440×3200 images, sky to foreground, scaled by one factor to cover the screen and cropped at the centre. They are decoded at the size drawn rather than full size, and the city menu shows a 27 KB thumbnail per city instead of loading every layer.
- **Snow and scene share the ground.** The physics works in screen widths. Each depth of snow gets the top outline of one layer, read from the images' transparency by `tool/prepare_scenes.py` and mapped onto the screen with the same scale and crop as the picture. A flake that slides into a taller outline stops at it like a wall instead of climbing it.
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
