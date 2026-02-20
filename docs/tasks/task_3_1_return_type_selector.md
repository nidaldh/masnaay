# Task 3.1: Create Return Type Selector Widget

## 📋 Objective

Create a widget that allows users to select between customer return and supplier return types with clear visual indicators.

## 🗂️ Files to Create

### Create Return Type Selector Widget  

**File:** `lib/screens/return/widgets/return_type_selector.dart`

```dart
import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:mahaly/providers/return_provider.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:provider/provider.dart';

class ReturnTypeSelector extends StatelessWidget {
  const ReturnTypeSelector({super.key});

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
                  'نوع الإرجاع',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: Sizes.height_16),
                _buildReturnTypeOption(
                  context,
                  theme,
                  returnProvider,
                  ReturnType.customerReturn,
                  'إرجاع عميل',
                  'العميل يُرجع منتجات للمتجر',
                  Icons.person_remove,
                  Colors.green,
                ),
                SizedBox(height: Sizes.height_12),
                _buildReturnTypeOption(
                  context,
                  theme,
                  returnProvider,
                  ReturnType.supplierReturn,
                  'إرجاع مورد',
                  'المتجر يُرجع منتجات للمورد',
                  Icons.business_center,
                  Colors.blue,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildReturnTypeOption(
    BuildContext context,
    ThemeData theme,
    ReturnProvider returnProvider,
    ReturnType type,
    String title,
    String subtitle,
    IconData icon,
    Color color,
  ) {
    final isSelected = returnProvider.returnType == type;
    
    return InkWell(
      onTap: () => returnProvider.setReturnType(type),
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
            Radio<ReturnType>(
              value: type,
              groupValue: returnProvider.returnType,
              onChanged: (value) => returnProvider.setReturnType(value!),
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

### Visual Design
- **Card Layout**: Clean card design with rounded corners
- **Color Coding**: Green for customer returns, blue for supplier returns
- **Selection Indicators**: Radio buttons and border highlighting
- **Icons**: Clear visual icons for each return type

### User Experience  
- **Clear Labels**: Arabic titles with descriptive subtitles
- **Interactive**: Tap anywhere on option to select
- **Visual Feedback**: Color changes and opacity effects on selection
- **Responsive**: Uses app's size constants for consistency

### Functionality
- **State Management**: Integrates with ReturnProvider
- **Auto-Update**: UI updates when return type changes
- **Contact Clearing**: Automatically clears contact selection when type changes

## 📱 Usage Example

```dart
// In your return screen
Column(
  children: [
    const ReturnTypeSelector(),
    SizedBox(height: 16),
    // Other widgets...
  ],
)
```

## ✅ Completion Criteria

- [ ] ReturnTypeSelector widget created with complete functionality
- [ ] Proper integration with ReturnProvider using Consumer
- [ ] Visual design matches app's design system
- [ ] Interactive selection with proper feedback
- [ ] Color coding for different return types
- [ ] Radio button functionality working
- [ ] Responsive design using app's size constants
- [ ] Arabic text support and proper styling
- [ ] Proper tap handling and state updates

## 📝 Notes

- Widget follows app's existing design patterns
- Uses Consumer pattern for state management
- Color scheme: Green for customer returns, Blue for supplier returns
- Includes descriptive subtitles to help users understand each option
- Automatically clears contact selection when return type changes

## 🔗 Dependencies

- Requires completion of [Task 2.1: Create Return Provider](./task_2_1_create_return_provider.md)
- Uses existing `Sizes` utility class
- Integrates with `ReturnProvider` and `ReturnType` enum

## ⏭️ Next Tasks

After completion, proceed to [Task 3.2: Create Return Method Selector Widget](./task_3_2_return_method_selector.md)
