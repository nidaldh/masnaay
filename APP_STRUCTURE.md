# Mahaly Stocktaking App - Structure Documentation

## 1. Introduction

The Mahaly Stocktaking application is a mobile and potentially desktop application designed to assist with managing stock, sales, customers, expenses, and reporting. It is built using the Flutter framework, enabling cross-platform development.

The application follows a **Feature-based Architecture**, organizing code around distinct functionalities like Sales, Products, and Customers. **Provider** is used as the primary state management solution, and **GoRouter** handles navigation throughout the app.

This document outlines the key aspects of the application's structure to help developers understand its organization and how different parts of the codebase interact.

## 2. Core Features

Based on the project structure and functionality, the core features of the Mahaly Stocktaking app include:

*   **Authentication:** Handles user login (phone number + password), registration, OTP verification, password reset, and logout. Manages user sessions and store information upon login.
*   **Sales Management:** Allows users to create, view, and manage sales orders. Includes functionality for processing sales transactions (potentially linking to payment types).
*   **Product/Inventory Management:** Enables adding, editing, viewing, and possibly categorizing products. Likely involves tracking stock levels.
*   **Customer Management:** Functionality to add, view, and manage customer information. May include viewing customer statements or purchase history.
*   **Expense Tracking:** Allows users to record, categorize, and view business expenses.
*   **Reporting:** Provides various reports, likely including sales reports, possibly inventory summaries, expense reports, and customer statements.
*   **Purchase Management:** Functionality related to recording and managing purchases from vendors.
*   **Vendor Management:** Allows adding, viewing, and managing vendor information.
*   **Payment Management:** Handles different payment types (cash, checks) and tracks payments received from customers and payments made to vendors. Includes bank and check models.
*   **Warehouse Management:** Functionality specific to managing warehouse stock or locations (might be closely tied to Product/Inventory Management).
*   **Dashboard:** Provides a summary view or overview of key business metrics (e.g., sales totals, recent activity).
*   **Store Management:** Initial setup and potentially management of store details.

## 3. High-Level Project Structure

*   Overview of the root directories (`lib`, `assets`, `android`, `ios`, `macos`, `windows`, `test`).
*   Focus on the `lib` directory structure:

```mermaid
graph TD
    A[lib] --> B(main.dart);
    A --> C{Core Concepts};
    A --> D{Features};
    A --> E{Shared Components};

    C --> C1(const);
    C --> C2(l10n);
    C --> C3(utils);
    C --> C4(providers);
    C --> C5(models);
    C --> C6(widgets);
    C --> C7(screens);

    D --> D1(Auth);
    D --> D2(Sales);
    D --> D3(Products);
    D --> D4(Customers);
    D --> D5(Expenses);
    D --> D6(Reporting);
    D --> D7(... other features);

    E --> E1(models);
    E --> E2(widgets);
    E --> E3(utils);
    E --> E4(const);
```

## 4. Core Concepts & Shared Components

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

## 5. Feature Modules (Based on `lib/providers/` and `lib/screens/`)

This section details the structure and components of the application's core feature modules. Each module is organized around a specific business functionality and includes related providers, screens, models, and widgets.

### Authentication

*   **Provider:** `lib/providers/auth_provider.dart`
    *   Manages the authentication state of the user (logged in/out).
    *   Handles user registration, login, OTP verification, password reset, and logout logic.
    *   Interacts with the API client for authentication-related network requests.
    *   Utilizes `TokenManager` and `UserManager` for storing and retrieving user and token information locally.
    *   Notifies listeners (UI) of authentication state changes.
*   **Screens:** `lib/screens/auth/` directory and related files (e.g., login screen, registration screen, OTP screen).
    *   Provide the user interface for authentication flows.
    *   Interact with the `AuthProvider` to trigger authentication actions and react to state changes.
    *   May utilize widgets from `lib/widgets/auth/`.
*   **Models:** Relevant models from `lib/models/` and `lib/models/response/` (e.g., `UserModel`, `SuccessResponseModel`, `AuthFailedResponseModel`).
    *   Represent the data structures for user information and API responses related to authentication.
