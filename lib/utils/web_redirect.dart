// Conditional export for web vs other platforms.
// On web, performs a full window redirect via dart:html.
// On mobile/desktop, it's a no-op (we never call it there).
export 'web_redirect_io.dart' if (dart.library.html) 'web_redirect_html.dart';
