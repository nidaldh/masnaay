import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mahaly/controllers/customer_controller.dart';
import 'package:mahaly/models/customer_model.dart';
import 'package:mahaly/models/response/failed_response_model.dart';
import 'package:mahaly/screens/base_screen.dart';
import 'package:mahaly/widgets/customized_input_field.dart';

class CustomerFormScreen extends StatelessWidget {
  final CustomerController customerController = Get.find<CustomerController>();
  final TextEditingController nameController = TextEditingController();
  final TextEditingController phoneNumberController = TextEditingController();
  final CustomerModel? customer;
  String _nameError = '';
  String _phoneNumberError = '';

  CustomerFormScreen({super.key, this.customer}) {
    if (customer != null) {
      nameController.text = customer!.name;
      phoneNumberController.text = customer!.phoneNumber;
    }
  }

  @override
  Widget build(BuildContext context) {
    return BaseScreen(
      title: customer == null ? 'إضافة عميل' : 'تعديل عميل',
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: GetBuilder<CustomerController>(
          id: 'loading',
          builder: (controller) {
            if (controller.isLoading) {
              return const Center(child: CircularProgressIndicator());
            }
            return Column(
              children: [
                GetBuilder<CustomerController>(
                  id: 'name_error',
                  builder: (_) => CustomizedInputField(
                    controller: nameController,
                    labelText: 'الاسم',
                    errorText: _nameError.isEmpty ? null : _nameError,
                  ),
                ),
                const SizedBox(height: 20),
                GetBuilder<CustomerController>(
                  id: 'phone_error',
                  builder: (_) => CustomizedInputField(
                    controller: phoneNumberController,
                    labelText: 'رقم الهاتف',
                    errorText:
                        _phoneNumberError.isEmpty ? null : _phoneNumberError,
                  ),
                ),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: () async {
                    FailedResponseModel? response;
                    if (customer == null) {
                      final newCustomer = CustomerModel(
                        id: '', // Firestore will generate the ID
                        name: nameController.text,
                        phoneNumber: phoneNumberController.text,
                      );
                      response =
                          await customerController.addCustomer(newCustomer);
                    } else {
                      final updatedCustomer = CustomerModel(
                        id: customer!.id,
                        name: nameController.text,
                        phoneNumber: phoneNumberController.text,
                      );
                      response = await customerController
                          .updateCustomer(updatedCustomer);
                    }
                    if (response != null) {
                      _nameError = response.errors['name'] ?? '';
                      _phoneNumberError = response.errors['phoneNumber'] ?? '';
                      customerController.update(['name_error', 'phone_error']);
                    } else {
                      Get.back(result: 'updated');
                    }
                  },
                  child: Text(customer == null ? 'إضافة' : 'تعديل'),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
