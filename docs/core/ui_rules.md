Always use Theme.of(context).textTheme for text styling instead of static TextStyle(fontSize, fontWeight, etc.). Only use .copyWith for color or fontWeight overrides when necessary.
Never hardcode user-facing text. All user-facing strings must use localization (e.g., 'key'.tr()).
Add missing localization keys to the appropriate translation files (e.g., ar-SA.json, en-US.json) before using them in code.
For color overrides in text styles, use .copyWith(color: ...) on the relevant textTheme style, not in a new TextStyle.
For font weight or emphasis, use .copyWith(fontWeight: ...) on the relevant textTheme style.
Do not use static font sizes or font families directly in widgets; rely on the app’s textTheme for consistency.
When refactoring, replace all static or hardcoded text and styles in both UI and action widgets (buttons, labels, stats, etc.) to follow these rules.
for localization we are using easyLocalization ( ex: "text".tr())
for sizes use valuse from Sizes class Sizes.dart
use NavigateTo function for navigation from lib/const/router.dart