# Cash Screen Mobile Layout Refactor Plan

## Overview

Refactor the mobile cash layout to include advanced analytics with transaction type totals and contact-based financial tracking, following all UI rules and best practices.

## Requirements

1. **Transaction Type Analytics**: Show total amounts for each transaction type
2. **Contact Analytics**: Show total paid/received amounts for each contact
3. **Enhanced UI/UX**: Modern tabbed interface with better visual hierarchy
4. **Follow UI Rules**: Strict adherence to Theme.of(context).textTheme and localization

## Implementation Plan

### Phase 1: Create Enhanced Mobile Layout Structure

#### 1.1 Update MobileCashLayout Widget

- **File**: `lib/screens/cash/mobile_cash_layout.dart`
- **Changes**:
  - Convert to StatefulWidget with TabController
  - Add 3 tabs: Overview, By Type, By Contact
  - Add proper state management for tab navigation
  - Implement PageView for smooth tab transitions

#### 1.2 Required Parameters

Update MobileCashLayout constructor to accept:

```dart
final bool isLoading;
final List<CashTransaction> transactions;
final double? totalCash;
final double? income;
final double? outcome;
final String? errorMessage;
final DateTime? startDate;
final DateTime? endDate;
final ValueChanged<DateTime?> onStartDateChanged;
final ValueChanged<DateTime?> onEndDateChanged;
final VoidCallback onRefresh;
final VoidCallback? onExportExcel;
```

### Phase 2: Implement Analytics Logic

#### 2.1 Transaction Type Analytics

- **Method**: `_getTransactionTypeTotals()` returns `Map<String, double>`
- **Logic**: Group transactions by type and sum amounts
- **Types to handle**:
  - Sale Payment
  - Purchase Payment
  - Expense
  - Deposit
  - Withdrawal
  - Other

#### 2.2 Contact Analytics

- **Method**: `_getContactTotals()` returns `Map<String, Map<String, double>>`
- **Logic**: Group by contact, calculate paid/received/balance
- **Structure**: `{contactName: {paid: amount, received: amount}}`

#### 2.3 Helper Methods

- `_getTransactionTypeLabel(CashTransaction)`: Get localized type name
- `_getContactName(CashTransaction)`: Extract contact name safely

### Phase 3: Create UI Components

#### 3.1 Overview Tab

- **Components**:
  - Enhanced summary cards with trends
  - Recent transactions list
  - Pull-to-refresh functionality
- **Design**: Card-based layout with proper spacing

#### 3.2 Transaction Type Tab

- **Components**:
  - Type summary cards
  - Amount breakdown per type
  - Visual indicators for positive/negative amounts
- **Design**: List of expandable type cards

#### 3.3 Contact Analytics Tab

- **Components**:
  - Contact cards with avatar
  - Paid/Received breakdown
  - Balance calculation
  - Contact-specific statistics
- **Design**: Rich contact cards with financial summaries

### Phase 4: UI Rules Compliance

#### 4.1 Text Styling Rules

- **MUST USE**: `Theme.of(context).textTheme` for all text styling
- **ALLOWED**: `.copyWith(color: ...)` and `.copyWith(fontWeight: ...)` only
- **FORBIDDEN**: Direct TextStyle with fontSize, fontFamily, etc.

#### 4.2 Localization Rules

- **MUST USE**: `'key'.tr()` for all user-facing text
- **FORBIDDEN**: Any hardcoded strings
- **REQUIRED**: Add all missing keys to translation files

#### 4.3 Color Usage

- Use theme colors: `Theme.of(context).colorScheme`
- Semantic colors: `Colors.green`, `Colors.red` for financial indicators
- Proper color opacity: `.withOpacity()` for backgrounds

### Phase 5: Add Required Localization Keys

#### 5.1 English Keys (en-US.json)

```json
{
  "overview": "Overview",
  "by_type": "By Type",
  "by_contact": "By Contact",
  "transaction_types_summary": "Transaction Types Summary",
  "contact_analytics": "Contact Analytics",
  "total_amount": "Total Amount",
  "total_paid": "Total Paid",
  "total_received": "Total Received",
  "balance": "Balance",
  "recent_transactions": "Recent Transactions",
  "no_transactions_found": "No transactions found",
  "try_adjusting_date_range": "Try adjusting the date range",
  "export_excel": "Export to Excel",
  "no_contact": "No Contact",
  "transaction_type_sale_payment": "Sale Payment",
  "transaction_type_purchase_payment": "Purchase Payment",
  "transaction_type_expense": "Expense",
  "transaction_type_deposit": "Deposit",
  "transaction_type_withdrawal": "Withdrawal",
  "transaction_type_other": "Other"
}
```

#### 5.2 Arabic Keys (ar-SA.json)

