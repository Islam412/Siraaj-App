import 'heading_stream_stub.dart'
    if (dart.library.html) 'heading_stream_web.dart' as impl;

/// Emits device heading in degrees (0 = north) on mobile web browsers when the
/// browser exposes `deviceorientation` events. Emits nothing on desktop.
Stream<double> webDeviceHeadingStream() => impl.webDeviceHeadingStream();
