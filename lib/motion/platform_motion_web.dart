import 'dart:async';
import 'dart:js_interop';
import 'dart:js_interop_unsafe';

import 'package:web/web.dart' as web;

import 'browser_tilt.dart';
import 'motion_source.dart';
import 'shake_detector.dart';

/// In a browser, motion comes from the standard `devicemotion` event, which
/// both Safari and Chrome on phones send. (The Generic Sensor API that
/// sensors_plus uses on the web does not exist in Safari.)
MotionSource motionSource() => _DeviceMotionSource();

MotionPermission motionPermission() => _SafariMotionPermission();

class _DeviceMotionSource implements MotionSource {
  final _appleTouch = isAppleTouch(
    userAgent: web.window.navigator.userAgent,
    platform: web.window.navigator.platform,
    maxTouchPoints: web.window.navigator.maxTouchPoints,
  );

  Stream<web.DeviceMotionEvent> get _events =>
      web.EventStreamProviders.deviceMotionEvent.forTarget(web.window);

  @override
  Stream<Tilt> get tilt => _events
      .map((e) => e.accelerationIncludingGravity)
      .where((a) => a != null && a.x != null && a.y != null)
      .map((a) => browserTilt(a!.x!, a.y!, appleTouch: _appleTouch));

  @override
  Stream<double> get shakes => ShakeDetector.shakes(
    _events
        .map((e) => e.acceleration)
        .where((a) => a != null)
        .map((a) => (x: a!.x ?? 0, y: a.y ?? 0, z: a.z ?? 0)),
  );
}

/// Safari on iOS 13+ exposes `DeviceMotionEvent.requestPermission()`, and
/// sends no motion until it resolves to "granted". Other browsers lack the
/// method and send motion straight away.
class _SafariMotionPermission implements MotionPermission {
  bool _granted = false;

  JSObject? get _api =>
      globalContext.getProperty<JSObject?>('DeviceMotionEvent'.toJS);

  @override
  bool get needsRequest =>
      !_granted && (_api?.has('requestPermission') ?? false);

  @override
  Future<bool> request() async {
    final api = _api;
    if (api == null || !api.has('requestPermission')) return true;
    try {
      final result = await api
          .callMethod<JSPromise<JSString>>('requestPermission'.toJS)
          .toDart;
      _granted = result.toDart == 'granted';
    } catch (_) {
      _granted = false;
    }
    return _granted;
  }
}
