# Task 3.2: Create Return Method Selector Widget

## 📋 Objective

Create a widget that allows users to select between "Select Products" (with inventory updates) and "Note Only" (without inventory changes) processing methods.

## 🗂️ Files to Create

### Create Return Method Selector Widget

**File:** `lib/screens/return/widgets/return_method_selector.dart`

```dart
import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:mahaly/providers/return_provider.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:provider/provider.dart';

class ReturnMethodSelector extends StatelessWidget {
  const ReturnMethodSelector({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return Consumer<ReturnProvider>(
      builder: (context, returnProvider, child) {
        return Card(
          elevation: Sizes.elevation_2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(Sizes.radius_12),
          ),
          child: Padding(
            padding: EdgeInsets.all(Sizes.paddingAll_16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'طريقة المعالجة',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: Sizes.height_16),
                _buildMethodOption(
                  context,
                  theme,
                  returnProvider,
                  true,
                  'اختيار منتجات',
                  'تحديث المخزون تلقائياً',
                  Icons.inventory,
                  Colors.orange,
                ),
                SizedBox(height: Sizes.height_12),
                _buildMethodOption(
                  context,
                  theme,
                  returnProvider,
                  false,
                  'ملاحظة فقط',
                  'بدون تغيير المخزون',
                  Icons.note_alt,
                  Colors.grey,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildMethodOption(
    BuildContext context,
    ThemeData theme,
    ReturnProvider returnProvider,
    bool hasProducts,
    String title,
    String subtitle,
    IconData icon,
    Color color,
  ) {
    final isSelected = returnProvider.hasProducts == hasProducts;
    
    return InkWell(
      onTap: () => returnProvider.setHasProducts(hasProducts),
      borderRadius: BorderRadius.circular(Sizes.radius_8),
      child: Container(
        padding: EdgeInsets.all(Sizes.paddingAll_12),
        decoration: BoxDecoration(
          border: Border.all(
            color: isSelected ? color : Colors.grey.shade300,
            width: isSelected ? 2 : 1,
          ),
          borderRadius: BorderRadius.circular(Sizes.radius_8),
          color: isSelected ? color.withOpacity(0.1) : null,
        ),
        child: Row(
          children: [
            Radio<bool>(
              value: hasProducts,
              groupValue: returnProvider.hasProducts,
              onChanged: (value) => returnProvider.setHasProducts(value!),
              activeColor: color,
            ),
            SizedBox(width: Sizes.width_8),
            Icon(icon, color: color, size: Sizes.iconSize_24),
            SizedBox(width: Sizes.width_12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: isSelected ? color : null,
                    ),
                  ),
                  SizedBox(height: Sizes.height_4),
                  Text(
                    subtitle,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: Colors.grey.shade600,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
```

## 🎨 Widget Features

### Processing Methods

#### **Select Products Mode (hasProducts = true)**
- **Color**: Orange theme
- **Icon**: Inventory icon
- **Functionality**: Shows product selection interface
- **Inventory Effect**: Updates stock quantities automatically
- **Use Case**: When user wants to specify exact products and quantities

#### **Note Only Mode (hasProducts = false)**  
- **Color**: Grey theme
- **Icon**: Note icon
- **Functionality**: Shows manual amount entry
- **Inventory Effect**: No stock changes
- **Use Case**: For reference/documentation purposes only

### Visual Design

- **Consistent Layout**: Matches ReturnTypeSelector design
- **Color Coding**: Orange for products mode, Grey for note-only mode
- **Clear Icons**: Inventory icon vs Note icon for easy identification
- **Interactive Feedback**: Border highlighting and background tinting

### State Management

- **Provider Integration**: Uses ReturnProvider.hasProducts
- **Auto-Clearing**: Clears products when switching to note-only mode
- **Real-time Updates**: UI reflects current selection immediately

## 📱 Usage Example

```dart
// In your return screen
Column(
  children: [
    const ReturnTypeSelector(),
    SizedBox(height: 16),
    const ReturnMethodSelector(),
    SizedBox(height: 16),
    // Conditional content based on hasProducts
    Consumer<ReturnProvider>(
      builder: (context, provider, child) {
        return provider.hasProducts 
          ? ProductSelectionWidget()
          : ManualEntryWidget();
      },
    ),
  ],
)
```

## 🔄 Business Logic Integration

When user selects different methods:

```dart
// Products Mode Selected
returnProvider.setHasProducts(true);
// - Shows product selection interface
// - Enables inventory tracking
// - Requires product validation

// Note Only Mode Selected  
returnProvider.setHasProducts(false);
// - Shows manual entry fields
// - No inventory changes
// - Clears selected products
// - Only requires total amount
```

## ✅ Completion Criteria

- [ ] ReturnMethodSelector widget created with complete functionality
- [ ] Two processing method options implemented
- [ ] Proper color coding (Orange for products, Grey for note-only)
- [ ] Radio button functionality working correctly
- [ ] Integration with ReturnProvider.hasProducts
- [ ] Visual feedback on selection (border, background)
- [ ] Proper clearing of products when switching to note-only
- [ ] Arabic text support and styling
- [ ] Responsive design using app size constants
- [ ] Interactive tap handling throughout the option area

## 📝 Notes

- Widget design matches ReturnTypeSelector for consistency
- Orange color indicates active inventory management
- Grey color indicates passive documentation mode
- Automatically clears product selections when switching to note-only
- Essential for determining which UI components to show next

## 🔗 Dependencies

- Requires completion of [Task 2.1: Create Return Provider](./task_2_1_create_return_provider.md)
- Uses existing `Sizes` utility class
- Integrates with `ReturnProvider.hasProducts` state

## ⏭️ Next Tasks

After completion, proceed to [Task 3.3: Create Return Product Card Widget](./task_3_3_return_product_card.md)
