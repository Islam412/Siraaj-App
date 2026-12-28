import 'dart:async';
import 'dart:html' as html;

/// Listen to browser orientation events and convert them to a compass heading.
Stream<double> webDeviceHeadingStream() {
  final controller = StreamController<double>.broadcast();
  StreamSubscription<html.DeviceOrientationEvent>? subscription;
  controller.onListen = () {
    subscription = html.window.onDeviceOrientation.listen((event) {
      final dynamic dynamicEvent = event;
      final dynamic webkitHeading = dynamicEvent.webkitCompassHeading;
      if (webkitHeading is num && webkitHeading >= 0) {
        controller.add(webkitHeading.toDouble() % 360);
        return;
      }
      final alpha = event.alpha;
      if (alpha != null) {
        controller.add((360 - alpha) % 360);
      }
    }, onError: (_) {});
  };
  controller.onCancel = () {
    subscription?.cancel();
    subscription = null;
  };
  return controller.stream;
}
