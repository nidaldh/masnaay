# Task 8.1: Add Return Translations

## 📋 Objective

Add Arabic and English translations for all return-related text in the application.

## 🗂️ Files to Update

### Update Arabic Translation File

**File:** `assets/translations/ar-SA.json`

**Add these translations:**

```json
{
  "returns": {
    "title": "الإرجاعات",
    "new_return": "إرجاع جديد",
    "create_return": "إنشاء إرجاع",
    "edit_return": "تعديل الإرجاع",
    "return_list": "قائمة الإرجاعات",
    "return_management": "إدارة الإرجاعات",
    "return_details": "تفاصيل الإرجاع",
    
    "types": {
      "customer_return": "إرجاع عميل",
      "supplier_return": "إرجاع مورد",
      "customer_returning": "العميل يُرجع منتجات للمتجر",
      "supplier_returning": "المتجر يُرجع منتجات للمورد"
    },
    
    "processing": {
      "method": "طريقة المعالجة",
      "select_products": "اختيار منتجات",
      "note_only": "ملاحظة فقط",
      "with_inventory": "تحديث المخزون تلقائياً",
      "without_inventory": "بدون تغيير المخزون",
      "specific_products": "منتجات محددة",
      "manual_entry": "إدخال يدوي"
    },
    
    "form": {
      "select_contact": "اختيار العميل/المورد",
      "select_customer": "اختيار العميل",
      "select_supplier": "اختيار المورد",
      "returned_products": "المنتجات المُرجعة",
      "add_product": "إضافة منتج",
      "remove_product": "إزالة المنتج",
      "product_name": "اسم المنتج",
      "quantity": "الكمية",
      "unit_price": "سعر الوحدة",
      "total_price": "المجموع",
      "subtotal": "المبلغ الفرعي",
      "discount": "الخصم",
      "total_amount": "المبلغ الإجمالي",
      "notes": "ملاحظات",
      "additional_notes": "ملاحظات إضافية (اختيارية)",
      "return_date": "تاريخ الإرجاع",
      "manual_total": "إدخال المبلغ يدوياً"
    },
    
    "actions": {
      "save_return": "حفظ الإرجاع",
      "update_return": "تحديث الإرجاع",
      "delete_return": "حذف الإرجاع",
      "cancel": "إلغاء",
      "confirm": "تأكيد",
      "edit": "تعديل",
      "view": "عرض",
      "view_details": "عرض التفاصيل",
      "view_all": "عرض الكل",
      "refresh": "تحديث",
      "search": "البحث",
      "filter": "تصفية",
      "export": "تصدير"
    },
    
    "messages": {
      "success_created": "تم إنشاء الإرجاع بنجاح",
      "success_updated": "تم تحديث الإرجاع بنجاح",
      "success_deleted": "تم حذف الإرجاع بنجاح",
      "confirm_delete": "هل أنت متأكد من حذف هذا الإرجاع؟",
      "delete_warning": "لا يمكن التراجع عن هذا الإجراء",
      "no_returns": "لا توجد إرجاعات",
      "no_products_added": "لم يتم إضافة منتجات بعد",
      "click_add_products": "اضغط على \"إضافة منتج\" لبدء إضافة المنتجات",
      "no_returns_for_contact": "لم يتم تسجيل أي إرجاعات لهذا العميل/المورد",
      "loading_returns": "جاري تحميل الإرجاعات...",
      "error_loading": "خطأ في تحميل البيانات"
    },
    
    "validation": {
      "select_contact_required": "يرجى اختيار العميل أو المورد",
      "add_product_required": "يرجى إضافة منتج واحد على الأقل",
      "enter_total_required": "يرجى إدخال المبلغ الإجمالي",
      "quantity_greater_zero": "الكمية يجب أن تكون أكبر من صفر",
      "price_required": "يرجى إدخال السعر",
      "valid_amount": "يرجى إدخال مبلغ صالح",
      "invalid_data": "بيانات غير صحيحة"
    },
    
    "statistics": {
      "title": "إحصائيات الإرجاعات",
      "quick_stats": "إحصائيات سريعة",
      "total_returns": "إجمالي الإرجاعات",
      "customer_returns": "إرجاع العملاء",
      "supplier_returns": "إرجاع الموردين",
      "total_value": "إجمالي القيمة",
      "recent_returns": "الإرجاعات الأخيرة",
      "products_count": "عدد المنتجات",
      "average_value": "متوسط القيمة"
    },
    
    "filters": {
      "all_returns": "جميع الإرجاعات",
      "customer_only": "إرجاع العملاء فقط",
      "supplier_only": "إرجاع الموردين فقط",
      "with_products": "مع منتجات",
      "notes_only": "ملاحظات فقط",
      "date_range": "نطاق التاريخ",
      "amount_range": "نطاق المبلغ"
    },
    
    "summary": {
      "return_summary": "ملخص الإرجاع",
      "contact_info": "معلومات العميل/المورد",
      "processing_method": "طريقة المعالجة",
      "return_type": "نوع الإرجاع"
    },
    
    "empty_states": {
      "no_returns_title": "لا توجد إرجاعات",
      "no_returns_subtitle": "ابدأ بإنشاء أول إرجاع",
      "create_first_return": "إنشاء إرجاع جديد",
      "no_products_title": "لا توجد منتجات",
      "no_products_subtitle": "أضف منتجات للإرجاع"
    }
  }
}
```

