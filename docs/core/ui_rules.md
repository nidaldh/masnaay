# UI Rules for Hadanty App

## Text Styling

- Always use `Theme.of(context).textTheme` for text styling instead of static `TextStyle(fontSize, fontWeight, etc.)`
- Only use `.copyWith` for color or fontWeight overrides when necessary
- Do not use static font sizes or font families directly in widgets; rely on the app's textTheme for consistency

## Localization

- Never hardcode user-facing text
- All user-facing strings must use localization (e.g., `'key'.tr()`)
- **NEW**: Add missing localization keys to the appropriate domain-based translation files before using them in code
- For localization we are using `easyLocalization` with `MultiFileAssetLoader` (ex: `"text".tr()`)
- **Translation Structure**: Translations are organized by domain in `assets/translations/{locale}/`:
  - `common.json` - General UI elements, navigation, buttons
  - `auth.json` - Authentication, login, password reset
  - `dashboard.json` - Dashboard overview, statistics
  - `products.json` - Product management, inventory
  - `sales.json` - Sales operations, cart, invoices
  - `purchases.json` - Purchase operations, vendor invoices
  - `expenses.json` - Expense management, categories
  - `reports.json` - All reporting features
  - `contacts.json` - Customer management
  - `vendors.json` - Vendor management
  - `reservations.json` - Reservation system
  - `returns.json` - Return management
  - `checks.json` - Check management
  - `cash.json` - Cashier operations, cash flow
  - `payments.json` - Payment processing
  - `orders.json` - Order management
  - `transactions.json` - Transaction handling
  - `permissions.json` - User permissions
  - `operations.json` - General operations
  - `validation.json` - Form validation messages
  - `errors.json` - Error messages, network errors

## Color Usage

- For color overrides in text styles, use `.copyWith(color: ...)` on the relevant textTheme style, not in a new TextStyle
- For font weight or emphasis, use `.copyWith(fontWeight: ...)` on the relevant textTheme style

## Sizing

- Use values from `Sizes` class (`Sizes.dart`) for all dimensions
- Use responsive sizing with `.r`, `.w`, `.h`, `.sp` extensions from `flutter_screenutil`

## Navigation

- Use `NavigateTo` function for navigation from `lib/const/router.dart`
- Follow the established routing patterns

## Refactoring Guidelines

- When refactoring, replace all static or hardcoded text and styles in both UI and action widgets (buttons, labels, stats, etc.) to follow these rules
- Ensure consistency across the entire application
- **NEW**: When adding new translations, organize them into the appropriate domain file

## Responsive Design

- Use `ResponsiveUtils` for screen size detection
- Use `ResponsiveBuilder` for different layouts on mobile vs desktop
- Use `ResponsiveRowColumn` for automatic row/column conversion based on screen size
- Create separate file for the mobile and desktop layout

## Translation Management

- **Adding New Translations**: Add keys to the appropriate domain file in both `ar/` and `en/` directories
- **Translation Keys**: Use descriptive, hierarchical keys (e.g., `auth.login.title`, `products.add.name`)
- **Domain Organization**: Keep related translations together in the same domain file
- **Testing**: Verify translations work in both Arabic and English locales
- **Error Handling**: The `MultiFileAssetLoader` automatically handles missing files with error logging

## Examples

### ✅ Good

```dart
Text(
  'auth.welcome_message'.tr(),
  style: Theme.of(context).textTheme.headlineMedium,
)

Container(
  padding: EdgeInsets.all(Sizes.paddingAll_16),
  child: Text(
    'common.button_text'.tr(),
    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
      color: Colors.blue,
    ),
  ),
)

// Domain-specific translations
Text(
  'products.add.title'.tr(),
  style: Theme.of(context).textTheme.titleLarge,
)
```

### ❌ Bad

```dart
Text(
  'Welcome to our app',
  style: TextStyle(
    fontSize: 24,
    fontWeight: FontWeight.bold,
    color: Colors.black,
  ),
)

Container(
  padding: EdgeInsets.all(16),
  child: Text('Click me'),
)

// Avoid mixing domains in keys
Text('auth.login.products.add.title'.tr()) // ❌ Mixed domains
```

## Debugging and Logging

- Use `debugPrint` instead of `print` for debugging
- The `MultiFileAssetLoader` automatically logs errors when translation files are missing
- Check console output for any translation loading errors

## Best Practices

- Use `AppPaths` for route paths
- For input fields use `CustomizedInputField` and give it a key
- Keep translation keys organized by domain
- Test translations in both languages regularly
- Use descriptive, hierarchical key names
- Avoid hardcoding any user-facing text
- The user experience should be tailored to the platform
- use lib/utils/snack_bar.dart for showing snackbars
