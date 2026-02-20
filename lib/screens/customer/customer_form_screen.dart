import 'package:flutter/material.dart';
import 'package:mahaly/const/router.dart';
import 'package:mahaly/controllers/customer_provider.dart';
import 'package:mahaly/models/customer_model.dart';
import 'package:mahaly/models/response/failed_response_model.dart';
import 'package:mahaly/screens/base_screen.dart';
import 'package:mahaly/widgets/customized_input_field.dart';
import 'package:provider/provider.dart';

class CustomerFormScreen extends StatefulWidget {
  final CustomerModel? customer;

  const CustomerFormScreen({super.key, this.customer});

  @override
  State<CustomerFormScreen> createState() => _CustomerFormScreenState();
}

class _CustomerFormScreenState extends State<CustomerFormScreen> {
  late TextEditingController nameController;
  late TextEditingController phoneNumberController;
  String _nameError = '';
  String _phoneNumberError = '';

  @override
  void initState() {
    super.initState();
    nameController = TextEditingController(text: widget.customer?.name ?? '');
    phoneNumberController = TextEditingController(text: widget.customer?.phoneNumber ?? '');
  }

  @override
  void dispose() {
    nameController.dispose();
    phoneNumberController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BaseScreen(
      title: widget.customer == null ? 'إضافة عميل' : 'تعديل عميل',
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Consumer<CustomerProvider>(
          builder: (context, provider, child) {
            if (provider.isLoading) {
              return const Center(child: CircularProgressIndicator());
            }
            return Column(
              children: [
                CustomizedInputField(
                  controller: nameController,
                  labelText: 'الاسم',
                  errorText: _nameError.isEmpty ? null : _nameError,
                ),
                const SizedBox(height: 20),
                CustomizedInputField(
                  controller: phoneNumberController,
                  labelText: 'رقم الهاتف',
                  errorText: _phoneNumberError.isEmpty ? null : _phoneNumberError,
                ),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: () async {
                    FailedResponseModel? response;
                    if (widget.customer == null) {
                      final newCustomer = CustomerModel(
                        name: nameController.text,
                        phoneNumber: phoneNumberController.text,
                      );
                      response = await provider.addCustomer(newCustomer);
                    } else {
                      final updatedCustomer = CustomerModel(
                        id: widget.customer!.id,
                        name: nameController.text,
                        phoneNumber: phoneNumberController.text,
                      );
                      response = await provider.updateCustomer(updatedCustomer);
                    }
                    if (response != null) {
                      setState(() {
                        _nameError = response!.errors['name'] ?? '';
                        _phoneNumberError = response.errors['phoneNumber'] ?? '';
                      });
                    } else {
                      router.pop('updated');
                    }
                  },
                  child: Text(widget.customer == null ? 'إضافة' : 'تعديل'),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}