```json
{
  "overview": "نظرة عامة",
  "by_type": "حسب النوع",
  "by_contact": "حسب جهة الاتصال",
  "transaction_types_summary": "ملخص أنواع المعاملات",
  "contact_analytics": "تحليلات جهات الاتصال",
  "total_amount": "المبلغ الإجمالي",
  "total_paid": "إجمالي المدفوع",
  "total_received": "إجمالي المستلم",
  "balance": "الرصيد",
  "recent_transactions": "المعاملات الأخيرة",
  "no_transactions_found": "لم يتم العثور على معاملات",
  "try_adjusting_date_range": "حاول تعديل نطاق التاريخ",
  "export_excel": "تصدير إلى Excel",
  "no_contact": "بدون جهة اتصال",
  "transaction_type_sale_payment": "دفع مبيعات",
  "transaction_type_purchase_payment": "دفع مشتريات",
  "transaction_type_expense": "مصروف",
  "transaction_type_deposit": "إيداع",
  "transaction_type_withdrawal": "سحب",
  "transaction_type_other": "أخرى"
}
```

### Phase 6: Layout Structure

#### 6.1 AppBar Structure

```dart
AppBar(
  title: Text(
    'cash_screen_title'.tr(),
    style: Theme.of(context).textTheme.titleLarge?.copyWith(
      fontWeight: FontWeight.bold,
    ),
  ),
  actions: [
    IconButton(
      icon: const Icon(Icons.file_download_outlined),
      onPressed: onExportExcel,
      tooltip: 'export_excel'.tr(),
    ),
  ],
  bottom: TabBar(
    controller: _tabController,
    tabs: [
      Tab(icon: const Icon(Icons.dashboard_outlined), text: 'overview'.tr()),
      Tab(icon: const Icon(Icons.category_outlined), text: 'by_type'.tr()),
      Tab(icon: const Icon(Icons.people_outlined), text: 'by_contact'.tr()),
    ],
  ),
)
```

#### 6.2 Body Structure

```dart
Column(
  children: [
    // Date Filter Container
    Container(
      padding: EdgeInsets.all(Sizes.paddingAll_16),
      child: DateDropdowns(...),
    ),
    // PageView with Tabs
    Expanded(
      child: PageView(
        controller: _pageController,
        children: [
          _buildOverviewTab(),
          _buildTransactionTypeTab(),
          _buildContactAnalyticsTab(),
        ],
      ),
    ),
  ],
)
```

### Phase 7: Component Implementation Details

#### 7.1 Summary Cards Component

- Use `Container` with `BoxDecoration` for card design
- Include trend indicators with icons
- Use semantic colors for positive/negative values
- Apply proper padding using `Sizes` utility

#### 7.2 Transaction List Component

- Use `ListView.separated` for proper spacing
- Include transaction type labels
- Show formatted amounts with proper colors
- Add date formatting using `dateFormatter`

#### 7.3 Analytics Cards Component

- Contact avatar with theme colors
- Paid/Received breakdown with visual indicators
- Balance calculation with color coding
- Proper spacing and typography

### Phase 8: Error Handling & Loading States

#### 8.1 Loading State

- Use existing `CashLoadingWidget`
- Apply consistent styling

#### 8.2 Error State

- Use existing `CashErrorWidget`
- Add refresh functionality

#### 8.3 Empty State

- Create custom empty state widget
- Include helpful messaging
- Use theme-appropriate icons and colors

### Phase 9: Integration Requirements

#### 9.1 Update Cash Screen

- Ensure MobileCashLayout receives all required parameters
- Pass proper callbacks for date changes and refresh
- Maintain existing export functionality

#### 9.2 Dependencies

- Ensure all required imports are available
- Verify `cash_shared_components.dart` exports needed models
- Check `cash_common_widgets.dart` for reusable components

### Phase 10: Testing & Validation

#### 10.1 UI Rules Compliance

- [ ] All text uses Theme.of(context).textTheme
- [ ] All user-facing text uses .tr() localization
- [ ] No hardcoded colors or sizes
- [ ] Proper use of copyWith() for style overrides

#### 10.2 Functionality Testing

- [ ] Tab navigation works smoothly
- [ ] Analytics calculations are correct
- [ ] Date filtering updates all tabs
- [ ] Export functionality remains intact
- [ ] Pull-to-refresh works on overview tab

#### 10.3 Responsive Design

- [ ] Proper spacing on different screen sizes
- [ ] Cards adapt to available width
- [ ] Text scaling works correctly
- [ ] RTL support for Arabic localization

## File Structure

lib/screens/cash/
├── cash_screen.dart (main screen - no changes needed)
├── mobile_cash_layout.dart (complete refactor)
├── desktop_cash_layout.dart (no changes)
├── cash_shared_components.dart (verify exports)
└── cash_common_widgets.dart (verify exports)

assets/translations/
├── en-US.json (add new keys)
└── ar-SA.json (add new keys)

## Success Criteria

1. ✅ Modern tabbed interface with smooth navigation
2. ✅ Transaction type totals with proper categorization
3. ✅ Contact analytics with paid/received breakdown
4. ✅ Full compliance with UI rules (theme + localization)
5. ✅ Maintained existing functionality (export, refresh, etc.)
6. ✅ Proper error handling and loading states
7. ✅ Responsive design for mobile devices
8. ✅ RTL support for Arabic locale