*   **Widgets:** Reusable UI components specific to authentication from `lib/widgets/auth/` (e.g., custom input fields for phone number/password).

### Sales Management

*   **Provider:** `lib/providers/sales_provider.dart`
    *   Manages the state related to sales orders, including fetching, creating, updating, and deleting orders.
    *   Handles the logic for calculating totals, managing items within an order, and processing payments.
    *   Interacts with the API client for sales-related network requests.
    *   May interact with other providers (e.g., `ProductProvider`, `CustomerProvider`) to retrieve necessary data.
*   **Screens:** `lib/screens/sales/` directory and related files (e.g., sales list screen, new order screen, order detail screen).
    *   Display sales information and provide interfaces for user interaction.
    *   Interact with the `SalesProvider` to display data and trigger sales actions.
    *   May utilize widgets from `lib/widgets/sales/`.
*   **Models:** Relevant models from `lib/models/` (e.g., `OrderModel`, models for order items, payment details).
    *   Represent the data structures for sales orders and related information.
*   **Widgets:** Reusable UI components specific to sales from `lib/widgets/sales/` (e.g., order item widgets, payment method selectors).

### Product/Inventory Management

*   **Provider:** `lib/providers/product_provider.dart`
    *   Manages the state related to products and inventory, including fetching, adding, editing, and deleting products.
    *   Handles logic for tracking stock levels, managing product categories, and potentially handling barcode scanning.
    *   Interacts with the API client for product-related network requests.
*   **Screens:** `lib/screens/products/` directory and related files (e.g., product list screen, add/edit product screen).
    *   Display product information and provide interfaces for managing inventory.
    *   Interact with the `ProductProvider` to display data and trigger product actions.
*   **Models:** Relevant models from `lib/models/` and `lib/models/product/` (e.g., `ProductModel`, category models).
    *   Represent the data structures for products and inventory details.
*   **Widgets:** Reusable UI components specific to products (e.g., product list items, forms for product details).

### Customer Management

*   **Provider:** `lib/providers/customer_provider.dart` (Note: This was in `lib/controllers/` and will be consolidated)
    *   Manages the state related to customers, including fetching, adding, editing, and deleting customer information.
    *   Handles logic for viewing customer details and potentially customer statements.
    *   Interacts with the API client for customer-related network requests.
*   **Screens:** `lib/screens/customer/` directory and related files (e.g., customer list screen, add/edit customer screen, customer detail screen).
    *   Provide the user interface for managing customers.
    *   Interact with the `CustomerProvider` to display data and trigger customer actions.
*   **Models:** Relevant models from `lib/models/` and `lib/models/customer_statement/` (e.g., `CustomerModel`, customer statement models).
    *   Represent the data structures for customer information and statements.
*   **Widgets:** Reusable UI components specific to customers (e.g., customer list items, forms for customer details).

### Expense Tracking

*   **Provider:** `lib/providers/expense_provider.dart`
    *   Manages the state related to expenses, including fetching, adding, editing, and deleting expense records.
    *   Handles logic for categorizing expenses and potentially generating expense reports.
    *   Interacts with the API client for expense-related network requests.
*   **Screens:** `lib/screens/expenses/` directory and related files (e.g., expense list screen, add/edit expense screen).
    *   Display expense information and provide interfaces for tracking expenses.
    *   Interact with the `ExpenseProvider` to display data and trigger expense actions.
*   **Models:** Relevant models from `lib/models/` (e.g., `ExpenseModel`, expense category models).
    *   Represent the data structures for expense records and categories.
*   **Widgets:** Reusable UI components specific to expenses (e.g., expense list items, forms for expense details).

### Reporting

*   **Provider:** `lib/providers/report_provider.dart` and `lib/controllers/sales_report_provider.dart` (Note: `SalesReportProvider` will be consolidated)
    *   Manages the state and logic for generating various reports (sales, inventory, expenses, customer statements).
    *   Interacts with the API client to fetch data for reports.
    *   May utilize utility classes for formatting and presenting report data (e.g., generating PDFs or CSVs).
