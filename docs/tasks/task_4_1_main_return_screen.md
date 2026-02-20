# Task 4.1: Create Main Return Screen

## 📋 Objective

Create the main return creation/editing screen with responsive layout, following the purchase screen pattern.

## 🗂️ Files to Create

### Create Main Return Screen

**File:** `lib/screens/return/return_screen.dart`

```dart
import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:mahaly/providers/return_provider.dart';
import 'package:mahaly/controllers/contact_provider.dart';
import 'package:mahaly/providers/product_provider.dart';
import 'package:mahaly/screens/return/widgets/return_type_selector.dart';
import 'package:mahaly/screens/return/widgets/return_method_selector.dart';
import 'package:mahaly/screens/return/widgets/return_product_card.dart';
import 'package:mahaly/screens/return/widgets/return_summary_card.dart';
import 'package:mahaly/widgets/contact_selector.dart';
import 'package:mahaly/widgets/product_selector.dart';
import 'package:mahaly/widgets/custom_text_field.dart';
import 'package:mahaly/widgets/custom_button.dart';
import 'package:mahaly/widgets/responsive_layout.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/utils/responsive_utils.dart';
import 'package:mahaly/const/router.dart';
import 'package:provider/provider.dart';

class ReturnScreen extends StatefulWidget {
  final bool isEdit;
  final int? returnId;
  
  const ReturnScreen({
    super.key,
    this.isEdit = false,
    this.returnId,
  });

  @override
  State<ReturnScreen> createState() => _ReturnScreenState();
}

class _ReturnScreenState extends State<ReturnScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final returnProvider = context.read<ReturnProvider>();
      if (widget.isEdit && widget.returnId != null) {
        _loadReturnForEdit();
      } else {
        returnProvider.clearForm();
      }
    });
  }

  Future<void> _loadReturnForEdit() async {
    final returnProvider = context.read<ReturnProvider>();
    final returnModel = await returnProvider.fetchReturnById(widget.returnId!);
    if (returnModel != null) {
      returnProvider.loadReturnForEdit(returnModel);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.isEdit ? 'تعديل الإرجاع' : 'إرجاع منتج'),
        backgroundColor: theme.primaryColor,
        foregroundColor: Colors.white,
        actions: [
          if (widget.isEdit)
            IconButton(
              onPressed: _showDeleteConfirmation,
              icon: const Icon(Icons.delete_outline),
            ),
        ],
      ),
      body: ResponsiveLayout(
        mobile: _buildMobileLayout(),
        desktop: _buildDesktopLayout(),
      ),
    );
  }

  Widget _buildMobileLayout() {
    return SingleChildScrollView(
      padding: EdgeInsets.all(Sizes.paddingAll_16),
      child: Column(
        children: [
          const ReturnTypeSelector(),
          SizedBox(height: Sizes.height_16),
          _buildContactSelector(),
          SizedBox(height: Sizes.height_16),
          const ReturnMethodSelector(),
          SizedBox(height: Sizes.height_16),
          _buildReturnContent(),
          SizedBox(height: Sizes.height_16),
          _buildNotesSection(),
          SizedBox(height: Sizes.height_24),
          _buildSubmitButton(),
        ],
      ),
    );
  }

  Widget _buildDesktopLayout() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Left side - Configuration
        Expanded(
          flex: 1,
          child: SingleChildScrollView(
            padding: EdgeInsets.all(Sizes.paddingAll_16),
            child: Column(
              children: [
                const ReturnTypeSelector(),
                SizedBox(height: Sizes.height_16),
                _buildContactSelector(),
                SizedBox(height: Sizes.height_16),
                const ReturnMethodSelector(),
                SizedBox(height: Sizes.height_16),
                const ReturnSummaryCard(),
              ],
            ),
          ),
        ),
        // Right side - Content
        Expanded(
          flex: 2,
          child: Container(
            margin: EdgeInsets.all(Sizes.paddingAll_16),
            child: Column(
              children: [
                Expanded(child: _buildReturnContent()),
                SizedBox(height: Sizes.height_16),
                _buildNotesSection(),
                SizedBox(height: Sizes.height_16),
                _buildSubmitButton(),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildContactSelector() {
    return Consumer<ReturnProvider>(
      builder: (context, returnProvider, child) {
        return ContactSelector(
          contactType: returnProvider.returnType == ReturnType.customerReturn
              ? ContactType.customer
              : ContactType.vendor,
          selectedContactId: returnProvider.selectedContactId,
          onContactSelected: (contact) {
            returnProvider.setSelectedContact(contact.id!, contact.name);
          },
          title: returnProvider.returnType == ReturnType.customerReturn
              ? 'اختيار العميل'
              : 'اختيار المورد',
        );
      },
    );
  }

  Widget _buildReturnContent() {
    return Consumer<ReturnProvider>(
      builder: (context, returnProvider, child) {
        if (returnProvider.hasProducts) {
          return _buildProductsSection();
        } else {
          return _buildManualEntrySection();
        }
      },
    );
  }

  Widget _buildProductsSection() {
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
                // Header with Add Product Button
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'المنتجات المُرجعة',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    ElevatedButton.icon(
                      onPressed: _showProductSelector,
                      icon: const Icon(Icons.add, size: 18),
                      label: const Text('إضافة منتج'),
                      style: ElevatedButton.styleFrom(
                        padding: EdgeInsets.symmetric(
                          horizontal: Sizes.paddingAll_12,
                          vertical: Sizes.paddingAll_8,
                        ),
                      ),
                    ),
                  ],
                ),
                
                SizedBox(height: Sizes.height_16),
                
                // Products List
                if (returnProvider.selectedProducts.isEmpty)
                  Container(
                    padding: EdgeInsets.all(Sizes.paddingAll_24),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade100,
                      borderRadius: BorderRadius.circular(Sizes.radius_8),
                      border: Border.all(color: Colors.grey.shade300),
                    ),
                    child: Column(
                      children: [
                        Icon(
                          Icons.inventory_outlined,
                          size: Sizes.iconSize_48,
                          color: Colors.grey.shade400,
                        ),
                        SizedBox(height: Sizes.height_8),
                        Text(
                          'لم يتم إضافة منتجات بعد',
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Colors.grey.shade600,
                          ),
                        ),
                        SizedBox(height: Sizes.height_4),
                        Text(
                          'اضغط على "إضافة منتج" لبدء إضافة المنتجات',
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Colors.grey.shade500,
                          ),
                        ),
                      ],
                    ),
                  )
                else
                  Column(
                    children: returnProvider.selectedProducts.keys.map((product) {
                      return ReturnProductCard(
                        product: product,
                        onRemove: () => returnProvider.removeProduct(product),
                      );
                    }).toList(),
                  ),
                
                // Mobile Summary (only on mobile layout)
                if (ResponsiveUtils.isMobile(context)) ...[
                  SizedBox(height: Sizes.height_16),
                  const ReturnSummaryCard(),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildManualEntrySection() {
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
                  'إدخال المبلغ يدوياً',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                
                SizedBox(height: Sizes.height_16),
                
                CustomTextField(
                  controller: returnProvider.totalController,
                  label: 'المبلغ الإجمالي',
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  prefixIcon: Icon(Icons.attach_money),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'يرجى إدخال المبلغ';
                    }
                    final amount = double.tryParse(value);
                    if (amount == null || amount <= 0) {
                      return 'يرجى إدخال مبلغ صالح';
                    }
                    return null;
                  },
                ),
                
                // Mobile Summary (only on mobile layout)
                if (ResponsiveUtils.isMobile(context)) ...[
                  SizedBox(height: Sizes.height_16),
                  const ReturnSummaryCard(),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildNotesSection() {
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
                  'ملاحظات',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: Sizes.height_12),
                CustomTextField(
                  controller: returnProvider.notesController,
                  label: 'ملاحظات إضافية (اختيارية)',
                  maxLines: 3,
                  prefixIcon: Icon(Icons.note_alt_outlined),
                ),
                SizedBox(height: Sizes.height_12),
                CustomTextField(
                  controller: returnProvider.dateController,
                  label: 'تاريخ الإرجاع',
                  readOnly: true,
                  prefixIcon: Icon(Icons.calendar_today),
                  onTap: () => _selectDate(context),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildSubmitButton() {
    return Consumer<ReturnProvider>(
      builder: (context, returnProvider, child) {
        return Column(
          children: [
            if (returnProvider.errorMessage != null) ...[
              Container(
                padding: EdgeInsets.all(Sizes.paddingAll_12),
                decoration: BoxDecoration(
                  color: Colors.red.shade50,
                  borderRadius: BorderRadius.circular(Sizes.radius_8),
                  border: Border.all(color: Colors.red.shade200),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.error_outline,
                      color: Colors.red.shade600,
                      size: Sizes.iconSize_20,
                    ),
                    SizedBox(width: Sizes.width_8),
                    Expanded(
                      child: Text(
                        returnProvider.errorMessage!,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Colors.red.shade700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: Sizes.height_16),
            ],
            
            SizedBox(
              width: double.infinity,
              child: CustomButton(
                onPressed: returnProvider.isLoading ? null : _submitReturn,
                isLoading: returnProvider.isLoading,
                child: Text(
                  widget.isEdit ? 'تحديث الإرجاع' : 'حفظ الإرجاع',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Future<void> _showProductSelector() async {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.7,
        maxChildSize: 0.9,
        minChildSize: 0.5,
        builder: (context, scrollController) => Container(
          decoration: BoxDecoration(
            color: Theme.of(context).scaffoldBackgroundColor,
            borderRadius: BorderRadius.vertical(
              top: Radius.circular(Sizes.radius_16),
            ),
          ),
          child: ProductSelector(
            onProductSelected: (product) {
              context.read<ReturnProvider>().addProduct(product);
              Navigator.pop(context);
            },
            scrollController: scrollController,
          ),
        ),
      ),
    );
  }

  Future<void> _selectDate(BuildContext context) async {
    final returnProvider = context.read<ReturnProvider>();
    final initialDate = DateTime.tryParse(returnProvider.dateController.text) 
        ?? DateTime.now();
    
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    
    if (pickedDate != null) {
      returnProvider.dateController.text = 
          pickedDate.toIso8601String().split('T')[0];
    }
  }

  Future<void> _submitReturn() async {
    final returnProvider = context.read<ReturnProvider>();
    final success = await returnProvider.submitReturn(
      context,
      returnId: widget.returnId,
    );
    
    if (success && mounted) {
      Navigator.pop(context);
    }
  }

  Future<void> _showDeleteConfirmation() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('تأكيد الحذف'),
        content: const Text('هل أنت متأكد من حذف هذا الإرجاع؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('إلغاء'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('حذف'),
          ),
        ],
      ),
    );
    
    if (confirmed == true && widget.returnId != null) {
      final returnProvider = context.read<ReturnProvider>();
      final success = await returnProvider.deleteReturn(context, widget.returnId!);
      if (success && mounted) {
        Navigator.pop(context);
      }
    }
  }
}
```

