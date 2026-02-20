# Task 6.1: Update Navigation Items

## 📋 Objective

Add return system navigation items to the app's navigation menu with proper permissions integration.

## 🗂️ Files to Update

### Update Navigation Items

**File:** `lib/widgets/navigation/navigation_items.dart` (or equivalent navigation file)

**Changes to make:**

Add the return navigation items to your existing navigation structure. The exact implementation depends on your current navigation system, but here's the general approach:

```dart
// Add to your navigation items list/configuration

// Return management section
buildNavItem(
  context: context,
  icon: Icons.assignment_return,
  title: 'الإرجاعات',
  route: '/returns',
  theme: theme,
  onRouteChange: onRouteChange,
  selected: currentRoute == '/returns',
),

// If you have expandable sections, you might use:
NavigationSection(
  title: 'إدارة الإرجاعات',
  icon: Icons.assignment_return_outlined,
  children: [
    buildNavItem(
      context: context,
      icon: Icons.list_alt,
      title: 'قائمة الإرجاعات',
      route: '/returns',
      indent: true,
      theme: theme,
      onRouteChange: onRouteChange,
      selected: currentRoute == '/returns',
    ),
    buildNavItem(
      context: context,
      icon: Icons.add_circle_outline,
      title: 'إرجاع جديد',
      route: '/create-return',
      indent: true,
      theme: theme,
      onRouteChange: onRouteChange,
      selected: currentRoute == '/create-return',
    ),
  ],
),
```

### With Permissions Integration

If your navigation supports permissions checking, integrate with the permissions system:

```dart
// Check if user has permission to view returns
if (hasPermission(AppPermissions.screenReturnList)) {
  buildNavItem(
    context: context,
    icon: Icons.assignment_return,
    title: 'الإرجاعات',
    route: '/returns',
    theme: theme,
    onRouteChange: onRouteChange,
    selected: currentRoute == '/returns',
  ),
}

// Check if user can create returns
if (hasPermission(AppPermissions.actionCustomerReturnCreate) || 
    hasPermission(AppPermissions.actionSupplierReturnCreate)) {
  buildNavItem(
    context: context,
    icon: Icons.add_circle_outline,
    title: 'إرجاع جديد',
    route: '/create-return',
    indent: true,
    theme: theme,
    onRouteChange: onRouteChange,
    selected: currentRoute == '/create-return',
  ),
}
```

## 📱 Navigation Structure Options

### Option 1: Single Navigation Item

```dart
// Simple single item for returns
NavigationItemTile(
  context: context,
  icon: Icons.assignment_return,
  title: 'الإرجاعات',
  route: '/returns',
  theme: theme,
  selected: currentRoute == '/returns',
)
```

### Option 2: Expandable Section

```dart
// Expandable section with sub-items
ExpansionTile(
  leading: Icon(Icons.assignment_return_outlined),
  title: Text('إدارة الإرجاعات'),
  children: [
    NavigationItemTile(
      context: context,
      icon: Icons.list_alt,
      title: 'قائمة الإرجاعات',
      route: '/returns',
      indent: true,
      theme: theme,
      selected: currentRoute == '/returns',
    ),
    NavigationItemTile(
      context: context,
      icon: Icons.add_circle_outline,
      title: 'إنشاء إرجاع',
      route: '/create-return',
      indent: true,
      theme: theme,
      selected: currentRoute == '/create-return',
    ),
  ],
)
```

### Option 3: Grouped with Related Features

```dart
// Group with sales/purchase management
NavigationSection(
  title: 'العمليات التجارية',
  children: [
    // ... existing sales/purchase items ...
    
    NavigationItemTile(
      context: context,
      icon: Icons.assignment_return,
      title: 'الإرجاعات',
      route: '/returns',
      theme: theme,
      selected: currentRoute == '/returns',
    ),
  ],
)
```

## 🎨 Visual Design Guidelines

### Icons to Use

- **Main Returns**: `Icons.assignment_return` or `Icons.assignment_return_outlined`
- **Returns List**: `Icons.list_alt` or `Icons.inventory_2_outlined`
- **Create Return**: `Icons.add_circle_outline` or `Icons.add_box_outlined`
- **Customer Return**: `Icons.person_remove` or `Icons.person_remove_outlined`
- **Supplier Return**: `Icons.business_center` or `Icons.store_outlined`

### Text Labels (Arabic)

- **الإرجاعات** - Returns
- **قائمة الإرجاعات** - Returns List
- **إرجاع جديد** - New Return
- **إنشاء إرجاع** - Create Return
- **إدارة الإرجاعات** - Returns Management

### Styling Considerations

- Follow existing navigation item styling
- Use consistent spacing and typography
- Apply theme colors appropriately
- Ensure proper hover/selection states

## 🔐 Permissions Integration

### Permission Checks

```dart
// Check screen access permission
bool canViewReturns() {
  return hasPermission(AppPermissions.screenReturnList);
}

// Check creation permissions
bool canCreateCustomerReturns() {
  return hasPermission(AppPermissions.actionCustomerReturnCreate);
}

bool canCreateSupplierReturns() {
  return hasPermission(AppPermissions.actionSupplierReturnCreate);
}

bool canCreateAnyReturn() {
  return canCreateCustomerReturns() || canCreateSupplierReturns();
}
```

### Conditional Display

```dart
// Only show navigation items if user has permissions
if (canViewReturns()) {
  // Add returns navigation items
}

if (canCreateAnyReturn()) {
  // Add create return navigation item
}
```

## 📋 Implementation Steps

1. **Locate Navigation File**: Find your main navigation items file
2. **Add Return Items**: Insert return navigation items in appropriate location
3. **Add Permissions**: Integrate permission checks if supported
4. **Test Navigation**: Verify navigation works correctly
5. **Update Styling**: Ensure consistent visual design
6. **Test Permissions**: Verify permission-based visibility works

## ✅ Completion Criteria

- [ ] Return navigation items added to main navigation
- [ ] Proper icons and Arabic labels used
- [ ] Navigation routes point to correct screens
- [ ] Permission integration implemented (if applicable)
- [ ] Visual design matches existing navigation items
- [ ] Hover and selection states work correctly
- [ ] Navigation grouping makes logical sense
- [ ] All navigation links function properly
- [ ] Responsive design considerations addressed

## 📝 Notes

- Navigation structure should follow your app's existing patterns
- Consider where returns fit best in your navigation hierarchy
- Ensure proper permission checks to control access
- Test navigation on both mobile and desktop layouts
- Consider adding badge/count indicators if useful

## 🔗 Dependencies

- Requires completion of [Task 1.2: Update App Permissions](./task_1_2_update_app_permissions.md)
- Requires completion of [Task 1.3: Update Router Configuration](./task_1_3_update_router.md)
- Uses existing navigation components and patterns

## ⏭️ Next Tasks

After completion, proceed to [Task 7.1: Update Contact Provider](./task_7_1_update_contact_provider.md)
