import 'package:flutter/material.dart';
import 'package:mahaly/const/payment_type_enum.dart';
import 'package:mahaly/models/vendor/vendor_payment_model.dart';
import 'package:mahaly/providers/base_payment_provider.dart'; // Keep BasePaymentProvider
import 'package:mahaly/utils/api_client.dart';
import 'package:mahaly/utils/snack_bar.dart';
import 'package:mahaly/models/bank_model.dart';
import 'package:mahaly/models/check_model.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/widgets/sales/date_dropdowns.dart';

class CheckForm extends StatefulWidget {
  final BasePaymentProvider paymentProvider;

  // Remove isPayable, add paymentDirection
  final PaymentDirection paymentDirection;

  const CheckForm({
    super.key,
    required this.paymentProvider,
    required this.paymentDirection, // Make it required
  });

  @override
  _CheckFormState createState() => _CheckFormState();
}

class _CheckFormState extends State<CheckForm> {
  final _formKey = GlobalKey<FormState>();
  bool _isFormVisible = false;
  final TextEditingController checkNumberController = TextEditingController();
  final TextEditingController checkAmountController = TextEditingController();
  final TextEditingController issuerNameController = TextEditingController();
  final TextEditingController dueDateController = TextEditingController();
  BankModel? selectedBank;
  int? selectedDay;
  int? selectedMonth;
  int? selectedYear;
  late CheckType _fixedCheckType; // Make it late and non-nullable

  List<BankModel> banks = [];

  @override
  void initState() {
    super.initState();
    // Determine the fixed check type based on direction
    _fixedCheckType = widget.paymentDirection == PaymentDirection.pay
        ? CheckType.payable
        : CheckType.receivable;
    _loadBanks();
  }

  Future<List<BankModel>> fetchBanks() async {
    try {
      final response = await ApiClient.get('/api/common/banks');
      final List<dynamic> data = response.data['banks'];
      return data.map((json) => BankModel.fromJson(json)).toList();
    } catch (e) {
      rethrow;
    }
  }

  Future<void> _loadBanks() async {
    try {
      final fetchedBanks = await fetchBanks();
      // Check if the widget is still mounted before calling setState
      if (mounted) {
        setState(() {
          banks = fetchedBanks;
        });
      }
    } catch (e) {
      if (mounted) {
        errorSnackBar('حدث خطأ في تحميل قائمة البنوك');
      }
    }
  }