### Update English Translation File

**File:** `assets/translations/en-US.json`

**Add these translations:**

```json
{
  "returns": {
    "title": "Returns",
    "new_return": "New Return",
    "create_return": "Create Return",
    "edit_return": "Edit Return",
    "return_list": "Returns List",
    "return_management": "Returns Management",
    "return_details": "Return Details",
    
    "types": {
      "customer_return": "Customer Return",
      "supplier_return": "Supplier Return",
      "customer_returning": "Customer returning products to store",
      "supplier_returning": "Store returning products to supplier"
    },
    
    "processing": {
      "method": "Processing Method",
      "select_products": "Select Products",
      "note_only": "Note Only",
      "with_inventory": "Update inventory automatically",
      "without_inventory": "No inventory changes",
      "specific_products": "Specific Products",
      "manual_entry": "Manual Entry"
    },
    
    "form": {
      "select_contact": "Select Customer/Supplier",
      "select_customer": "Select Customer",
      "select_supplier": "Select Supplier",
      "returned_products": "Returned Products",
      "add_product": "Add Product",
      "remove_product": "Remove Product",
      "product_name": "Product Name",
      "quantity": "Quantity",
      "unit_price": "Unit Price",
      "total_price": "Total",
      "subtotal": "Subtotal",
      "discount": "Discount",
      "total_amount": "Total Amount",
      "notes": "Notes",
      "additional_notes": "Additional Notes (Optional)",
      "return_date": "Return Date",
      "manual_total": "Enter Amount Manually"
    },
    
    "actions": {
      "save_return": "Save Return",
      "update_return": "Update Return",
      "delete_return": "Delete Return",
      "cancel": "Cancel",
      "confirm": "Confirm",
      "edit": "Edit",
      "view": "View",
      "view_details": "View Details",
      "view_all": "View All",
      "refresh": "Refresh",
      "search": "Search",
      "filter": "Filter",
      "export": "Export"
    },
    
    "messages": {
      "success_created": "Return created successfully",
      "success_updated": "Return updated successfully",
      "success_deleted": "Return deleted successfully",
      "confirm_delete": "Are you sure you want to delete this return?",
      "delete_warning": "This action cannot be undone",
      "no_returns": "No returns found",
      "no_products_added": "No products added yet",
      "click_add_products": "Click \"Add Product\" to start adding products",
      "no_returns_for_contact": "No returns recorded for this customer/supplier",
      "loading_returns": "Loading returns...",
      "error_loading": "Error loading data"
    },
    
    "validation": {
      "select_contact_required": "Please select a customer or supplier",
      "add_product_required": "Please add at least one product",
      "enter_total_required": "Please enter the total amount",
      "quantity_greater_zero": "Quantity must be greater than zero",
      "price_required": "Please enter the price",
      "valid_amount": "Please enter a valid amount",
      "invalid_data": "Invalid data"
    },
    
    "statistics": {
      "title": "Returns Statistics",
      "quick_stats": "Quick Statistics",
      "total_returns": "Total Returns",
      "customer_returns": "Customer Returns",
      "supplier_returns": "Supplier Returns",
      "total_value": "Total Value",
      "recent_returns": "Recent Returns",
      "products_count": "Products Count",
      "average_value": "Average Value"
    },
    
    "filters": {
      "all_returns": "All Returns",
      "customer_only": "Customer Returns Only",
      "supplier_only": "Supplier Returns Only",
      "with_products": "With Products",
      "notes_only": "Notes Only",
      "date_range": "Date Range",
      "amount_range": "Amount Range"
    },
    
    "summary": {
      "return_summary": "Return Summary",
      "contact_info": "Customer/Supplier Info",
      "processing_method": "Processing Method",
      "return_type": "Return Type"
    },
    
    "empty_states": {
      "no_returns_title": "No Returns",
      "no_returns_subtitle": "Start by creating your first return",
      "create_first_return": "Create New Return",
      "no_products_title": "No Products",
      "no_products_subtitle": "Add products to the return"
    }
  }
}
```

