# Task 3.4: Create Return Summary Card Widget

## 📋 Objective

Create a summary card widget that displays return totals, discount, and final amount with clear visual formatting.

## 🗂️ Files to Create

### Create Return Summary Card Widget

**File:** `lib/screens/return/widgets/return_summary_card.dart`

```dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mahaly/providers/return_provider.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/utils/number_formatter.dart';
import 'package:mahaly/widgets/custom_text_field.dart';
import 'package:provider/provider.dart';

class ReturnSummaryCard extends StatelessWidget {
  const ReturnSummaryCard({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return Consumer<ReturnProvider>(
      builder: (context, returnProvider, child) {
        final subTotal = returnProvider.getSubTotal();
        final discount = returnProvider.discount;
        final finalTotal = returnProvider.getFinalTotal();
        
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
                // Header
                Row(
                  children: [
                    Icon(
                      Icons.receipt_long,
                      color: theme.primaryColor,
                      size: Sizes.iconSize_24,
                    ),
                    SizedBox(width: Sizes.width_8),
                    Text(
                      'ملخص الإرجاع',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: theme.primaryColor,
                      ),
                    ),
                  ],
                ),
                
                SizedBox(height: Sizes.height_16),
                
                // Return Type Indicator
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: Sizes.paddingAll_12,
                    vertical: Sizes.paddingAll_6,
                  ),
                  decoration: BoxDecoration(
                    color: returnProvider.returnType == ReturnType.customerReturn
                        ? Colors.green.withOpacity(0.1)
                        : Colors.blue.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(Sizes.radius_6),
                    border: Border.all(
                      color: returnProvider.returnType == ReturnType.customerReturn
                          ? Colors.green.withOpacity(0.3)
                          : Colors.blue.withOpacity(0.3),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        returnProvider.returnType == ReturnType.customerReturn
                            ? Icons.person_remove
                            : Icons.business_center,
                        size: Sizes.iconSize_16,
                        color: returnProvider.returnType == ReturnType.customerReturn
                            ? Colors.green.shade700
                            : Colors.blue.shade700,
                      ),
                      SizedBox(width: Sizes.width_4),
                      Text(
                        returnProvider.returnType == ReturnType.customerReturn
                            ? 'إرجاع عميل'
                            : 'إرجاع مورد',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: returnProvider.returnType == ReturnType.customerReturn
                              ? Colors.green.shade700
                              : Colors.blue.shade700,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
                
                SizedBox(height: Sizes.height_16),
                
                // Contact Information
                if (returnProvider.selectedContactName != null) ...[
                  _buildInfoRow(
                    context,
                    'العميل/المورد',
                    returnProvider.selectedContactName!,
                    Icons.person,
                  ),
                  SizedBox(height: Sizes.height_8),
                ],
                
                // Processing Method
                _buildInfoRow(
                  context,
                  'طريقة المعالجة',
                  returnProvider.hasProducts ? 'منتجات محددة' : 'ملاحظة فقط',
                  returnProvider.hasProducts ? Icons.inventory : Icons.note_alt,
                ),
                
                SizedBox(height: Sizes.height_16),
                Divider(color: Colors.grey.shade300),
                SizedBox(height: Sizes.height_16),
                
                // Financial Summary
                _buildAmountRow(
                  context,
                  'المبلغ الفرعي',
                  subTotal,
                  false,
                ),
                
                SizedBox(height: Sizes.height_12),
                
                // Discount Input
                Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: Text(
                        'الخصم',
                        style: theme.textTheme.bodyMedium,
                      ),
                    ),
                    Expanded(
                      flex: 3,
                      child: CustomTextField(
                        initialValue: discount.toString(),
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        inputFormatters: [
                          FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*')),
                        ],
                        onChanged: (value) {
                          final newDiscount = double.tryParse(value) ?? 0;
                          returnProvider.setDiscount(newDiscount);
                        },
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: Sizes.paddingAll_8,
                          vertical: Sizes.paddingAll_6,
                        ),
                        textAlign: TextAlign.left,
                        prefixIcon: Icon(
                          Icons.remove_circle_outline,
                          size: Sizes.iconSize_18,
                          color: Colors.orange.shade600,
                        ),
                      ),
                    ),
                  ],
                ),
                
                SizedBox(height: Sizes.height_16),
                Divider(color: Colors.grey.shade300, thickness: 2),
                SizedBox(height: Sizes.height_16),
                
                // Final Total
                _buildAmountRow(
                  context,
                  'المبلغ الإجمالي',
                  finalTotal,
                  true,
                ),
                
                // Products Count (if applicable)
                if (returnProvider.hasProducts && returnProvider.selectedProducts.isNotEmpty) ...[
                  SizedBox(height: Sizes.height_12),
                  Container(
                    padding: EdgeInsets.all(Sizes.paddingAll_8),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade100,
                      borderRadius: BorderRadius.circular(Sizes.radius_6),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.inventory_2_outlined,
                          size: Sizes.iconSize_16,
                          color: Colors.grey.shade600,
                        ),
                        SizedBox(width: Sizes.width_8),
                        Text(
                          'عدد المنتجات: ${returnProvider.selectedProducts.length}',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: Colors.grey.shade600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildInfoRow(
    BuildContext context,
    String label,
    String value,
    IconData icon,
  ) {
    final theme = Theme.of(context);
    
    return Row(
      children: [
        Icon(
          icon,
          size: Sizes.iconSize_16,
          color: Colors.grey.shade600,
        ),
        SizedBox(width: Sizes.width_8),
        Expanded(
          flex: 2,
          child: Text(
            label,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: Colors.grey.shade600,
            ),
          ),
        ),
        Expanded(
          flex: 3,
          child: Text(
            value,
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w500,
            ),
            textAlign: TextAlign.left,
          ),
        ),
      ],
    );
  }

  Widget _buildAmountRow(
    BuildContext context,
    String label,
    double amount,
    bool isTotal,
  ) {
    final theme = Theme.of(context);
    
    return Row(
      children: [
        Expanded(
          flex: 2,
          child: Text(
            label,
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
              fontSize: isTotal ? 16 : null,
            ),
          ),
        ),
        Expanded(
          flex: 3,
          child: Container(
            padding: EdgeInsets.symmetric(
              horizontal: Sizes.paddingAll_12,
              vertical: isTotal ? Sizes.paddingAll_10 : Sizes.paddingAll_6,
            ),
            decoration: BoxDecoration(
              color: isTotal 
                  ? theme.primaryColor.withOpacity(0.1)
                  : Colors.grey.shade50,
              borderRadius: BorderRadius.circular(Sizes.radius_6),
              border: Border.all(
                color: isTotal 
                    ? theme.primaryColor.withOpacity(0.3)
                    : Colors.grey.shade300,
                width: isTotal ? 2 : 1,
              ),
            ),
            child: Text(
              NumFormat.currency(amount),
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: isTotal ? FontWeight.bold : FontWeight.w500,
                color: isTotal ? theme.primaryColor : null,
                fontSize: isTotal ? 16 : null,
              ),
              textAlign: TextAlign.center,
            ),
          ),
        ),
      ],
    );
  }
}
```

