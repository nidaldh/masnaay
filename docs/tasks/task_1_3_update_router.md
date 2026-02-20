# Task 1.3: Update Router Configuration

## 📋 Objective

Add return system routes to the app's router configuration to enable navigation to return screens.

## 🗂️ Files to Update

### Update Router Configuration

**File:** `lib/const/router.dart`

**Routes to add:**

```dart
// Add these routes to your existing router configuration

// Return List Screen
'/returns': (context) => const ReturnListScreen(),

// Create New Return Screen  
'/create-return': (context) => const ReturnScreen(),

// Edit Existing Return Screen
'/edit-return': (context) => const ReturnScreen(isEdit: true),
```

## 📝 Implementation Steps

1. **Locate the router configuration** in `lib/const/router.dart`
2. **Find the routes map** where other screen routes are defined
3. **Add the return routes** following the existing naming pattern
4. **Import statements** will be added later when screens are created

## 💡 Route Usage Examples

These routes will be used throughout the app like this:

```dart
// Navigate to returns list
Navigator.pushNamed(context, '/returns');

// Navigate to create return screen
Navigator.pushNamed(context, '/create-return');

// Navigate to edit return screen with return ID
Navigator.pushNamed(
  context, 
  '/edit-return',
  arguments: {'returnId': 123}
);
```

## 🔧 Router Integration

The routes should follow your existing router pattern. If you're using a different routing system (like GoRouter), adapt the syntax accordingly:

### For GoRouter (if applicable):

```dart
GoRoute(
  path: '/returns',
  builder: (context, state) => const ReturnListScreen(),
),
GoRoute(
  path: '/create-return',
  builder: (context, state) => const ReturnScreen(),
),
GoRoute(
  path: '/edit-return/:id',
  builder: (context, state) => ReturnScreen(
    isEdit: true,
    returnId: int.tryParse(state.params['id'] ?? ''),
  ),
),
```

### For Named Routes (traditional):

```dart
case '/returns':
  return MaterialPageRoute(builder: (context) => const ReturnListScreen());
case '/create-return':
  return MaterialPageRoute(builder: (context) => const ReturnScreen());
case '/edit-return':
  return MaterialPageRoute(
    builder: (context) => const ReturnScreen(isEdit: true)
  );
```

## ✅ Completion Criteria

- [ ] Return list route added (`/returns`)
- [ ] Create return route added (`/create-return`)  
- [ ] Edit return route added (`/edit-return`)
- [ ] Routes follow existing app routing patterns
- [ ] No syntax errors in router configuration
- [ ] Route paths are consistent with app conventions

## 📝 Notes

- Import statements for screens will be added when the actual screen files are created
- Route names should be consistent with existing app navigation patterns
- Consider parameter passing for edit functionality
- Routes will be integrated with navigation items in later tasks

## 🔗 Dependencies

- Requires completion of [Task 1.2: Update App Permissions](./task_1_2_update_app_permissions.md)

## ⏭️ Next Tasks

After completion, proceed to [Task 2.1: Create Return Provider](./task_2_1_create_return_provider.md)
