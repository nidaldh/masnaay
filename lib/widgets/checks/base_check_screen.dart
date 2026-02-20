import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mahaly/const/enums.dart';
import 'package:mahaly/models/check_model.dart';
import 'package:mahaly/screens/base_screen.dart';
import 'package:mahaly/utils/api_client.dart';

import 'package:mahaly/utils/date_formatter.dart';
import 'package:mahaly/utils/number_formatter.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/widgets/sales/date_dropdowns.dart';
import 'package:shimmer/shimmer.dart';

abstract class BaseChecksScreen extends StatefulWidget {
  const BaseChecksScreen({
    super.key,
    this.initialStatus = CheckStatus.pending,
  });

  final CheckStatus? initialStatus;

  String get apiEndpoint;

  String get screenTitle;

  @override
  _BaseChecksScreenState createState() => _BaseChecksScreenState();
}

class _BaseChecksScreenState extends State<BaseChecksScreen>
    with SingleTickerProviderStateMixin {
  bool isLoading = true;
  List<CheckModel> checks = [];
  late Map<dynamic, bool> _expandedChecks;
  int? selectedDay;
  int? selectedMonth;
  int? selectedYear;
  int? isEditingDateIndex;
  CheckStatus? _selectedStatus;
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _selectedStatus = widget.initialStatus;
    _expandedChecks = {};

    fetchChecks();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> fetchChecks() async {
    setState(() => isLoading = true);

    try {
      final queryParams = <String, dynamic>{};
      if (_selectedStatus != null) {
        queryParams['status'] = _selectedStatus!.code;
      }

      final response = await ApiClient.get(
        widget.apiEndpoint,
        query: queryParams,
      );

      if (response.statusCode == 200) {
        final rawList = response.data['checks'] as List;
        final loadedChecks =
            rawList.map((json) => CheckModel.fromJson(json)).toList();

        setState(() {
          checks = loadedChecks;
          _expandedChecks = {for (var check in checks) check.id: false};
        });

        HapticFeedback.mediumImpact();
      }
    } catch (e, s) {
      debugPrint('$e\n$s');
      _showErrorSnackbar('Failed to load checks');
    } finally {
      setState(() => isLoading = false);
    }
  }

  void _showErrorSnackbar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  List<CheckModel> get filteredChecks {
    if (_searchQuery.isEmpty) return checks;

    return checks.where((check) {
      final lowerQuery = _searchQuery.toLowerCase();
      final checkNumber = check.checkNumber.toLowerCase() ?? '';
      final issuer = check.issuerName?.toLowerCase() ?? '';
      final bank = check.bank?.nameAr.toLowerCase() ?? '';

      return checkNumber.contains(lowerQuery) ||
          issuer.contains(lowerQuery) ||
          bank.contains(lowerQuery) ||
          check.amount.toString().contains(lowerQuery);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final mediaQuery = MediaQuery.of(context);
    final isLandscape = mediaQuery.orientation == Orientation.landscape;
    final groupedChecks = groupChecksByMonthYear(filteredChecks);

    return BaseScreen(
      title: widget.screenTitle,
      body: Column(
        children: [
          _buildSearchAndFilter(theme),
          Expanded(
            child: isLoading
                ? _buildLoadingShimmer()
                : filteredChecks.isEmpty
                    ? _buildEmptyWidget()
                    : isLandscape
                        ? _buildLandscapeLayout(theme, groupedChecks)
                        : _buildPortraitLayout(theme, groupedChecks),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchAndFilter(ThemeData theme) {
    return Container(
      margin: EdgeInsets.all(Sizes.paddingAll_12),
      padding: EdgeInsets.symmetric(vertical: Sizes.paddingAll_8),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(Sizes.radius_10),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 5,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: Sizes.paddingAll_12),
            child: TextFormField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'بحث عن شيك',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          setState(() {
                            _searchController.clear();
                            _searchQuery = '';
                          });
                        },
                      )
                    : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(Sizes.radius_8),
                  borderSide: BorderSide(color: theme.dividerColor),
                ),
                contentPadding: const EdgeInsets.symmetric(vertical: 8),
              ),
              onChanged: (value) {
                setState(() {
                  _searchQuery = value;
                });
              },
            ),
          ),
          SizedBox(height: Sizes.height_10),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: EdgeInsets.symmetric(horizontal: Sizes.paddingAll_12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildFilterChip(theme, null, 'الكل'),
                SizedBox(width: Sizes.width_8),
                _buildFilterChip(theme, CheckStatus.pending, 'معلقة'),
                SizedBox(width: Sizes.width_8),
                _buildFilterChip(theme, CheckStatus.cleared, 'مدفوعة'),
                SizedBox(width: Sizes.width_8),
                _buildFilterChip(theme, CheckStatus.bounced, 'مرتجعة'),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLoadingShimmer() {
    return Shimmer.fromColors(
      baseColor: Colors.grey[300]!,
      highlightColor: Colors.grey[100]!,
      child: ListView.builder(
        padding: EdgeInsets.all(Sizes.paddingAll_16),
        itemCount: 5,
        itemBuilder: (context, index) {
          return Card(
            margin: EdgeInsets.only(bottom: Sizes.paddingAll_16),
            child: Padding(
              padding: EdgeInsets.all(Sizes.paddingAll_16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        width: 120,
                        height: 24,
                        color: Colors.white,
                      ),
                      Container(
                        width: 100,
                        height: 24,
                        color: Colors.white,
                      ),
                    ],
                  ),
                  SizedBox(height: Sizes.height_16),
                  Container(
                    width: double.infinity,
                    height: 60,
                    color: Colors.white,
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildPortraitLayout(
      ThemeData theme, Map<String, Map<String, dynamic>> groupedChecks) {
    return ListView.builder(
      padding: EdgeInsets.all(Sizes.paddingAll_16),
      physics: const AlwaysScrollableScrollPhysics(),
      itemCount: groupedChecks.length,
      itemBuilder: (context, index) {
        final entry = groupedChecks.entries.elementAt(index);
        return _buildChecksGroupCard(theme, entry.key, entry.value);
      },
    );
  }

  Widget _buildLandscapeLayout(
      ThemeData theme, Map<String, Map<String, dynamic>> groupedChecks) {
    return GridView.builder(
      padding: EdgeInsets.all(Sizes.paddingAll_16),
      physics: const AlwaysScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 1.2,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
      ),
      itemCount: groupedChecks.length,
      itemBuilder: (context, index) {
        final entry = groupedChecks.entries.elementAt(index);
        return _buildChecksGroupCard(theme, entry.key, entry.value);
      },
    );
  }

  Future<void> updateCheckDueDate(int id, DateTime newDueDate) async {
    try {
      final response = await ApiClient.put(
        '${widget.apiEndpoint}/$id/due-date',
        {'due_date': dateFormatter.format(newDueDate)},
      );
      if (response.statusCode == 200) {
        fetchChecks();
      }
    } catch (e, s) {
      debugPrint('$e\n$s');
      if (e is DioException) {
        ApiClient.logError(e, s);
      } else {
        ApiClient.logError(e, s);
      }
    }
  }

  Future<void> updateCheckStatus(int id, CheckStatus status) async {
    try {
      final response = await ApiClient.put(
        '${widget.apiEndpoint}/$id/status',
        {'status': status.code},
      );
      if (response.statusCode == 200) {
        fetchChecks();
      } else {
        // Handle error
      }
    } catch (e, s) {
      // Log or handle error
      debugPrint('$e\n$s');
    }
  }

  void _showConfirmationDialog(CheckModel check, DateTime newDueDate) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('تأكيد تحديث التاريخ'),
        content: const Text(
          'التاريخ المحدد في الماضي. هل تريد تحديث تاريخ الاستحقاق؟',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('إلغاء'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              updateCheckDueDate(check.id, newDueDate);
            },
            child: const Text('تأكيد'),
          ),
        ],
      ),
    );
  }

  Map<String, Map<String, dynamic>> groupChecksByMonthYear(
      List<CheckModel> checks) {
    final Map<String, Map<String, dynamic>> groupedChecks = {};
    for (var check in checks) {
      final monthYear =
          '${check.dueDate!.year}-${check.dueDate!.month.toString().padLeft(2, '0')}';
      if (groupedChecks.containsKey(monthYear)) {
        groupedChecks[monthYear]!['checks'].add(check);
        groupedChecks[monthYear]!['totalAmount'] += check.amount;
      } else {
        groupedChecks[monthYear] = {
          'checks': [check],
          'totalAmount': check.amount,
        };
      }
    }
    return groupedChecks;
  }

  Widget _buildFilterChip(ThemeData theme, CheckStatus? status, String label) {
    final isSelected = _selectedStatus == status;

    return FilterChip(
      selected: isSelected,
      showCheckmark: false,
      label: Text(label),
      labelStyle: TextStyle(
        color: isSelected ? Colors.white : theme.textTheme.bodyLarge?.color,
        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
      ),
      backgroundColor: Colors.grey[200],
      selectedColor: theme.primaryColor,
      onSelected: (selected) {
        setState(() {
          _selectedStatus = selected ? status : null;
        });
        fetchChecks();
      },
    );
  }

  Widget _buildChecksGroupCard(
      ThemeData theme, String monthYear, Map<String, dynamic> groupData) {
    final checks = groupData['checks'] as List<CheckModel>;
    final totalAmount = groupData['totalAmount'];

    return Card(
      margin: EdgeInsets.only(bottom: Sizes.paddingAll_16),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Sizes.radius_10),
      ),
      child: Padding(
        padding: EdgeInsets.all(Sizes.paddingAll_12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'الشهر: $monthYear',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: theme.primaryColorDark,
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.green.shade50,
                    borderRadius: BorderRadius.circular(Sizes.radius_10),
                  ),
                  child: Text(
                    'المجموع: ${numberFormatter.format(totalAmount)}',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: Colors.green[700],
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: Sizes.height_10),
            _buildChecksList(theme, checks, _expandedChecks),
          ],
        ),
      ),
    );
  }

  Widget _buildChecksList(ThemeData theme, List<CheckModel> checks,
      Map<dynamic, bool> expandedList) {
    return ExpansionPanelList(
      animationDuration: const Duration(milliseconds: 300),
      expandedHeaderPadding: const EdgeInsets.symmetric(vertical: 4),
      dividerColor: Colors.grey[300],
      elevation: 1,
      expansionCallback: (panelIndex, isOpen) {
        setState(() {
          expandedList[checks[panelIndex].id] = isOpen;
        });
      },
      children: checks.asMap().entries.map((entry) {
        final check = entry.value;

        return ExpansionPanel(
          canTapOnHeader: true,
          isExpanded: expandedList[check.id] ?? false,
          backgroundColor: Colors.grey[50],
          headerBuilder: (context, isOpen) {
            return ListTile(
              title: Text(
                numberFormatter.format(check.amount),
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              subtitle: Text(
                'تاريخ الاستحقاق: ${dateFormatter.format(check.dueDate!)}',
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w500,
                  color: theme.hintColor,
                ),
              ),
              trailing: _buildStatusChip(theme, check.status),
            );
          },
          body: _buildCheckInfo(theme, check),
        );
      }).toList(),
    );
  }

  Widget _buildCheckInfo(ThemeData theme, CheckModel check) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(
          horizontal: Sizes.paddingAll_16, vertical: Sizes.paddingAll_12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(Sizes.radius_10),
          bottomRight: Radius.circular(Sizes.radius_10),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildDetailRow('رقم الشيك', check.checkNumber),
          _buildDetailRow('المصدر', check.issuerName),
          _buildDetailRow('البنك', check.bank?.nameAr),
          _buildDetailRow('الزبون', check.customer),
          _buildDetailRow('المستفيد', check.vendor),
          if (check.status == CheckStatus.pending) ...[
            if (_needsActionButton(check)) _buildActionButtonsRow(check),
            _buildDueDateEditor(check),
          ],
        ],
      ),
    );
  }

  bool _needsActionButton(CheckModel check) {
    return check.dueDate != null &&
        check.dueDate!.isBefore(DateTime.now().add(const Duration(days: 1))) &&
        check.status != CheckStatus.cleared;
  }

  Widget _buildActionButtonsRow(CheckModel check) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: [
        ElevatedButton(
          onPressed: () =>
              _showStatusConfirmationDialog(check, CheckStatus.cleared),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.green.shade600,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(Sizes.radius_8),
            ),
          ),
          child: const Text(
            'تم الدفع',
            style: TextStyle(color: Colors.white),
          ),
        ),
        SizedBox(height: Sizes.height_10),
        ElevatedButton(
          onPressed: () =>
              _showStatusConfirmationDialog(check, CheckStatus.bounced),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.red.shade600,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(Sizes.radius_8),
            ),
          ),
          child: const Text(
            'إرجاع',
            style: TextStyle(color: Colors.white),
          ),
        ),
      ],
    );
  }

  Widget _buildDueDateEditor(CheckModel check) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              'تاريخ الاستحقاق: ${dateFormatter.format(check.dueDate!)}',
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            IconButton(
              icon: const Icon(Icons.edit),
              onPressed: () {
                setState(() {
                  if (isEditingDateIndex == check.id) {
                    isEditingDateIndex = null;
                  } else {
                    isEditingDateIndex = check.id;
                    selectedDay = check.dueDate?.day;
                    selectedMonth = check.dueDate?.month;
                    selectedYear = check.dueDate?.year;
                  }
                });
              },
            ),
          ],
        ),
        if (isEditingDateIndex == check.id) ...[
          DateDropdowns(
            selectedDay: selectedDay,
            selectedMonth: selectedMonth,
            selectedYear: selectedYear,
            onDayChanged: (value) {
              setState(() => selectedDay = value);
            },
            onMonthChanged: (value) {
              setState(() {
                selectedMonth = value;
                if (selectedDay != null &&
                    selectedDay! >
                        DateDropdowns.daysInMonth(
                            selectedYear, selectedMonth)) {
                  selectedDay = null;
                }
              });
            },
            onYearChanged: (value) {
              setState(() {
                selectedYear = value;
                if (selectedDay != null &&
                    selectedDay! >
                        DateDropdowns.daysInMonth(
                            selectedYear, selectedMonth)) {
                  selectedDay = null;
                }
              });
            },
          ),
          SizedBox(height: Sizes.height_10),
          ElevatedButton.icon(
            onPressed: () {
              if (selectedDay != null &&
                  selectedMonth != null &&
                  selectedYear != null) {
                final newDate =
                    DateTime(selectedYear!, selectedMonth!, selectedDay!);
                if (newDate.isBefore(DateTime.now())) {
                  _showConfirmationDialog(check, newDate);
                } else {
                  updateCheckDueDate(check.id, newDate);
                }
              }
            },
            icon: const Icon(Icons.update),
            label: const Text('تحديث التاريخ'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blue,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(Sizes.radius_8),
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildDetailRow(String label, String? value) {
    if (value == null || value.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: EdgeInsets.only(top: Sizes.paddingAll_8),
      child: Row(
        children: [
          Text(
            '$label: ',
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          Expanded(
            child: Text(value, softWrap: true),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusChip(ThemeData theme, CheckStatus status) {
    Color background;
    switch (status) {
      case CheckStatus.pending:
        background = Colors.orange.shade200;
        break;
      case CheckStatus.cleared:
        background = Colors.green.shade200;
        break;
      case CheckStatus.bounced:
        background = Colors.red.shade200;
        break;
      default:
        background = Colors.grey.shade300;
    }
    return Chip(
      backgroundColor: background,
      label: Text(
        status.name,
        style: theme.textTheme.bodyMedium?.copyWith(
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  void _showStatusConfirmationDialog(CheckModel check, CheckStatus newStatus) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('تأكيد تحديث الحالة'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('هل أنت متأكد أنك تريد تحديث حالة الشيك؟'),
            if (newStatus == CheckStatus.cleared)
              SizedBox(height: Sizes.height_10),
            if (newStatus == CheckStatus.cleared)
              const Text(
                'ملاحظة: سيتأثر رصير الصندوق بهده العملية.',
                style: TextStyle(color: Colors.red),
              ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('إلغاء'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              updateCheckStatus(check.id, newStatus);
            },
            child: const Text('تأكيد'),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyWidget() {
    return SizedBox(
      height: MediaQuery.of(context).size.height * 0.6,
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'لا توجد شيكات متاحة.',
              style: TextStyle(
                fontSize: Sizes.textSize_16,
                color: Colors.grey[600],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
