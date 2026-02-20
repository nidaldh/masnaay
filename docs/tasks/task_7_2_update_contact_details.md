# Task 7.2: Update Contact Details Screens

## 📋 Objective

Update existing contact details screens to display return history and statistics, integrating the return functionality with contact management.

## 🗂️ Files to Update

### Update Contact Details Screen

**File:** `lib/screens/contact/contact_details_screen.dart` (or equivalent)

**Changes to make:**

Add return history section to the existing contact details screen. The exact implementation depends on your current contact details structure:

```dart
// Add return-related imports
import 'package:mahaly/models/return/return_model.dart';
import 'package:mahaly/providers/return_provider.dart';

class ContactDetailsScreen extends StatefulWidget {
  // ...existing code...
}

class _ContactDetailsScreenState extends State<ContactDetailsScreen> 
    with TickerProviderStateMixin {
  
  // Add tab controller if using tabs
  late TabController _tabController;
  
  @override
  void initState() {
    super.initState();
    
    // Initialize tab controller (if using tabs)
    _tabController = TabController(length: 4, vsync: this); // Adjust length as needed
    
    // Fetch contact returns when screen loads
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ContactProvider>().fetchContactReturns(widget.contact.id!);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.contact.name),
        // ...existing app bar code...
        bottom: TabBar(
          controller: _tabController,
          tabs: [
            Tab(text: 'التفاصيل'),
            Tab(text: 'الطلبات'),
            Tab(text: 'المدفوعات'),
            Tab(text: 'الإرجاعات'), // New returns tab
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildDetailsTab(),
          _buildOrdersTab(),
          _buildPaymentsTab(),
          _buildReturnsTab(), // New returns tab
        ],
      ),
    );
  }

  // New returns tab
  Widget _buildReturnsTab() {
    return Consumer<ContactProvider>(
      builder: (context, contactProvider, child) {
        final returns = contactProvider.getContactReturns(widget.contact.id!);
        final stats = contactProvider.getContactReturnStats(widget.contact.id!);
        final isLoading = contactProvider.isLoadingReturns;

        return RefreshIndicator(
          onRefresh: () => contactProvider.fetchContactReturns(widget.contact.id!),
          child: Column(
            children: [
              // Returns Statistics Card
              _buildReturnsStatsCard(stats),
              
              // Returns List
              Expanded(
                child: isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : returns.isEmpty
                        ? _buildEmptyReturnsState()
                        : _buildReturnsList(returns),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildReturnsStatsCard(Map<String, dynamic> stats) {
    final theme = Theme.of(context);
    
    return Card(
      margin: EdgeInsets.all(Sizes.paddingAll_16),
      child: Padding(
        padding: EdgeInsets.all(Sizes.paddingAll_16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.analytics_outlined,
                  color: theme.primaryColor,
                  size: Sizes.iconSize_24,
                ),
                SizedBox(width: Sizes.width_8),
                Text(
                  'إحصائيات الإرجاعات',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            
            SizedBox(height: Sizes.height_16),
            
            Row(
              children: [
                Expanded(
                  child: _buildStatItem(
                    'إجمالي الإرجاعات',
                    '${stats['total_returns'] ?? 0}',
                    Icons.assignment_return,
                    Colors.blue,
                  ),
                ),
                Expanded(
                  child: _buildStatItem(
                    'إرجاع العملاء',
                    '${stats['customer_returns'] ?? 0}',
                    Icons.person_remove,
                    Colors.green,
                  ),
                ),
              ],
            ),
            
            SizedBox(height: Sizes.height_12),
            
            Row(
              children: [
                Expanded(
                  child: _buildStatItem(
                    'إرجاع الموردين',
                    '${stats['supplier_returns'] ?? 0}',
                    Icons.business_center,
                    Colors.orange,
                  ),
                ),
                Expanded(
                  child: _buildStatItem(
                    'إجمالي المبلغ',
                    NumFormat.currency(stats['total_amount'] ?? 0),
                    Icons.attach_money,
                    Colors.purple,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatItem(String label, String value, IconData icon, Color color) {
    final theme = Theme.of(context);
    
    return Container(
      padding: EdgeInsets.all(Sizes.paddingAll_12),
      margin: EdgeInsets.symmetric(horizontal: Sizes.paddingAll_4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(Sizes.radius_8),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: Sizes.iconSize_20),
          SizedBox(height: Sizes.height_4),
          Text(
            value,
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          Text(
            label,
            style: theme.textTheme.bodySmall?.copyWith(
              color: Colors.grey.shade600,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyReturnsState() {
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
            'لم يتم تسجيل أي إرجاعات لهذا العميل/المورد',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Colors.grey.shade500,
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: Sizes.height_24),
          ElevatedButton.icon(
            onPressed: () => _createNewReturn(),
            icon: const Icon(Icons.add),
            label: const Text('إنشاء إرجاع جديد'),
          ),
        ],
      ),
    );
  }

  Widget _buildReturnsList(List<ReturnModel> returns) {
    return ListView.builder(
      padding: EdgeInsets.all(Sizes.paddingAll_16),
      itemCount: returns.length,
      itemBuilder: (context, index) {
        final return_ = returns[index];
        return _buildReturnCard(return_);
      },
    );
  }

  Widget _buildReturnCard(ReturnModel return_) {
    final theme = Theme.of(context);
    final isCustomerReturn = return_.isCustomerReturn;
    final color = isCustomerReturn ? Colors.green : Colors.blue;
    
    return Card(
      elevation: Sizes.elevation_1,
      margin: EdgeInsets.only(bottom: Sizes.height_8),
      child: InkWell(
        onTap: () => _viewReturnDetails(return_),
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
                          isCustomerReturn ? 'إرجاع عميل' : 'إرجاع مورد',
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
                    return_.date,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: Colors.grey.shade600,
                    ),
                  ),
                  
                  SizedBox(width: Sizes.width_8),
                  
                  // More actions
                  PopupMenuButton<String>(
                    onSelected: (value) => _handleReturnAction(value, return_),
                    itemBuilder: (context) => [
                      const PopupMenuItem(
                        value: 'view',
                        child: Row(
                          children: [
                            Icon(Icons.visibility_outlined, size: 18),
                            SizedBox(width: 8),
                            Text('عرض التفاصيل'),
                          ],
                        ),
                      ),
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
                    ],
                    child: Icon(
                      Icons.more_vert,
                      color: Colors.grey.shade600,
                      size: Sizes.iconSize_20,
                    ),
                  ),
                ],
              ),
              
              SizedBox(height: Sizes.height_12),
              
              // Amount and Details
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          NumFormat.currency(return_.totalAmount),
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: theme.primaryColor,
                          ),
                        ),
                        if (return_.hasProducts && return_.productsCount != null)
                          Text(
                            '${return_.productsCount} منتج',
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
                      color: return_.hasProducts 
                          ? Colors.orange.withOpacity(0.1)
                          : Colors.grey.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(Sizes.radius_4),
                    ),
                    child: Text(
                      return_.hasProducts ? 'منتجات' : 'ملاحظة',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: return_.hasProducts ? Colors.orange : Colors.grey,
                        fontSize: 10,
                      ),
                    ),
                  ),
                ],
              ),
              
              // Notes (if available)
              if (return_.notes != null && return_.notes!.isNotEmpty) ...[
                SizedBox(height: Sizes.height_8),
                Container(
                  padding: EdgeInsets.all(Sizes.paddingAll_8),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade50,
                    borderRadius: BorderRadius.circular(Sizes.radius_4),
                  ),
                  child: Text(
                    return_.notes!,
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

  void _createNewReturn() {
    Navigator.pushNamed(
      context,
      '/create-return',
      arguments: {
        'preselectedContactId': widget.contact.id,
        'preselectedContactName': widget.contact.name,
        'contactType': widget.contact.type, // customer or vendor
      },
    );
  }

  void _viewReturnDetails(ReturnModel return_) {
    Navigator.pushNamed(
      context,
      '/edit-return',
      arguments: {'returnId': return_.id},
    );
  }

  void _handleReturnAction(String action, ReturnModel return_) {
    switch (action) {
      case 'view':
        _viewReturnDetails(return_);
        break;
      case 'edit':
        _viewReturnDetails(return_);
        break;
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }
}
```

