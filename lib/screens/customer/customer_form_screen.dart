import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:stocktaking/controllers/customer_controller.dart';
import 'package:stocktaking/models/customer_model.dart';
import 'package:stocktaking/screens/base_screen.dart';
import 'package:stocktaking/widgets/customized_input_field.dart';

class CustomerFormScreen extends StatelessWidget {
  final CustomerController customerController = Get.find<CustomerController>();
  final TextEditingController nameController = TextEditingController();
  final TextEditingController phoneNumberController = TextEditingController();
  final CustomerModel? customer;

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
        child: Column(
          children: [
            CustomizedInputField(
              controller: nameController,
              labelText: 'الاسم',
            ),
            const SizedBox(height: 20),
            CustomizedInputField(
              controller: phoneNumberController,
              labelText: 'رقم الهاتف',
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                if (customer == null) {
                  final newCustomer = CustomerModel(
                    id: '', // Firestore will generate the ID
                    name: nameController.text,
                    phoneNumber: phoneNumberController.text,
                    createdOn: DateTime.now(),
                  );
                  customerController.addCustomer(newCustomer);
                } else {
                  final updatedCustomer = CustomerModel(
                    id: customer!.id,
                    name: nameController.text,
                    phoneNumber: phoneNumberController.text,
                    createdOn: customer!.createdOn,
                  );
                  customerController.updateCustomer(updatedCustomer);
                }
                Get.back();
              },
              child: Text(customer == null ? 'إضافة' : 'تعديل'),
            ),
          ],
        ),
      ),
    );
  }
}