*   **Screens:** `lib/screens/reports/` directory and related files (e.g., sales report screen, expense report screen).
    *   Display report parameters and the generated reports.
    *   Interact with the `ReportProvider` to generate and display reports.
    *   May utilize utility classes for formatting and presenting report data (e.g., generating PDFs or CSVs).
*   **Models:** Relevant models from `lib/models/` and `lib/models/report/` (e.g., models for report data structures).
    *   Represent the data structures for report data.
*   **Widgets:** Reusable UI components specific to reporting (e.g., date range selectors, report display widgets).

### Other Features (Warehouse, Payments, Dashboard, Store Management, Purchases, Vendors)

*   **Warehouse Management:**
    *   **Provider:** `lib/controllers/warehouse_provider.dart` (Note: This will be consolidated into `lib/providers/`)
        *   Manages state and logic related to warehouse operations and stock.
        *   Interacts with the API for warehouse-specific data.
    *   **Screens:** `lib/screens/warehouse_screen.dart` and potentially others in `lib/screens/warehouse/`.
        *   Provide UI for viewing and managing warehouse information.
    *   **Models:** Relevant models from `lib/models/`.
    *   **Widgets:** Relevant widgets from `lib/widgets/`.

*   **Payment Management:**
    *   **Provider:** `lib/providers/payment_provider.dart` and potentially others related to specific payment types (e.g., checks).
        *   Manages state and logic for handling different payment methods and transactions.
        *   Interacts with the API for payment-related data.
    *   **Screens:** `lib/screens/cash/`, `lib/screens/checks/` directories and related files.
        *   Provide UI for processing and viewing payments.
    *   **Models:** Relevant models from `lib/models/` (e.g., `BankModel`, `CheckModel`).
    *   **Widgets:** Relevant widgets from `lib/widgets/checks/` and others.

*   **Dashboard:**
    *   **Provider:** Likely interacts with various providers to gather data for the dashboard.
        *   May have a dedicated dashboard provider (`lib/models/dashboard_model.dart` suggests this possibility).
        *   Manages state and logic for displaying key metrics and summaries.
    *   **Screens:** `lib/screens/dashboard.dart`.
        *   Provides the main overview UI.
    *   **Models:** `lib/models/dashboard_model.dart` and others for summarized data.
    *   **Widgets:** Widgets for displaying dashboard elements.

*   **Store Management:**
    *   **Provider:** Likely integrated with `AuthProvider` or a separate provider.
        *   Manages state and logic for store-specific information.
    *   **Screens:** `lib/screens/create_store_screen.dart` and potentially others.
        *   Provide UI for setting up and managing store details.
    *   **Models:** `lib/models/store_model.dart`.
    *   **Widgets:** Widgets for store forms and details.

*   **Purchase Management:**
    *   **Provider:** `lib/providers/purchase_provider.dart`.
        *   Manages state and logic for tracking purchases from vendors.
        *   Interacts with the API for purchase data.
    *   **Screens:** Potentially screens in a `lib/screens/purchases/` directory (not explicitly listed but implied by the provider).
        *   Provide UI for recording and viewing purchases.
    *   **Models:** Relevant models from `lib/models/`.
    *   **Widgets:** Relevant widgets.

*   **Vendor Management:**
    *   **Provider:** `lib/providers/vendor_provider.dart` and `lib/providers/vendor_payment_provider.dart`.
        *   Manages state and logic for vendor information and payments to vendors.
        *   Interacts with the API for vendor data.
    *   **Screens:** Potentially screens in a `lib/screens/vendors/` directory (not explicitly listed but implied by the providers).
        *   Provide UI for managing vendors and vendor payments.
    *   **Models:** Relevant models from `lib/models/`.
    *   **Widgets:** Relevant widgets.

## 6. (Optional) Build & Deployment

*   Brief notes on generating builds for different platforms if needed.
*   Mention configuration files like `firebase.json`, `dmg.json`.