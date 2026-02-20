import 'package:flutter/material.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/widgets/customized_input_field.dart';
import 'package:mahaly/models/city_model.dart';
import 'package:mahaly/widgets/city_dropdown.dart';
import 'package:mahaly/widgets/balance_input.dart';

class ContactFormMobileLayout extends StatelessWidget {
  final TextEditingController nameController;
  final TextEditingController phoneNumberController;
  final TextEditingController addressController;
  final TextEditingController initialBalanceController;
  final String nameError;
  final String phoneNumberError;
  final String cityError;
  final String balanceError;
  final bool isCredit;
  final CityModel? selectedCity;
  final bool isEditing;
  final Function(CityModel?) onCityChanged;
  final Function(bool?) onCreditChanged;
  final VoidCallback onSubmit;

  const ContactFormMobileLayout({
    super.key,
    required this.nameController,
    required this.phoneNumberController,
    required this.addressController,
    required this.initialBalanceController,
    required this.nameError,
    required this.phoneNumberError,
    required this.cityError,
    required this.balanceError,
    required this.isCredit,
    required this.selectedCity,
    required this.isEditing,
    required this.onCityChanged,
    required this.onCreditChanged,
    required this.onSubmit,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: EdgeInsets.all(Sizes.paddingAll_16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CustomizedInputField(
            controller: nameController,
            labelText: 'الاسم',
            errorText: nameError.isEmpty ? null : nameError,
          ),
          SizedBox(height: Sizes.height_16),
          CustomizedInputField(
            controller: phoneNumberController,
            labelText: 'رقم الهاتف',
            errorText: phoneNumberError.isEmpty ? null : phoneNumberError,
            keyboardType: TextInputType.phone,
          ),
          SizedBox(height: Sizes.height_16),
          CityDropdown(
            selectedCity: selectedCity,
            onChanged: onCityChanged,
            errorText: cityError,
          ),
          SizedBox(height: Sizes.height_16),
          CustomizedInputField(
            controller: addressController,
            labelText: 'العنوان',
            maxLines: 3,
          ),
          SizedBox(height: Sizes.height_16),
          if (!isEditing)
            BalanceInput(
              balanceController: initialBalanceController,
              isCredit: isCredit,
              onCreditChanged: onCreditChanged,
              balanceError: balanceError,
              showLabel: false,
            ),
          SizedBox(height: Sizes.height_20),
          ElevatedButton(
            onPressed: onSubmit,
            style: ElevatedButton.styleFrom(
              padding: EdgeInsets.symmetric(
                horizontal: Sizes.paddingHorizontal_8,
                vertical: Sizes.vertical_10,
              ),
              minimumSize: Size(double.infinity, Sizes.height_45),
            ),
            child: Text(
              isEditing ? 'تعديل' : 'إضافة',
              style: TextStyle(fontSize: Sizes.textSize_16),
            ),
          ),
        ],
      ),
    );
  }
}