## 🔧 Implementation in Code

### Using Translations in Widgets

Here's how to use these translations in your return widgets:

```dart
// In return widgets, replace hardcoded strings with translations

// Instead of: Text('إنشاء إرجاع')
Text('returns.create_return'.tr())

// Instead of: Text('إرجاع عميل')
Text('returns.types.customer_return'.tr())

// Instead of: Text('اختيار منتجات')
Text('returns.processing.select_products'.tr())

// Validation messages
if (quantity <= 0) {
  return 'returns.validation.quantity_greater_zero'.tr();
}

// Success messages
successSnackBar(context, 'returns.messages.success_created'.tr());

// Empty states
Text('returns.empty_states.no_returns_title'.tr())
```

### Complex Translations with Parameters

For translations that need dynamic values:

```json
{
  "returns": {
    "messages": {
      "returns_count": "عدد الإرجاعات: {count}",
      "total_amount_display": "إجمالي المبلغ: {amount}",
      "confirm_delete_contact": "هل تريد حذف إرجاع {contactName}؟"
    }
  }
}
```

Usage:
```dart
Text('returns.messages.returns_count'.tr(namedArgs: {'count': '5'}))
Text('returns.messages.total_amount_display'.tr(namedArgs: {'amount': '\$150.00'}))
```

## 📋 Translation Categories

### Core Features
- Return types and descriptions
- Processing methods
- Form labels and placeholders
- Action buttons and menus

### User Feedback
- Success/error messages
- Validation messages
- Confirmation dialogs
- Loading states

### Navigation & UI
- Screen titles and headers
- Empty state messages
- Statistics and summaries
- Filter options

### Data Display
- Contact information
- Product details
- Amount formatting
- Date formatting

## ✅ Completion Criteria

- [ ] All Arabic translations added to ar-SA.json
- [ ] All English translations added to en-US.json
- [ ] Translation keys properly organized and structured
- [ ] Complex translations with parameters defined
- [ ] All hardcoded strings in return widgets replaced with tr() calls
- [ ] Validation messages translated
- [ ] Success/error messages translated
- [ ] Empty state messages translated
- [ ] Statistics and summary translations added
- [ ] Filter and action translations added
- [ ] Navigation-related translations added
- [ ] Confirmation dialog translations added

## 📝 Translation Guidelines

### Key Naming Convention
- Use nested structure for organization
- Start with 'returns.' prefix
- Use descriptive, hierarchical keys
- Keep keys in English for consistency

### Arabic Translation Notes
- Use formal Arabic for UI text
- Ensure right-to-left compatibility
- Use appropriate business terminology
- Keep translations concise and clear

### English Translation Notes
- Use clear, professional language
- Maintain consistency with existing app translations
- Use standard business/commerce terminology
- Keep messages user-friendly

## 🔗 Dependencies

- Requires existing localization system to be set up
- Uses easy_localization package (or equivalent)
- Integrates with existing translation structure

## ⏭️ Next Tasks

After completion, proceed to [Task 9.1: Integration Testing](./task_9_1_integration_testing.md)
