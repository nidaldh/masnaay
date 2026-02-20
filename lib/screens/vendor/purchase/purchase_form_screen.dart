import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:mahaly/const/router.dart';
import 'package:mahaly/models/vendor/purchase_model.dart';
import 'package:mahaly/screens/base_screen.dart';
import 'package:mahaly/utils/api_serice.dart';
import 'package:mahaly/utils/date_formatter.dart';
import 'package:mahaly/utils/snack_bar.dart';
import 'package:mahaly/widgets/customized_input_field.dart';

class PurchaseFormScreen extends StatefulWidget {
  final PurchaseModel? purchase;
  final dynamic vendorId;

  const PurchaseFormScreen({super.key, this.purchase, required this.vendorId});

  @override
  _PurchaseFormScreenState createState() => _PurchaseFormScreenState();
}

class _PurchaseFormScreenState extends State<PurchaseFormScreen> {
  final TextEditingController totalController = TextEditingController();
  final TextEditingController paidAmountController = TextEditingController();
  final TextEditingController notesController = TextEditingController();
  bool isFullyPaid = true;
  DateTime selectedDate = DateTime.now();
  final _formKey = GlobalKey<FormState>();
  Map<String, String> errorMessages = {};
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    if (widget.purchase != null) {
      totalController.text = widget.purchase!.total.toString();
      paidAmountController.text = widget.purchase!.unpaidAmount.toString();
      notesController.text = widget.purchase!.notes;
      // isFullyPaid = widget.purchase!.total == widget.purchase!.unpaidAmount;
      selectedDate = DateTime.parse(widget.purchase!.date);
    }
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime(2024),
      lastDate: DateTime.now(),
    );
    if (picked != null && picked != selectedDate) {
      setState(() {
        selectedDate = picked;
      });
    }
  }

  _changeIsLoding() {
    setState(() {
      isLoading = !isLoading;
    });
  }

  Future<void> _submitForm() async {
    _changeIsLoding();
    if (_formKey.currentState!.validate()) {
      final purchaseData = {
        'vendor_id': widget.vendorId,
        'total': totalController.text,
        'unpaid_amount': totalController.text,
        'notes': notesController.text,
        'date': dateFormatter.format(selectedDate),
      };

      try {
        await ApiService().postRequest(
          '/api/v1/vendor/${widget.vendorId}/purchase',
          purchaseData,
        );
        router.pop(true);
      } catch (e) {
        if (e is DioException) {
          errorSnackBar(e.message ?? 'حدث خطأ ما');
        }
      } finally {
        _changeIsLoding();
      }
    }
    _changeIsLoding();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return BaseScreen(
      title: 'إضافة عملية شراء',
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 20.0),
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: isLoading
                ? const Center(child: CircularProgressIndicator())
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CustomizedInputField(
                        controller: totalController,
                        labelText: 'المجموع',
                        isNumber: true,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'يرجى إدخال المجموع';
                          }
                          if (num.tryParse(value) == null) {
                            return 'يرجى إدخال رقم صالح';
                          }
                          return null;
                        },
                      ),
                      if (errorMessages.containsKey('total'))
                        Text(
                          errorMessages['total']!,
                          style: const TextStyle(color: Colors.red),
                        ),
                      const SizedBox(height: 16),
                      if (!isFullyPaid)
                        CustomizedInputField(
                          controller: paidAmountController,
                          labelText: 'المبلغ المدفوع',
                          isNumber: true,
                          errorText: errorMessages['paid_amount'],
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'يرجى إدخال المبلغ المدفوع';
                            }
                            if (num.tryParse(value) == null) {
                              return 'يرجى إدخال رقم صالح';
                            }
                            if (num.parse(value) >
                                num.parse(totalController.text)) {
                              return 'المبلغ المدفوع يجب أن يكون أقل من أو يساوي المجموع';
                            }
                            errorMessages.remove('paid_amount');
                            return null;
                          },
                        ),
                      const SizedBox(height: 16),
                      GestureDetector(
                        onTap: () => _selectDate(context),
                        child: AbsorbPointer(
                          child: CustomizedInputField(
                            controller: TextEditingController(
                              text:
                                  dateFormatter.format(selectedDate),
                            ),
                            labelText: 'التاريخ',
                            icon: Icon(Icons.calendar_today,
                                    color: theme.primaryColor)
                                .icon,
                          ),
                        ),
                      ),
                      if (errorMessages.containsKey('date'))
                        Text(
                          errorMessages['date']!,
                          style: const TextStyle(color: Colors.red),
                        ),
                      const SizedBox(height: 16),
                      CustomizedInputField(
                        controller: notesController,
                        labelText: 'ملاحظات',
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'يرجى إدخال ملاحظات';
                          }
                          return null;
                        },
                      ),
                      if (errorMessages.containsKey('notes'))
                        Text(
                          errorMessages['notes']!,
                          style: const TextStyle(color: Colors.red),
                        ),
                      const SizedBox(height: 30),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: _submitForm,
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            textStyle: const TextStyle(fontSize: 16),
                          ),
                          child: const Text('إضافة'),
                        ),
                      ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}
