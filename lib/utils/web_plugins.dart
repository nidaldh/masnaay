// Web-specific implementation that only gets imported in web builds
import 'package:flutter_web_plugins/flutter_web_plugins.dart';

/// Configures the web app URL strategy and any other web-specific settings
void configureWebSettings() {
  // Use path URL strategy for cleaner URLs (without hash fragments)
  usePathUrlStrategy();
}