  @override
  void dispose() {
    checkNumberController.dispose();
    checkAmountController.dispose();
    issuerNameController.dispose();
    dueDateController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final String checkTypeLabel = _fixedCheckType == CheckType.payable
        ? 'شيك صادر (دفع)'
        : 'شيك وارد (استلام)';

    return Card(
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(Sizes.radius_10)),
      margin: EdgeInsets.zero,
      child: Padding(
        padding: EdgeInsets.all(Sizes.paddingAll_16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            // Use the spacing extension if you added it, otherwise manage manually
            // spacing: Sizes.paddingAll_16,
            children: _buildFormChildren(context, theme, checkTypeLabel),
          ),
        ),
      ),
    );
  }

  List<Widget> _buildFormChildren(
      BuildContext context, ThemeData theme, String checkTypeLabel) {
    List<Widget> children = [];

    // Existing Checks Section
    final relevantChecks = widget.paymentProvider.checks
        .where((check) => check.type == _fixedCheckType)
        .toList();
    if (relevantChecks.isNotEmpty) {
      children.addAll(_buildExistingChecksList(theme, relevantChecks));
      children.add(SizedBox(height: Sizes.paddingAll_16)); // Spacing
    }

    // Form Section (if visible)
    if (_isFormVisible) {
      children.addAll([
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'معلومات الشيك',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: theme.primaryColorDark,
              ),
            ),
            Chip(
              // Display the fixed check type
              label: Text(checkTypeLabel),
              backgroundColor: theme.colorScheme.secondary.withOpacity(0.1),
              labelStyle: TextStyle(
                  color: theme.colorScheme.secondary,
                  fontWeight: FontWeight.bold),
            ),
          ],
        ),
        SizedBox(height: Sizes.paddingAll_16), // Spacing
        _buildCustomTextField(
          controller: checkNumberController,
          labelText: 'رقم الشيك',
          hintText: 'أدخل رقم الشيك',
          icon: Icons.confirmation_number,
          keyboardType: TextInputType.number,
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'الرجاء إدخال رقم الشيك';
            }
            return null;
          },
        ),
        SizedBox(height: Sizes.paddingAll_16), // Spacing
        _buildCustomTextField(
          controller: checkAmountController,
          labelText: 'قيمة الشيك',
          // Corrected label
          hintText: 'أدخل قيمة الشيك',
          icon: Icons.money,
          keyboardType: TextInputType.number,
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'الرجاء إدخال قيمة الشيك';
            }
            if (double.tryParse(value) == null) {
              return 'الرجاء إدخال قيمة صحيحة';
            }
            return null;
          },
        ),
        SizedBox(height: Sizes.paddingAll_16), // Spacing
        if (banks.isNotEmpty) ...[
          _buildBankDropdown(),
          SizedBox(height: Sizes.paddingAll_16), // Spacing
        ],
        // Conditionally show Issuer Name only for Receivable checks
        if (_fixedCheckType == CheckType.receivable) ...[
          _buildCustomTextField(
            controller: issuerNameController,
            labelText: 'اسم المصدر',
            hintText: 'اسم الجهة المصدرة للشيك',
            icon: Icons.person,
            validator: (value) {
              // Make validation conditional
              if (_fixedCheckType == CheckType.receivable &&
                  (value == null || value.isEmpty)) {
                return 'الرجاء إدخال اسم الجهة المصدرة';
              }
              return null;
            },
          ),
          SizedBox(height: Sizes.paddingAll_16), // Spacing
        ],
        DateDropdowns(
          selectedDay: selectedDay,
          selectedMonth: selectedMonth,
          selectedYear: selectedYear,
          onDayChanged: (value) {
            setState(() {
              selectedDay = value;
              _updateDueDateController();
            });
          },
          onMonthChanged: (value) {
            setState(() {
              selectedMonth = value;
              if (selectedDay != null &&
                  selectedDay! >
                      DateDropdowns.daysInMonth(selectedYear, selectedMonth)) {
                selectedDay = null;
              }
              _updateDueDateController();
            });
          },
          onYearChanged: (value) {
            setState(() {
              selectedYear = value;
              if (selectedDay != null &&
                  selectedDay! >
                      DateDropdowns.daysInMonth(selectedYear, selectedMonth)) {
                selectedDay = null;
              }
              _updateDueDateController();
            });
          },
        ),
        SizedBox(height: Sizes.paddingAll_16), // Spacing
        ElevatedButton.icon(
          onPressed: () {
            if (_formKey.currentState!.validate()) {
              addCheck(widget.paymentProvider);
            }
          },
          icon: const Icon(Icons.add),
          label: Text('إضافة $checkTypeLabel'), // Dynamic label
          style: ElevatedButton.styleFrom(
            backgroundColor: theme.colorScheme.secondary,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(Sizes.radius_10),
            ),
            elevation: Sizes.elevation_3,
            minimumSize: Size(double.infinity,
                48.0), // Make button wider - Replaced Sizes.buttonHeight_48
          ),
        ),
      ]);
    } else {
      // "Add New Check" Button (if form is not visible)
      children.add(
        ElevatedButton.icon(
          onPressed: () {
            setState(() {
              _isFormVisible = true;
            });
          },
          icon: const Icon(Icons.add),
          label: Text('اضافة $checkTypeLabel جديد'), // Dynamic label
          style: ElevatedButton.styleFrom(
            backgroundColor: theme.colorScheme.secondary,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(Sizes.radius_10),
            ),
            elevation: Sizes.elevation_3,
            minimumSize: Size(double.infinity,
                48.0), // Make button wider - Replaced Sizes.buttonHeight_48
          ),
        ),
      );
    }

    return children;
  }

  void _updateDueDateController() {
    if (selectedDay != null && selectedMonth != null && selectedYear != null) {
      // Ensure date components are valid before creating DateTime
      try {
        dueDateController.text =
            DateTime(selectedYear!, selectedMonth!, selectedDay!)
                .toIso8601String()
                .split('T')
                .first;
      } catch (e) {
        // Handle invalid date combination if necessary, though DateDropdowns should prevent this
        dueDateController.clear();
      }
    } else {
      dueDateController.clear();
    }
  }

  void addCheck(BasePaymentProvider paymentProvider) {
    final checkNumber = checkNumberController.text.trim();
    final amount = double.tryParse(checkAmountController.text) ?? 0.0;
    // Only read issuerName if it's a receivable check
    final issuerName = _fixedCheckType == CheckType.receivable
        ? issuerNameController.text.trim()
        : null;
    final dueDate = dueDateController.text.isNotEmpty
        ? DateTime.tryParse(dueDateController.text) // Use tryParse for safety
        : null;

    // Add validation for issuerName only if receivable
    if (checkNumber.isEmpty ||
        amount <= 0 ||
        selectedBank == null ||
        (_fixedCheckType == CheckType.receivable &&
            (issuerName == null || issuerName.isEmpty))) {
      errorSnackBar('الرجاء إدخال تفاصيل الشيك بشكل صحيح');
      return;
    }
    // Optional: Validate due date is not empty or in the past if needed
    if (dueDate == null) {
      errorSnackBar('الرجاء إدخال تاريخ استحقاق صحيح');
      return;
    }

    paymentProvider.addCheck(
      CheckModel(
        checkNumber: checkNumber,
        amount: amount,
        bank: selectedBank,
        issuerName: issuerName,
        // Will be null if payable
        dueDate: dueDate,
        type: _fixedCheckType, // Use the fixed type
      ),
    );
    checkNumberController.clear();
    checkAmountController.clear();
    issuerNameController.clear(); // Clear regardless of type
    dueDateController.clear();
    setState(() {
      selectedBank = null;
      selectedDay = null; // Reset date dropdowns
      selectedMonth = null;
      selectedYear = null;
      _isFormVisible = false; // Hide form after adding
    });
  }

  List<Widget> _buildExistingChecksList(
      ThemeData theme, List<CheckModel> relevantChecks) {
    final double relevantChecksTotal =
        relevantChecks.fold(0.0, (sum, check) => sum + (check.amount ?? 0.0));

    List<Widget> checkWidgets = [
      Text(
        'الشيكات المضافة (${_fixedCheckType == CheckType.payable ? "الصادرة" : "الواردة"})',
        style:
            theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
      ),
      SizedBox(height: Sizes.paddingAll_8),
    ];

    checkWidgets.addAll(List.generate(relevantChecks.length, (index) {
      final check = relevantChecks[index];
      return Card(
        color: theme.cardColor.withOpacity(0.9),
        margin: EdgeInsets.symmetric(vertical: Sizes.paddingAll_4),
        // Reduced margin
        shape: RoundedRectangleBorder(
          borderRadius:
              BorderRadius.circular(Sizes.radius_8), // Slightly smaller radius
        ),
        elevation: Sizes.elevation_1,
        // Reduced elevation
        child: ListTile(
          leading: Icon(Icons.receipt_long, color: theme.colorScheme.secondary),
          // Changed icon
          title: Text(
              'رقم: ${check.checkNumber} (${check.type == CheckType.receivable ? "وارد" : "صادر"})'),
          subtitle: Text(
            'مبلغ: ${check.amount} | بنك: ${check.bank?.nameAr ?? 'N/A'}' +
                // Show issuer only if receivable and present
                (check.type == CheckType.receivable &&
                        check.issuerName != null &&
                        check.issuerName!.isNotEmpty
                    ? '\nمصدر: ${check.issuerName}'
                    : '') +
                '\nاستحقاق: ${check.dueDate?.toIso8601String().split('T').first ?? 'N/A'}',
          ),
          isThreeLine: check.type == CheckType.receivable &&
              check.issuerName != null &&
              check.issuerName!.isNotEmpty,
          trailing: IconButton(
              icon: const Icon(Icons.delete_outline,
                  color: Colors.redAccent), // Changed icon
              tooltip: 'حذف الشيك',
              onPressed: () {
                // Find the original index in the provider's list to remove correctly
                final originalIndex =
                    widget.paymentProvider.checks.indexWhere((c) => c == check);
                if (originalIndex != -1) {
                  widget.paymentProvider.removeCheck(originalIndex);
                }
              }),
          dense: true, // Make list tile more compact
        ),
      );
    }));

    checkWidgets.add(SizedBox(height: Sizes.paddingAll_8));
    checkWidgets.add(
      Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Text(
            'المجموع: $relevantChecksTotal',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: Colors.green[800],
              fontSize: theme.textTheme.bodyLarge?.fontSize,
            ),
          ),
        ],
      ),
    );

    return checkWidgets;
  }

  Widget _buildCustomTextField({
    required TextEditingController controller,
    required String labelText,
    required String hintText,
    required IconData icon,
    bool readOnly = false,
    VoidCallback? onTap,
    TextInputType keyboardType = TextInputType.text,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      readOnly: readOnly,
      onTap: onTap,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        labelText: labelText,
        hintText: hintText,
        prefixIcon: Icon(icon, size: Sizes.iconSize_20),
        // Adjust icon size
        filled: true,
        fillColor: Colors.grey[100],
        // Lighter fill
        border: OutlineInputBorder(
          borderRadius:
              BorderRadius.circular(Sizes.radius_8), // Slightly smaller radius
          borderSide: BorderSide.none, // Remove border line
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(Sizes.radius_8),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(Sizes.radius_8),
          borderSide: BorderSide(
              color: Theme.of(context).primaryColor,
              width: 1.5), // Highlight focus
        ),
        contentPadding: EdgeInsets.symmetric(
            vertical: Sizes.paddingAll_12,
            horizontal: Sizes.paddingAll_16), // Adjust padding
      ),
      validator: validator,
      style: Theme.of(context).textTheme.bodyLarge, // Adjust text style
    );
  }

  Widget _buildBankDropdown() {
    return DropdownButtonFormField<BankModel>(
      decoration: InputDecoration(
        labelText: 'اختر البنك',
        prefixIcon: Icon(Icons.account_balance, size: Sizes.iconSize_20),
        filled: true,
        fillColor: Colors.grey[100],
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(Sizes.radius_8),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(Sizes.radius_8),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(Sizes.radius_8),
          borderSide:
              BorderSide(color: Theme.of(context).primaryColor, width: 1.5),
        ),
        contentPadding: EdgeInsets.symmetric(
            vertical: Sizes.paddingAll_12, horizontal: Sizes.paddingAll_16),
      ),
      items: banks.map((BankModel bank) {
        return DropdownMenuItem<BankModel>(
          value: bank,
          child:
              Text(bank.nameAr, style: Theme.of(context).textTheme.bodyLarge),
        );
      }).toList(),
      onChanged: (BankModel? bank) {
        setState(() {
          selectedBank = bank;
        });
      },
      value: selectedBank,
      validator: (value) {
        if (value == null) {
          return 'الرجاء اختيار البنك';
        }
        return null;
      },
      isExpanded: true,
      // Ensure dropdown takes full width
      dropdownColor: Colors.white, // Set dropdown background color
    );
  }
}

// Keep DateDropdowns import and usage as is, assuming it's defined elsewhere.
// Remove the ColumnSpacing extension if not used or defined elsewhere.
