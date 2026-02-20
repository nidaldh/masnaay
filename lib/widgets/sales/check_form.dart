import 'package:flutter/material.dart';
import 'package:mahaly/providers/contact_payment_provider.dart';
import 'package:mahaly/providers/base_payment_provider.dart';
import 'package:mahaly/utils/api_client.dart';

import 'package:mahaly/utils/snack_bar.dart';
import 'package:mahaly/models/bank_model.dart';
import 'package:mahaly/models/check_model.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/widgets/sales/date_dropdowns.dart';

class CheckForm extends StatefulWidget {
  final BasePaymentProvider paymentProvider;
  final bool isPayable;

  const CheckForm({
    super.key,
    required this.paymentProvider,
    this.isPayable = false,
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

  List<BankModel> banks = [];

  @override
  void initState() {
    super.initState();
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
      setState(() {
        banks = fetchedBanks;
      });
    } catch (e) {
      // Handle error (show error message or log it)
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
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
            spacing: Sizes.paddingAll_16,
            children: [
              if (widget.paymentProvider.checks.isNotEmpty)
                ..._buildExistingChecks(theme, widget.paymentProvider),
              if (_isFormVisible) ...[
                Text(
                  'معلومات الشيك',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: theme.primaryColorDark,
                  ),
                ),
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
                _buildCustomTextField(
                  controller: checkAmountController,
                  labelText: '  قيمة الشيك',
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
                if (banks.isNotEmpty) _buildBankDropdown(),
                if (!widget.isPayable) ...[
                  _buildCustomTextField(
                    controller: issuerNameController,
                    labelText: 'الاسم',
                    hintText: 'اسم الجهة المصدرة للشيك',
                    icon: Icons.person,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'الرجاء إدخال اسم الجهة المصدرة';
                      }
                      return null;
                    },
                  ),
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

                      // If the current selected day is greater than the number of days
                      // in the newly selected month, reset day to null
                      if (selectedDay != null &&
                          selectedDay! >
                              DateDropdowns.daysInMonth(
                                  selectedYear, selectedMonth)) {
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
                              DateDropdowns.daysInMonth(
                                  selectedYear, selectedMonth)) {
                        selectedDay = null;
                      }
                      _updateDueDateController();
                    });
                  },
                ),
                ElevatedButton.icon(
                  onPressed: () {
                    if (_formKey.currentState!.validate()) {
                      addCheck(widget.paymentProvider);
                    }
                  },
                  icon: const Icon(Icons.add),
                  label: const Text('إضافة شيك'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: theme.colorScheme.secondary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(Sizes.radius_10),
                    ),
                    elevation: Sizes.elevation_3,
                  ),
                ),
              ] else ...[
                ElevatedButton.icon(
                  onPressed: () {
                    setState(() {
                      _isFormVisible = true;
                    });
                  },
                  icon: const Icon(Icons.add),
                  label: const Text('اضافة شيك جديد'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: theme.colorScheme.secondary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(Sizes.radius_10),
                    ),
                    elevation: Sizes.elevation_3,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  void _updateDueDateController() {
    if (selectedDay != null && selectedMonth != null && selectedYear != null) {
      dueDateController.text =
          DateTime(selectedYear!, selectedMonth!, selectedDay!)
              .toIso8601String()
              .split('T')
              .first;
    }
  }

  void addCheck(BasePaymentProvider paymentProvider) {
    // Use the new interface
    final checkNumber = checkNumberController.text.trim();
    final amount = double.tryParse(checkAmountController.text) ?? 0.0;
    final issuerName = issuerNameController.text.trim();
    final dueDate = dueDateController.text.isNotEmpty
        ? DateTime.parse(dueDateController.text)
        : null;

    if (checkNumber.isEmpty || amount <= 0 || selectedBank == null) {
      errorSnackBar('الرجاء إدخال تفاصيل الشيك بشكل صحيح');
      return;
    }
    paymentProvider.addCheck(
      CheckModel(
        checkNumber: checkNumber,
        amount: amount,
        bank: selectedBank,
        issuerName: issuerName,
        dueDate: dueDate,
      ),
    );
    checkNumberController.clear();
    checkAmountController.clear();
    issuerNameController.clear();
    dueDateController.clear();
    setState(() {
      selectedBank = null;
      _isFormVisible = false;
    });
  }

  List<Widget> _buildExistingChecks(
      ThemeData theme, BasePaymentProvider paymentProvider) {
    // Use the new interface
    return [
      ListView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: paymentProvider.checks.length,
        itemBuilder: (context, index) {
          final check = paymentProvider.checks[index];
          return Card(
            color: theme.cardColor,
            margin: EdgeInsets.symmetric(vertical: Sizes.paddingAll_8),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(Sizes.radius_10),
            ),
            elevation: Sizes.elevation_3,
            child: ListTile(
              leading: const Icon(Icons.edit_note),
              title: Text('رقم الشيك: ${check.checkNumber}'),
              subtitle: Text(
                widget.paymentProvider is ContactPaymentProvider
                    ? 'المبلغ: ${check.amount}\nالبنك: ${check.bank?.nameAr}\nتاريخ الاستحقاق: ${check.dueDate?.toIso8601String().split('T').first ?? 'N/A'}'
                    : 'المبلغ: ${check.amount}\nالبنك: ${check.bank?.nameAr}\nالمصدر: ${check.issuerName}\nتاريخ الاستحقاق: ${check.dueDate?.toIso8601String().split('T').first ?? 'N/A'}',
              ),
              isThreeLine: true,
              trailing: IconButton(
                icon: const Icon(Icons.delete, color: Colors.redAccent),
                onPressed: () => paymentProvider.removeCheck(index),
              ),
            ),
          );
        },
      ),
      Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Text(
            'مجموع الشيكات: ${paymentProvider.checksTotal}',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: Colors.green[800],
            ),
          ),
        ],
      ),
    ];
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
        prefixIcon: Icon(icon),
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(Sizes.radius_10),
        ),
      ),
      validator: validator,
    );
  }

  Widget _buildBankDropdown() {
    return DropdownButtonFormField<BankModel>(
      decoration: InputDecoration(
        labelText: 'اختر البنك',
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(Sizes.radius_10),
        ),
      ),
      items: banks.map((BankModel bank) {
        return DropdownMenuItem<BankModel>(
          value: bank,
          child: Text(bank.nameAr),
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
    );
  }
}