### Alternative: Returns Section in Existing Screen

If you prefer to add returns as a section rather than a tab:

```dart
// Add this widget to your existing contact details screen
Widget _buildReturnsSection() {
  return Consumer<ContactProvider>(
    builder: (context, contactProvider, child) {
      final returns = contactProvider.getContactReturns(widget.contact.id!);
      final stats = contactProvider.getContactReturnStats(widget.contact.id!);
      final isLoading = contactProvider.isLoadingReturns;

      return Card(
        margin: EdgeInsets.all(Sizes.paddingAll_16),
        child: Padding(
          padding: EdgeInsets.all(Sizes.paddingAll_16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Section Header
              Row(
                children: [
                  Icon(
                    Icons.assignment_return,
                    color: Theme.of(context).primaryColor,
                    size: Sizes.iconSize_24,
                  ),
                  SizedBox(width: Sizes.width_8),
                  Text(
                    'الإرجاعات',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Spacer(),
                  TextButton.icon(
                    onPressed: () => _createNewReturn(),
                    icon: const Icon(Icons.add, size: 18),
                    label: const Text('إضافة إرجاع'),
                  ),
                ],
              ),
              
              SizedBox(height: Sizes.height_16),
              
              // Quick Stats
              if (stats['total_returns'] > 0) ...[
                Row(
                  children: [
                    _buildQuickStat('إجمالي', '${stats['total_returns']}'),
                    _buildQuickStat('المبلغ', NumFormat.currency(stats['total_amount'])),
                  ],
                ),
                SizedBox(height: Sizes.height_16),
              ],
              
              // Recent Returns
              if (isLoading)
                const Center(child: CircularProgressIndicator())
              else if (returns.isEmpty)
                Container(
                  padding: EdgeInsets.all(Sizes.paddingAll_16),
                  child: Center(
                    child: Text(
                      'لا توجد إرجاعات',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ),
                )
              else
                Column(
                  children: [
                    ...returns.take(3).map((return_) => 
                      _buildCompactReturnCard(return_)
                    ),
                    if (returns.length > 3)
                      TextButton(
                        onPressed: () => _viewAllReturns(),
                        child: Text('عرض جميع الإرجاعات (${returns.length})'),
                      ),
                  ],
                ),
            ],
          ),
        ),
      );
    },
  );
}

Widget _buildQuickStat(String label, String value) {
  return Expanded(
    child: Container(
      padding: EdgeInsets.all(Sizes.paddingAll_8),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(Sizes.radius_6),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            label,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Colors.grey.shade600,
            ),
          ),
        ],
      ),
    ),
  );
}
```

## ✅ Completion Criteria

- [ ] Returns tab/section added to contact details screen
- [ ] Return statistics card implemented
- [ ] Returns list display implemented
- [ ] Empty state for no returns implemented
- [ ] Return card design with key information
- [ ] Action menu for individual returns
- [ ] Create new return functionality
- [ ] Navigation to return details/edit
- [ ] Loading states for return operations
- [ ] Refresh functionality for return data
- [ ] Contact preselection when creating returns
- [ ] Proper disposal of controllers/resources
- [ ] Error handling for return operations
- [ ] Responsive design considerations

## 📝 Notes

- Integrates seamlessly with existing contact details screen
- Provides comprehensive return overview for each contact
- Supports both tabbed and sectioned layouts
- Includes quick actions for return management
- Maintains consistent design with rest of app

## 🔗 Dependencies

- Requires completion of [Task 7.1: Update Contact Provider](./task_7_1_update_contact_provider.md)
- Uses existing contact details screen structure
- Integrates with return navigation system
- Uses return models and utilities

## ⏭️ Next Tasks

After completion, proceed to [Task 8.1: Add Return Translations](./task_8_1_add_translations.md)
