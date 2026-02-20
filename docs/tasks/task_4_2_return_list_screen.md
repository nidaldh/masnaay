# Task 4.2: Create Return List Screen

## 📋 Objective

Create a screen to display, filter, and manage all returns with search functionality and action buttons.

## 🗂️ Files to Create

### Create Return List Screen

**File:** `lib/screens/return/return_list_screen.dart`

```dart
import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:mahaly/providers/return_provider.dart';
import 'package:mahaly/models/return/return_model.dart';
import 'package:mahaly/widgets/custom_text_field.dart';
import 'package:mahaly/widgets/responsive_layout.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/utils/number_formatter.dart';
import 'package:mahaly/const/router.dart';
import 'package:mahaly/const/app_permissions.dart';
import 'package:provider/provider.dart';

class ReturnListScreen extends StatefulWidget {
  const ReturnListScreen({super.key});

  @override
  State<ReturnListScreen> createState() => _ReturnListScreenState();
}

class _ReturnListScreenState extends State<ReturnListScreen> {
  final TextEditingController _searchController = TextEditingController();
  ReturnType? _selectedReturnType;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ReturnProvider>().fetchReturns();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('قائمة الإرجاعات'),
        backgroundColor: theme.primaryColor,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            onPressed: () => context.read<ReturnProvider>().fetchReturns(),
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: ResponsiveLayout(
        mobile: _buildMobileLayout(),
        desktop: _buildDesktopLayout(),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => navigateTo('/create-return'),
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildMobileLayout() {
    return Column(
      children: [
        _buildSearchAndFilters(),
        Expanded(child: _buildReturnsList()),
      ],
    );
  }

  Widget _buildDesktopLayout() {
    return Row(
      children: [
        // Filters sidebar
        Container(
          width: 300,
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            border: Border(
              right: BorderSide(color: Colors.grey.shade300),
            ),
          ),
          child: _buildFiltersSection(),
        ),
        // Main content
        Expanded(
          child: Column(
            children: [
              _buildSearchBar(),
              Expanded(child: _buildReturnsList()),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSearchAndFilters() {
    return Container(
      padding: EdgeInsets.all(Sizes.paddingAll_16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          _buildSearchBar(),
          SizedBox(height: Sizes.height_12),
          _buildFilterChips(),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return CustomTextField(
      controller: _searchController,
      label: 'البحث في الإرجاعات',
      prefixIcon: const Icon(Icons.search),
      onChanged: (value) => _performSearch(),
      suffixIcon: _searchController.text.isNotEmpty
          ? IconButton(
              onPressed: () {
                _searchController.clear();
                _performSearch();
              },
              icon: const Icon(Icons.clear),
            )
          : null,
    );
  }

  Widget _buildFilterChips() {
    return Row(
      children: [
        Text(
          'نوع الإرجاع:',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.w500,
          ),
        ),
        SizedBox(width: Sizes.width_8),
        Expanded(
          child: Wrap(
            spacing: 8,
            children: [
              FilterChip(
                label: const Text('الكل'),
                selected: _selectedReturnType == null,
                onSelected: (selected) {
                  setState(() {
                    _selectedReturnType = null;
                  });
                  _performSearch();
                },
              ),
              FilterChip(
                label: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.person_remove,
                      size: 16,
                      color: Colors.green.shade700,
                    ),
                    SizedBox(width: 4),
                    const Text('إرجاع العملاء'),
                  ],
                ),
                selected: _selectedReturnType == ReturnType.customerReturn,
                onSelected: (selected) {
                  setState(() {
                    _selectedReturnType = selected ? ReturnType.customerReturn : null;
                  });
                  _performSearch();
                },
              ),
              FilterChip(
                label: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.business_center,
                      size: 16,
                      color: Colors.blue.shade700,
                    ),
                    SizedBox(width: 4),
                    const Text('إرجاع الموردين'),
                  ],
                ),
                selected: _selectedReturnType == ReturnType.supplierReturn,
                onSelected: (selected) {
                  setState(() {
                    _selectedReturnType = selected ? ReturnType.supplierReturn : null;
                  });
                  _performSearch();
                },
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildFiltersSection() {
    return Padding(
      padding: EdgeInsets.all(Sizes.paddingAll_16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'الفلاتر',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: Sizes.height_16),
          _buildReturnTypeFilter(),
          SizedBox(height: Sizes.height_16),
          _buildStatsCard(),
        ],
      ),
    );
  }

  Widget _buildReturnTypeFilter() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'نوع الإرجاع',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.w500,
          ),
        ),
        SizedBox(height: Sizes.height_8),
        RadioListTile<ReturnType?>(
          title: const Text('جميع الإرجاعات'),
          value: null,
          groupValue: _selectedReturnType,
          onChanged: (value) {
            setState(() {
              _selectedReturnType = value;
            });
            _performSearch();
          },
          dense: true,
        ),
        RadioListTile<ReturnType?>(
          title: Row(
            children: [
              Icon(Icons.person_remove, size: 16, color: Colors.green.shade700),
              SizedBox(width: 8),
              const Text('إرجاع العملاء'),
            ],
          ),
          value: ReturnType.customerReturn,
          groupValue: _selectedReturnType,
          onChanged: (value) {
            setState(() {
              _selectedReturnType = value;
            });
            _performSearch();
          },
          dense: true,
        ),
        RadioListTile<ReturnType?>(
          title: Row(
            children: [
              Icon(Icons.business_center, size: 16, color: Colors.blue.shade700),
              SizedBox(width: 8),
              const Text('إرجاع الموردين'),
            ],
          ),
          value: ReturnType.supplierReturn,
          groupValue: _selectedReturnType,
          onChanged: (value) {
            setState(() {
              _selectedReturnType = value;
            });
            _performSearch();
          },
          dense: true,
        ),
      ],
    );
  }

  Widget _buildStatsCard() {
    return Consumer<ReturnProvider>(
      builder: (context, returnProvider, child) {
        final customerReturns = returnProvider.returns
            .where((r) => r.isCustomerReturn)
            .length;
        final supplierReturns = returnProvider.returns
            .where((r) => r.isSupplierReturn)
            .length;
        final totalAmount = returnProvider.returns
            .fold<double>(0, (sum, r) => sum + r.totalAmount);
            
        return Card(
          child: Padding(
            padding: EdgeInsets.all(Sizes.paddingAll_12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'إحصائيات سريعة',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: Sizes.height_8),
                _buildStatRow('إجمالي الإرجاعات', '${returnProvider.returns.length}'),
                _buildStatRow('إرجاع العملاء', '$customerReturns'),
                _buildStatRow('إرجاع الموردين', '$supplierReturns'),
                _buildStatRow('إجمالي المبلغ', NumFormat.currency(totalAmount)),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildStatRow(String label, String value) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: Sizes.paddingAll_2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: Theme.of(context).textTheme.bodySmall,
          ),
          Text(
            value,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReturnsList() {
    return Consumer<ReturnProvider>(
      builder: (context, returnProvider, child) {
        if (returnProvider.isLoadingReturns) {
          return const Center(child: CircularProgressIndicator());
        }

        if (returnProvider.filteredReturns.isEmpty) {
          return _buildEmptyState();
        }

        return RefreshIndicator(
          onRefresh: () => returnProvider.fetchReturns(),
          child: ListView.builder(
            padding: EdgeInsets.all(Sizes.paddingAll_16),
            itemCount: returnProvider.filteredReturns.length,
            itemBuilder: (context, index) {
              final returnModel = returnProvider.filteredReturns[index];
              return _buildReturnCard(returnModel);
            },
          ),
        );
      },
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.assignment_return_outlined,
            size: Sizes.iconSize_64,
            color: Colors.grey.shade400,
          ),
          SizedBox(height: Sizes.height_16),
          Text(
            'لا توجد إرجاعات',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: Colors.grey.shade600,
            ),
          ),
          SizedBox(height: Sizes.height_8),
          Text(
            'ابدأ بإنشاء أول إرجاع',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Colors.grey.shade500,
            ),
          ),
          SizedBox(height: Sizes.height_24),
          ElevatedButton.icon(
            onPressed: () => navigateTo('/create-return'),
            icon: const Icon(Icons.add),
            label: const Text('إنشاء إرجاع جديد'),
          ),
        ],
      ),
    );
  }

  Widget _buildReturnCard(ReturnModel returnModel) {
    final theme = Theme.of(context);
    final isCustomerReturn = returnModel.isCustomerReturn;
    final color = isCustomerReturn ? Colors.green : Colors.blue;
    
    return Card(
      elevation: Sizes.elevation_1,
      margin: EdgeInsets.only(bottom: Sizes.height_8),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Sizes.radius_8),
      ),
      child: InkWell(
        onTap: () => _showReturnDetails(returnModel),
        borderRadius: BorderRadius.circular(Sizes.radius_8),
        child: Padding(
          padding: EdgeInsets.all(Sizes.paddingAll_12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header Row
              Row(
                children: [
                  // Return Type Badge
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: Sizes.paddingAll_8,
                      vertical: Sizes.paddingAll_4,
                    ),
                    decoration: BoxDecoration(
                      color: color.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(Sizes.radius_4),
                      border: Border.all(color: color.withOpacity(0.3)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          isCustomerReturn ? Icons.person_remove : Icons.business_center,
                          size: Sizes.iconSize_14,
                          color: color.shade700,
                        ),
                        SizedBox(width: Sizes.width_4),
                        Text(
                          isCustomerReturn ? 'عميل' : 'مورد',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: color.shade700,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                  
                  const Spacer(),
                  
                  // Date
                  Text(
                    returnModel.date,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: Colors.grey.shade600,
                    ),
                  ),
                  
                  SizedBox(width: Sizes.width_8),
                  
                  // Actions
                  PopupMenuButton<String>(
                    onSelected: (value) => _handleMenuAction(value, returnModel),
                    itemBuilder: (context) => [
                      const PopupMenuItem(
                        value: 'edit',
                        child: Row(
                          children: [
                            Icon(Icons.edit_outlined, size: 18),
                            SizedBox(width: 8),
                            Text('تعديل'),
                          ],
                        ),
                      ),
                      const PopupMenuItem(
                        value: 'delete',
                        child: Row(
                          children: [
                            Icon(Icons.delete_outline, size: 18, color: Colors.red),
                            SizedBox(width: 8),
                            Text('حذف', style: TextStyle(color: Colors.red)),
                          ],
                        ),
                      ),
                    ],
                    child: Icon(
                      Icons.more_vert,
                      color: Colors.grey.shade600,
                      size: Sizes.iconSize_20,
                    ),
                  ),
                ],
              ),
              
              SizedBox(height: Sizes.height_8),
              
              // Contact Name
              Text(
                returnModel.contactName,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              
              SizedBox(height: Sizes.height_4),
              
              // Amount and Details Row
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          NumFormat.currency(returnModel.totalAmount),
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: theme.primaryColor,
                          ),
                        ),
                        if (returnModel.hasProducts && returnModel.productsCount != null)
                          Text(
                            '${returnModel.productsCount} منتج',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: Colors.grey.shade600,
                            ),
                          ),
                      ],
                    ),
                  ),
                  
                  // Processing Method Indicator
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: Sizes.paddingAll_6,
                      vertical: Sizes.paddingAll_2,
                    ),
                    decoration: BoxDecoration(
                      color: returnModel.hasProducts 
                          ? Colors.orange.withOpacity(0.1)
                          : Colors.grey.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(Sizes.radius_4),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          returnModel.hasProducts ? Icons.inventory : Icons.note_alt,
                          size: Sizes.iconSize_12,
                          color: returnModel.hasProducts ? Colors.orange : Colors.grey,
                        ),
                        SizedBox(width: Sizes.width_2),
                        Text(
                          returnModel.hasProducts ? 'منتجات' : 'ملاحظة',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: returnModel.hasProducts ? Colors.orange : Colors.grey,
                            fontSize: 10,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              
              // Notes (if available)
              if (returnModel.notes != null && returnModel.notes!.isNotEmpty) ...[
                SizedBox(height: Sizes.height_8),
                Container(
                  padding: EdgeInsets.all(Sizes.paddingAll_8),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade50,
                    borderRadius: BorderRadius.circular(Sizes.radius_4),
                  ),
                  child: Text(
                    returnModel.notes!,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: Colors.grey.shade700,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  void _performSearch() {
    context.read<ReturnProvider>().filterReturns(
      _searchController.text,
      type: _selectedReturnType,
    );
  }

  void _showReturnDetails(ReturnModel returnModel) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('تفاصيل الإرجاع #${returnModel.id}'),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildDetailRow('النوع', returnModel.isCustomerReturn ? 'إرجاع عميل' : 'إرجاع مورد'),
              _buildDetailRow('العميل/المورد', returnModel.contactName),
              _buildDetailRow('التاريخ', returnModel.date),
              _buildDetailRow('المبلغ الإجمالي', NumFormat.currency(returnModel.totalAmount)),
              if (returnModel.discount > 0)
                _buildDetailRow('الخصم', NumFormat.currency(returnModel.discount)),
              _buildDetailRow('طريقة المعالجة', returnModel.hasProducts ? 'منتجات محددة' : 'ملاحظة فقط'),
              if (returnModel.hasProducts && returnModel.productsCount != null)
                _buildDetailRow('عدد المنتجات', '${returnModel.productsCount}'),
              if (returnModel.notes != null && returnModel.notes!.isNotEmpty)
                _buildDetailRow('الملاحظات', returnModel.notes!),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('إغلاق'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _editReturn(returnModel);
            },
            child: const Text('تعديل'),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: Sizes.paddingAll_4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              '$label:',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
        ],
      ),
    );
  }

  void _handleMenuAction(String action, ReturnModel returnModel) {
    switch (action) {
      case 'edit':
        _editReturn(returnModel);
        break;
      case 'delete':
        _deleteReturn(returnModel);
        break;
    }
  }

  void _editReturn(ReturnModel returnModel) {
    Navigator.pushNamed(
      context,
      '/edit-return',
      arguments: {'returnId': returnModel.id},
    );
  }

  Future<void> _deleteReturn(ReturnModel returnModel) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('تأكيد الحذف'),
        content: Text('هل أنت متأكد من حذف إرجاع ${returnModel.contactName}؟'),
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

    if (confirmed == true && returnModel.id != null) {
      await context.read<ReturnProvider>().deleteReturn(context, returnModel.id!);
    }
  }
}
```

