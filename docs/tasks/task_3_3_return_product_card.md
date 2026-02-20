# Task 3.3: Create Return Product Card Widget

## 📋 Objective

Create a widget that displays selected products in returns with quantity and price editing capabilities, following the purchase screen pattern.

## 🗂️ Files to Create

### Create Return Product Card Widget

**File:** `lib/screens/return/widgets/return_product_card.dart`

```dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mahaly/models/return/return_product_model.dart';
import 'package:mahaly/providers/return_provider.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/utils/number_formatter.dart';
import 'package:mahaly/widgets/custom_text_field.dart';
import 'package:provider/provider.dart';

class ReturnProductCard extends StatelessWidget {
  final ReturnProductModel product;
  final VoidCallback? onRemove;

  const ReturnProductCard({
    super.key,
    required this.product,
    this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return Consumer<ReturnProvider>(
      builder: (context, returnProvider, child) {
        final quantity = returnProvider.selectedProducts[product] ?? 1;
        final customPrice = returnProvider.customPrices[product] ?? product.unitPrice;
        final totalPrice = quantity * customPrice;
        final validationMessage = returnProvider.validationMessages[product];
        
        return Card(
          elevation: Sizes.elevation_1,
          margin: EdgeInsets.only(bottom: Sizes.height_8),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(Sizes.radius_8),
            side: validationMessage != null 
                ? BorderSide(color: Colors.red.shade300, width: 1)
                : BorderSide.none,
          ),
          child: Padding(
            padding: EdgeInsets.all(Sizes.paddingAll_12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Product Header
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        product.productName,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (onRemove != null)
                      IconButton(
                        onPressed: onRemove,
                        icon: Icon(
                          Icons.close,
                          color: Colors.red.shade400,
                          size: Sizes.iconSize_20,
                        ),
                        constraints: BoxConstraints(
                          minWidth: Sizes.size_32,
                          minHeight: Sizes.size_32,
                        ),
                        padding: EdgeInsets.zero,
                      ),
                  ],
                ),
                
                SizedBox(height: Sizes.height_12),
                
                // Quantity and Price Row
                Row(
                  children: [
                    // Quantity Input
                    Expanded(
                      flex: 2,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'الكمية',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: Colors.grey.shade600,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          SizedBox(height: Sizes.height_4),
                          CustomTextField(
                            initialValue: quantity.toString(),
                            keyboardType: const TextInputType.numberWithOptions(decimal: true),
                            inputFormatters: [
                              FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*')),
                            ],
                            onChanged: (value) {
                              final newQuantity = double.tryParse(value) ?? 0;
                              returnProvider.setProductQuantity(product, newQuantity);
                            },
                            contentPadding: EdgeInsets.symmetric(
                              horizontal: Sizes.paddingAll_8,
                              vertical: Sizes.paddingAll_6,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                    
                    SizedBox(width: Sizes.width_12),
                    
                    // Unit Price Input
                    Expanded(
                      flex: 3,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'سعر الوحدة',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: Colors.grey.shade600,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          SizedBox(height: Sizes.height_4),
                          CustomTextField(
                            initialValue: customPrice.toStringAsFixed(2),
                            keyboardType: const TextInputType.numberWithOptions(decimal: true),
                            inputFormatters: [
                              FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*')),
                            ],
                            onChanged: (value) {
                              final newPrice = double.tryParse(value) ?? 0;
                              returnProvider.setCustomPrice(product, newPrice);
                            },
                            contentPadding: EdgeInsets.symmetric(
                              horizontal: Sizes.paddingAll_8,
                              vertical: Sizes.paddingAll_6,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                    
                    SizedBox(width: Sizes.width_12),
                    
                    // Total Price Display
                    Expanded(
                      flex: 3,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'المجموع',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: Colors.grey.shade600,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          SizedBox(height: Sizes.height_4),
                          Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: Sizes.paddingAll_8,
                              vertical: Sizes.paddingAll_8,
                            ),
                            decoration: BoxDecoration(
                              color: theme.primaryColor.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(Sizes.radius_4),
                              border: Border.all(
                                color: theme.primaryColor.withOpacity(0.3),
                              ),
                            ),
                            child: Text(
                              NumFormat.currency(totalPrice),
                              style: theme.textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                                color: theme.primaryColor,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                
                // Validation Message
                if (validationMessage != null) ...[
                  SizedBox(height: Sizes.height_8),
                  Container(
                    padding: EdgeInsets.all(Sizes.paddingAll_8),
                    decoration: BoxDecoration(
                      color: Colors.red.shade50,
                      borderRadius: BorderRadius.circular(Sizes.radius_4),
                      border: Border.all(color: Colors.red.shade200),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.error_outline,
                          color: Colors.red.shade600,
                          size: Sizes.iconSize_16,
                        ),
                        SizedBox(width: Sizes.width_8),
                        Expanded(
                          child: Text(
                            validationMessage,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: Colors.red.shade700,
                            ),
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
}
```

