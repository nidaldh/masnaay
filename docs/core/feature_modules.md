# Mahaly Stocktaking App - Feature Modules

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