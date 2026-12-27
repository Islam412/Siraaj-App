import 'package:url_launcher/url_launcher.dart';

/// Opens an external link (YouTube, PDF, radio stream page, etc.) in the
/// system browser/app. Returns false when the link is empty, invalid or the
/// device is offline; callers show a friendly message in that case.
Future<bool> openExternalLink(String raw) async {
  final value = raw.trim();
  if (value.isEmpty) return false;
  var candidate = value;
  if (!candidate.contains('://')) {
    if (!RegExp(r'^(mailto:|tel:)', caseSensitive: false)
        .hasMatch(candidate)) {
      candidate = 'https://$candidate';
    }
  }
  final uri = Uri.tryParse(candidate);
  if (uri == null) return false;
  try {
    return await launchUrl(uri, mode: LaunchMode.externalApplication);
  } catch (_) {
    return false;
  }
}
