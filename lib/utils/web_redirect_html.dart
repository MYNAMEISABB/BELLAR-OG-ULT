import 'dart:html' as html;

/// Performs a full-page redirect in Flutter web.
Future<void> redirectTo(String url) async {
  html.window.location.href = url;
}
