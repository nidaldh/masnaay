# Understanding and Extending the Permission System

This document explains how the API-based permission system in this application functions and the steps to follow when adding new permission types.

## I. How the Permission Logic Works

The permission system controls user access to specific screens, UI elements (like buttons or fields), and actions within the application. It's driven by a list of permission strings fetched from the backend API after a user successfully logs in.

### A. Core Flow:

1.  **Login & Token Retrieval:** User logs in via `AuthProvider`. Upon successful authentication, an auth token and user data (including `UserType` - admin or user) are received.
2.  **Permission Fetching:**
    *   `AuthProvider`, after successful login or auto-login, calls `PermissionProvider.initializePermissions()`.
    *   If the `UserModel.userType` is `UserType.admin`, `PermissionProvider` flags the user as admin and skips fetching specific permissions from the API. Admins inherently have all permissions.
    *   If the user is not an admin, `PermissionProvider` uses `ApiClient.getUserPermissions()` to make a GET request to the `/me/permissions` backend endpoint.
3.  **Storing Permissions:**
    *   The fetched list of permission strings (e.g., `"screen.dashboard.view"`, `"action.product.create"`) is stored within the `PermissionProvider`.
    *   `PermissionProvider` also maintains an `isInitialized` flag, which becomes `true` once permissions are processed (either fetched or admin status confirmed).
4.  **Checking Permissions:**
    *   **Route Guards:** The GoRouter configuration (in `lib/const/router.dart`, using a helper in `lib/utils/router_utils.dart`) employs a redirect handler (`_redirectIfUnauthenticatedOrMissingPermission`). Before allowing navigation to a protected route, this handler:
        *   Checks if the user is authenticated.
        *   Checks if `PermissionProvider.isInitialized`.
        *   Checks for errors during permission fetching.
        *   Calls `PermissionProvider.hasPermission()`, `hasAllPermissions()`, or `hasAnyPermission()` with the required permission constant(s) for the route.
        *   If access is denied, the user is redirected to the `/access-denied` screen (`AccessDeniedScreen`).
    *   **UI Elements:** The `ProtectedWidget` (in `lib/widgets/common/protected_widget.dart`) is used to conditionally render UI components. It takes a permission key (or keys) and a `PermissionCheckMode` (`hasPermission`, `hasAllOf`, `hasAnyOf`). It internally uses `PermissionProvider` to determine if its child widget should be displayed or replaced (often with an empty `SizedBox`). Direct calls to `context.watch<PermissionProvider>().hasPermission(...)` can also be used in widget build methods.

### B. Key Components:

*   **`lib/const/app_permissions.dart` (`AppPermissions` class):**
    *   Contains static string constants for all known permission keys (e.g., `AppPermissions.screenDashboardView`). This ensures type safety and avoids typos.
*   **`lib/providers/permission_provider.dart` (`PermissionProvider` class):**
    *   The central state manager for permissions.
    *   Holds the list of fetched permissions, current user type, and initialization/error states.
    *   Provides methods: `initializePermissions()`, `clearPermissions()`, `hasPermission()`, `hasAllPermissions()`, `hasAnyPermission()`.
*   **`lib/utils/api_client.dart` (`ApiClient` class):**
    *   Contains the `getUserPermissions()` method to fetch permissions from the backend.
*   **`lib/auth_provider.dart` (`AuthProvider` class):**
    *   Orchestrates calling `PermissionProvider.initializePermissions()` on login/auto-login and `clearPermissions()` on logout.
*   **`lib/utils/router_utils.dart` (and `lib/const/router.dart`):**
    *   Defines the route guard logic (`_redirectIfUnauthenticatedOrMissingPermission`) used by GoRouter.
*   **`lib/widgets/common/protected_widget.dart` (`ProtectedWidget` class):**
    *   A reusable widget to easily show/hide UI elements based on permissions.
*   **`lib/screens/common/access_denied_screen.dart` (`AccessDeniedScreen` class):**
    *   The screen displayed when a route guard denies access.
*   **`lib/main.dart`:**
    *   Initializes and provides `PermissionProvider` globally.
    *   Handles the initial app loading sequence, ensuring permissions are processed before the main UI is shown.

## II. Adding a New Permission Type

When a new permission needs to be added to the system (e.g., to control access to a new feature or a more granular action):

1.  **Backend API Update:**
    *   Ensure the new permission string (e.g., `"feature.new_module.view"`) is defined and can be returned by the `/me/permissions` API endpoint for users/roles that should have this permission.

2.  **Frontend Code Updates:**
    *   **a. Add Constant:**
        *   Open `lib/const/app_permissions.dart`.
        *   Add a new static constant string for the new permission. Choose a descriptive camelCase name.
            ```dart
            // Example:
            static const String featureNewModuleView = "feature.new_module.view";
            ```
    *   **b. (Optional) Update `getAllPermissions()`:**
        *   If you maintain the `getAllPermissions()` method in `AppPermissions` for any reason (e.g., comprehensive lists, though admin checks don't rely on it now), add the new constant there too.
    *   **c. Apply in UI/Routing:**
        *   **For UI Elements:** If the new permission controls a widget (button, field, card, etc.), wrap that widget with `ProtectedWidget` in its respective screen/widget file.
            ```dart
            // Example:
            ProtectedWidget(
              permissionKey: AppPermissions.featureNewModuleView,
              child: YourNewFeatureWidget(),
            )
            ```
        *   **For Routes:** If the new permission controls access to an entire screen/route, update the `GoRoute` definition in `lib/const/router.dart`. Add or modify the `redirect` call to include the new permission in `requiredPermissionsAllOf` (or `requiredPermissionsOneOf` if applicable) within the `_redirectIfUnauthenticatedOrMissingPermission` function call.
            ```dart
            // Example:
            GoRoute(
              path: '/new-module',
              builder: (context, state) => NewModuleScreen(),
              redirect: (context, state) => _redirectIfUnauthenticatedOrMissingPermission(
                context,
                state,
                requiredPermissionsAllOf: [AppPermissions.featureNewModuleView],
              ),
            ),
            ```
    *   **d. Add Tests:**
        *   **`PermissionProvider` Tests (`test/providers/permission_provider_test.dart`):** Add test cases to verify `hasPermission`, `hasAllPermissions`, etc., behave correctly with the new permission string for both regular users (who have/don't have it) and admin users.
        *   **`ProtectedWidget` Tests (`test/widgets/common/protected_widget_test.dart`):** If the new permission introduces a unique way `ProtectedWidget` might be used, add a relevant test case. Usually, existing tests for `ProtectedWidget` are generic enough.
        *   **Screen/Widget Tests:** For the screen/widget where you applied the new permission, add widget tests to verify the UI element is correctly shown/hidden based on the new permission.
        *   **Router Tests (`test/navigation/router_permission_test.dart`):** If you protected a new route, add test cases to verify the redirect logic for users with and without the new permission.
        *   **Integration Tests (`integration_test/permission_flow_test.dart`):** Add or modify an integration test scenario to include checking the new permission's effect on UI or navigation after a mock login. This involves updating the mock API response for `/me/permissions` to include/exclude the new permission for different test users.

By following these steps, the new permission will be integrated consistently into the application's security model.