## 🎨 Widget Features

### Summary Information Display

- **Return Type Indicator**: Color-coded badge showing customer/supplier return
- **Contact Information**: Shows selected customer or supplier name
- **Processing Method**: Indicates products vs note-only mode
- **Products Count**: Shows number of selected products (when applicable)

### Financial Calculations

- **Subtotal Display**: Shows calculated subtotal from products/manual entry
- **Discount Input**: Editable discount field with real-time updates
- **Final Total**: Prominently displayed final amount after discount
- **Currency Formatting**: All amounts properly formatted

### Visual Design

- **Card Layout**: Clean card design with proper elevation
- **Color Coding**: Different colors for customer vs supplier returns
- **Icons**: Contextual icons for each piece of information
- **Dividers**: Clear separation between information sections
- **Emphasis**: Final total highlighted with larger text and colors

## 📱 Usage Example

```dart
// In return screen (desktop layout)
Expanded(
  flex: 1,
  child: SingleChildScrollView(
    padding: EdgeInsets.all(16),
    child: Column(
      children: [
        const ReturnTypeSelector(),
        SizedBox(height: 16),
        _buildContactSelector(),
        SizedBox(height: 16),
        const ReturnMethodSelector(),
        SizedBox(height: 16),
        const ReturnSummaryCard(), // Shows live summary
      ],
    ),
  ),
),
```

## 🔄 Real-time Updates

### State Integration

```dart
// Updates automatically when:
// - Return type changes
// - Contact is selected/changed
// - Processing method changes
// - Products are added/removed/modified
// - Quantities or prices change
// - Discount is modified
```

### Calculations

- **Subtotal**: Auto-calculated from products or manual entry
- **Discount**: User-editable with immediate effect on total
- **Final Total**: subtotal - discount
- **Validation**: Ensures discount doesn't exceed subtotal

## ✅ Completion Criteria

- [ ] ReturnSummaryCard widget created with complete functionality
- [ ] Return type indicator with proper color coding
- [ ] Contact information display (when selected)
- [ ] Processing method indicator
- [ ] Subtotal calculation and display
- [ ] Discount input field with validation
- [ ] Final total calculation and display
- [ ] Products count display (when applicable)
- [ ] Currency formatting for all amounts
- [ ] Real-time updates from provider changes
- [ ] Proper visual hierarchy and styling
- [ ] Icons and visual indicators throughout
- [ ] Responsive layout with proper spacing

## 📝 Notes

- Widget provides comprehensive overview of return details
- Automatically updates when any provider state changes
- Discount field allows for flexible pricing adjustments
- Visual design emphasizes the final total amount
- Color coding helps distinguish between return types
- Integrates seamlessly with provider state management

## 🔗 Dependencies

- Requires completion of [Task 2.1: Create Return Provider](./task_2_1_create_return_provider.md)
- Uses existing `CustomTextField` widget
- Uses existing `NumFormat` utility class
- Uses existing `Sizes` utility class

## ⏭️ Next Tasks

After completion, proceed to [Task 4.1: Create Main Return Screen](./task_4_1_main_return_screen.md)
