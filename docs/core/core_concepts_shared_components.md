# Mahaly Stocktaking App - Core Concepts & Shared Components

*   **State Management (`provider`):**
    The application utilizes the `provider` package for state management. This package simplifies managing the application's state and making it accessible to different widgets.
    *   **`ChangeNotifier`:** Classes that manage a specific piece of state extend `ChangeNotifier`. They notify their listeners when the state changes, triggering UI updates. Examples include `AuthProvider` (`lib/auth_provider.dart`) and other classes within the `lib/providers/` directory. Note that classes previously in `lib/controllers/` are being consolidated into `lib/providers/` to centralize state management logic.
    *   **`ChangeNotifierProvider`:** This widget is used to provide an instance of a `ChangeNotifier` to its descendants in the widget tree. This makes the state managed by the `ChangeNotifier` available to widgets lower down.
    *   **Accessing State:** Widgets can access the provided state using:
        *   `Consumer`: A widget that rebuilds when the state it listens to changes.
        *   `context.watch<T>()`: Listens to changes in a provider of type `T` and rebuilds the widget when the state changes.
        *   `context.read<T>()`: Accesses a provider of type `T` without listening for changes (useful for triggering events or accessing state in callbacks).

*   **Navigation (`go_router`):**
    Navigation within the application is managed using the `go_router` package. This declarative routing package simplifies navigation flows and deep linking.
    *   **Route Definition:** Application routes are defined in `lib/const/router.dart`. This file contains the `GoRouter` configuration, mapping URL paths to specific screens.
    *   **Performing Navigation:** Navigation is typically performed using extension methods on the `BuildContext`, such as `context.go('/path')` for navigating to a specific route and replacing the current stack, or `context.push('/path')` for adding a new route onto the stack.

*   **API Interaction:**
    API communication is handled through `lib/utils/api_client.dart`, which likely wraps the `dio` package for making HTTP requests. This client is responsible for interacting with the backend API. The application also utilizes a custom `api_service_package`, which suggests a shared library or module for API-related functionalities, potentially handling request formatting, error handling, or specific API endpoints.

*   **Local Storage (`shared_preferences`):**
    The application uses `shared_preferences` for simple local data storage. Utility classes like `lib/utils/token_manager.dart` and `lib/utils/user_manager.dart` abstract the direct usage of `shared_preferences` to manage specific data like authentication tokens and user information.

*   **Models (`lib/models/`):**
    The `lib/models/` directory contains the data structures used throughout the application. These models represent the shape of the data, often corresponding to the data received from the API or used within the application's logic and UI. Examples include `UserModel`, `OrderModel`, `ProductModel`, etc. Subdirectories within `lib/models/` (like `customer_statement/`, `product/`, `report/`, `response/`) further organize models by feature or purpose.

*   **Widgets (`lib/widgets/`):**
    The `lib/widgets/` directory houses reusable UI components used across different screens and features. These widgets are designed to be modular and promote consistency in the user interface. Examples include custom input fields, dialogs, and other common UI elements. Subdirectories within `lib/widgets/` (like `auth/`, `checks/`, `common/`, `sales/`) organize widgets by the features they are primarily used in or by their general applicability.

*   **Utils (`lib/utils/`):**
    The `lib/utils/` directory contains various utility functions and helper classes used across the application. These include common functionalities like date formatting (`date_formatter.dart`), number formatting (`number_formatter.dart`), validation (`validators.dart`), and other shared services (`options_service.dart`, `share_order_util.dart`, `snack_bar.dart`, `sizes.dart`). This directory serves as a collection of helpful tools that don't belong to a specific feature or core concept.

*   **Constants (`lib/const/`):**
    The `lib/const/` directory stores application-wide constants, enums, and other static values. This includes definitions for router paths (`router.dart`), common values (`common.dart`), enumerations (`enums.dart`, `payment_type_enum.dart`, `store_type.dart`), and other configuration details that are used throughout the codebase. Centralizing these values helps maintain consistency and makes it easier to manage application-wide settings.

*   **Localization (`lib/l10n/`):**
    The `lib/l10n/` directory is dedicated to the application's internationalization and localization files. This is where `.arb` files (like `intl_ar_SA.arb`) are located, which contain the translated strings and messages for different languages and regions. The Flutter localization system uses these files to provide a localized user experience.