## 🎨 Screen Features

### Responsive Design

- **Mobile Layout**: Single column with vertical scrolling
- **Desktop Layout**: Two-column layout (configuration + content)
- **Adaptive Components**: Summary card placement adapts to screen size

### Core Functionality

- **Return Type Selection**: Customer vs Supplier returns
- **Contact Selection**: Dynamic contact selector based on return type
- **Processing Method**: Products vs Note-only selection
- **Product Management**: Add, edit, remove products with quantities and prices
- **Manual Entry**: Simple amount input for note-only returns
- **Notes & Date**: Additional information and date selection

### State Management

- **Form Validation**: Comprehensive validation with error display
- **Real-time Updates**: All changes immediately reflected in summary
- **Loading States**: Loading indicators during API operations
- **Error Handling**: User-friendly error messages

### Edit Mode Support

- **Load Existing Data**: Populate form with existing return data
- **Update Operations**: Submit updates to existing returns
- **Delete Functionality**: Delete confirmation and execution

## 📱 User Flow

### Create New Return

1. Select return type (customer/supplier)
2. Choose contact from filtered list
3. Select processing method (products/note-only)
4. Add products OR enter manual amount
5. Add notes and set date
6. Review summary and submit

### Edit Existing Return

1. Load existing return data
2. Modify any field as needed
3. Submit updates OR delete return

