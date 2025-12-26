import 'package:flutter/foundation.dart';
import 'package:url_launcher/url_launcher.dart';

/// Opens the given URL in an external browser on mobile/desktop.
Future<void> redirectTo(String url) async {
  try {
    final uri = Uri.parse(url);
    final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!ok) debugPrint('redirectTo: Failed to launch $url');
  } catch (e) {
    debugPrint('redirectTo: Error launching $url -> $e');
  }
}