## 🎨 Screen Features

### List Display

- **Return Cards**: Clean card design showing key information
- **Color Coding**: Green for customer returns, blue for supplier returns
- **Quick Info**: Contact name, amount, date, processing method
- **Notes Preview**: Shows notes if available (truncated)

### Search & Filtering

- **Search Bar**: Search by contact name or notes
- **Return Type Filter**: Filter by customer/supplier returns
- **Real-time Filtering**: Immediate results as user types
- **Filter Chips**: Quick filter selection on mobile

### Actions

- **View Details**: Tap card to see full details dialog
- **Edit Return**: Edit existing returns
- **Delete Return**: Delete with confirmation dialog
- **Refresh**: Pull to refresh or refresh button

### Statistics

- **Quick Stats**: Total returns, customer/supplier breakdown, total amount
- **Desktop Sidebar**: Dedicated filters and stats section
- **Mobile Filters**: Compact filter chips

### Responsive Design

- **Mobile Layout**: Search bar and filter chips at top
- **Desktop Layout**: Sidebar with filters and stats
- **Empty State**: Helpful empty state with call-to-action

## ✅ Completion Criteria

- [ ] ReturnListScreen widget created with complete functionality
- [ ] Responsive layout (mobile + desktop)
- [ ] Returns list with card-based display
- [ ] Search functionality with real-time filtering
- [ ] Return type filtering (customer/supplier/all)
- [ ] Return card design with all key information
- [ ] Color coding for different return types
- [ ] Action menu for each return (edit/delete)
- [ ] Return details dialog
- [ ] Delete confirmation dialog
- [ ] Empty state design
- [ ] Statistics section
- [ ] Pull-to-refresh functionality
- [ ] Loading states
- [ ] Navigation to create/edit screens
- [ ] Provider integration for data management

## 📝 Notes

- Screen follows existing list screen patterns in the app
- Provides comprehensive return management functionality
- Supports both quick actions and detailed views
- Responsive design adapts to different screen sizes
- Includes helpful statistics and filtering options

## 🔗 Dependencies

- Requires completion of [Task 2.1: Create Return Provider](./task_2_1_create_return_provider.md)
- Requires completion of [Task 1.1: Create Return Models](./task_1_1_create_return_models.md)
- Uses existing widgets and utilities
- Integrates with navigation system

## ⏭️ Next Tasks

After completion, proceed to [Task 5.1: Create Return API Service](./task_5_1_return_api_service.md)