## 🎨 Widget Features

### Product Information Display

- **Product Name**: Clear display with overflow handling
- **Remove Button**: Optional red X button for product removal
- **Card Layout**: Clean card design with conditional error border

### Editable Fields

- **Quantity Input**: Numeric input with decimal support
- **Unit Price Input**: Price input with decimal formatting  
- **Real-time Updates**: Changes immediately reflect in provider
- **Input Validation**: Numeric-only inputs with proper formatting

### Calculated Display

- **Total Price**: Auto-calculated quantity × unit price
- **Currency Formatting**: Uses app's currency formatter
- **Highlighted Display**: Colored background for total amount

### Error Handling

- **Validation Messages**: Shows provider validation errors
- **Visual Indicators**: Red border and error message box
- **Icon Indicators**: Error icon with descriptive text

## 📱 Usage Example

```dart
// In product selection screen
ListView.builder(
  itemCount: returnProvider.selectedProducts.length,
  itemBuilder: (context, index) {
    final product = returnProvider.selectedProducts.keys.elementAt(index);
    return ReturnProductCard(
      product: product,
      onRemove: () => returnProvider.removeProduct(product),
    );
  },
)
```

## 🔄 State Integration

### Provider Integration

```dart
// Quantity changes
returnProvider.setProductQuantity(product, newQuantity);

// Price changes  
returnProvider.setCustomPrice(product, newPrice);

// Product removal
returnProvider.removeProduct(product);

// Validation display
final validationMessage = returnProvider.validationMessages[product];
```

### Real-time Calculations

- **Quantity Change**: Updates total price immediately
- **Price Change**: Updates total price immediately  
- **Validation**: Shows/hides errors based on provider state
- **Currency Display**: Formatted using NumFormat.currency()

## ✅ Completion Criteria

- [ ] ReturnProductCard widget created with complete functionality
- [ ] Product name display with proper overflow handling
- [ ] Quantity input field with numeric validation
- [ ] Unit price input field with decimal support
- [ ] Total price calculation and display
- [ ] Remove button functionality (optional)
- [ ] Error validation display with visual indicators
- [ ] Provider integration for all state changes
- [ ] Currency formatting for price displays
- [ ] Responsive layout with proper spacing
- [ ] Input formatters for numeric fields
- [ ] Real-time updates when values change

## 📝 Notes

- Widget follows existing app card design patterns
- Uses CustomTextField for consistent input styling
- Integrates with NumFormat utility for currency display
- Supports both integer and decimal quantities/prices
- Validation errors are displayed contextually
- Remove functionality is optional via callback parameter

## 🔗 Dependencies

- Requires completion of [Task 2.1: Create Return Provider](./task_2_1_create_return_provider.md)
- Requires completion of [Task 1.1: Create Return Models](./task_1_1_create_return_models.md)
- Uses existing `CustomTextField` widget
- Uses existing `NumFormat` utility class
- Uses existing `Sizes` utility class

## ⏭️ Next Tasks

After completion, proceed to [Task 3.4: Create Return Summary Card Widget](./task_3_4_return_summary_card.md)