## ✅ Completion Criteria

- [ ] ReturnScreen widget created with complete functionality
- [ ] Responsive layout implementation (mobile + desktop)
- [ ] Return type selector integration
- [ ] Contact selector with dynamic filtering
- [ ] Processing method selector integration
- [ ] Product selection and management
- [ ] Manual entry section for note-only returns
- [ ] Notes and date input sections
- [ ] Submit button with loading and error states
- [ ] Edit mode support with data loading
- [ ] Delete functionality with confirmation
- [ ] Product selector modal integration
- [ ] Date picker integration
- [ ] Form validation and error display
- [ ] Navigation integration
- [ ] Provider state management integration

## 📝 Notes

- Screen follows the same responsive pattern as PurchaseScreen
- Supports both create and edit modes
- Integrates all previously created widgets
- Includes comprehensive form validation
- Handles both product-specific and note-only returns
- Provides clear user feedback throughout the process

## 🔗 Dependencies

- Requires completion of all Phase 3 tasks (widgets)
- Requires completion of [Task 2.1: Create Return Provider](./task_2_1_create_return_provider.md)
- Uses existing `ContactSelector`, `ProductSelector`, `CustomTextField`, `CustomButton` widgets
- Uses existing `ResponsiveLayout` and `ResponsiveUtils`

## ⏭️ Next Tasks

After completion, proceed to [Task 4.2: Create Return List Screen](./task_4_2_return_list_screen.md)
