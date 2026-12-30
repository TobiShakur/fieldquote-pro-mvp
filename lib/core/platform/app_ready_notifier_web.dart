import 'package:web/web.dart' as web;

/// Dispatches the `app-ready` window event so `web/index.html` dismisses
/// `#initial-loader` cleanly after Flutter paints its first frame.
void notifyAppReady() {
  web.window.dispatchEvent(web.Event('app-ready'));
}
