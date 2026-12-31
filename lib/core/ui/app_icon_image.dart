import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';

import 'appearance_models.dart';

/// Maximum accepted length of an uploaded icon data URI (base64 included).
/// Uploaded icons are resized to 256px before encoding, so this leaves ample
/// room while keeping preferences and sync payloads small.
const int kMaxCustomIconDataLength = 360000;

bool isCustomIconData(String source) =>
    source.startsWith('data:image/') &&
    source.contains(';base64,') &&
    source.length <= kMaxCustomIconDataLength;

Uint8List? decodeCustomIconBytes(String source) {
  if (!isCustomIconData(source)) return null;
  try {
    final comma = source.indexOf(',');
    if (comma < 0) return null;
    final decoded = base64Decode(source.substring(comma + 1));
    return decoded.isEmpty ? null : decoded;
  } catch (_) {
    return null;
  }
}

/// Returns a sanitized icon source: either a bundled icon asset or an uploaded
/// image data URI, or null when invalid.
String? sanitizeIconSource(
  dynamic value, {
  bool allowDataUri = true,
  bool restrictToFixedIcons = false,
}) {
  final raw = '${value ?? ''}'.trim();
  if (raw.isEmpty) return null;
  if (raw.startsWith('data:image/')) {
    if (!allowDataUri) return null;
    if (!isCustomIconData(raw)) return null;
    return decodeCustomIconBytes(raw) == null ? null : raw;
  }
  final asset = raw;
  if (!asset.startsWith('assets/icons/') || !asset.endsWith('.png')) {
    return null;
  }
  if (asset.contains('..')) return null;
  if (restrictToFixedIcons &&
      !kAppIconOptions.any((option) => option.asset == asset)) {
    return null;
  }
  return asset;
}

String? iconMimeFromBytes(Uint8List bytes) {
  if (bytes.length >= 8 &&
      bytes[0] == 0x89 &&
      bytes[1] == 0x50 &&
      bytes[2] == 0x4E &&
      bytes[3] == 0x47) {
    return 'image/png';
  }
  if (bytes.length >= 3 &&
      bytes[0] == 0xFF &&
      bytes[1] == 0xD8 &&
      bytes[2] == 0xFF) {
    return 'image/jpeg';
  }
  if (bytes.length >= 6 &&
      bytes[0] == 0x47 &&
      bytes[1] == 0x49 &&
      bytes[2] == 0x46 &&
      bytes[3] == 0x38) {
    return 'image/gif';
  }
  if (bytes.length >= 12 &&
      bytes[0] == 0x52 &&
      bytes[1] == 0x49 &&
      bytes[2] == 0x46 &&
      bytes[3] == 0x46 &&
      bytes[8] == 0x57 &&
      bytes[9] == 0x45 &&
      bytes[10] == 0x42 &&
      bytes[11] == 0x50) {
    return 'image/webp';
  }
  return null;
}

String? iconDataUriFromBytes(Uint8List bytes) {
  final mime = iconMimeFromBytes(bytes);
  if (mime == null) return null;
  final encoded = 'data:$mime;base64,${base64Encode(bytes)}';
  if (encoded.length > kMaxCustomIconDataLength) return null;
  return encoded;
}

/// Renders either a bundled asset icon or an uploaded (base64 data URI) icon.
class SiraajIconImage extends StatelessWidget {
  final String source;
  final double? width;
  final double? height;
  final BoxFit fit;
  final Widget Function(BuildContext context, Object error, StackTrace? stack)?
      errorBuilder;

  const SiraajIconImage(
    this.source, {
    super.key,
    this.width,
    this.height,
    this.fit = BoxFit.contain,
    this.errorBuilder,
  });

  @override
  Widget build(BuildContext context) {
    if (source.startsWith('data:image/')) {
      final bytes = decodeCustomIconBytes(source);
      if (bytes != null) {
        return Image.memory(
          bytes,
          width: width,
          height: height,
          fit: fit,
          gaplessPlayback: true,
          errorBuilder: errorBuilder ??
              (context, error, stackTrace) => const Icon(
                    Icons.image_not_supported_outlined,
                  ),
        );
      }
    }
    return Image.asset(
      source,
      width: width,
      height: height,
      fit: fit,
      errorBuilder: errorBuilder ??
          (context, error, stackTrace) => const Icon(
                Icons.image_not_supported_outlined,
              ),
    );
  }
}
