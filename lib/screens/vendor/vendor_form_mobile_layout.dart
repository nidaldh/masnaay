import 'package:flutter/material.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/widgets/customized_input_field.dart';
import 'package:mahaly/models/city_model.dart';
import 'package:mahaly/widgets/city_dropdown.dart';
import 'package:mahaly/widgets/balance_input.dart';

class VendorFormMobileLayout extends StatelessWidget {
  final TextEditingController nameController;
  final TextEditingController phoneController;
  final TextEditingController addressController;
  final TextEditingController balanceController;
  final bool isCredit;
  final bool isLoading;
  final bool isLoadingCities;
  final GlobalKey<FormState> formKey;
  final VoidCallback onSubmit;
  final CityModel? selectedCity;
  final String? nameError;
  final String? phoneError;
  final String? addressError;
  final String? balanceError;
  final String? cityError;
  final Function(CityModel?) onCityChanged;
  final Function(bool?) onCreditChanged;
  final bool isEdit;

  const VendorFormMobileLayout({
    super.key,
    required this.nameController,
    required this.phoneController,
    required this.addressController,
    required this.balanceController,
    required this.isCredit,
    required this.isLoading,
    required this.isLoadingCities,
    required this.formKey,
    required this.onSubmit,
    required this.selectedCity,
    this.nameError,
    this.phoneError,
    this.addressError,
    this.balanceError,
    this.cityError,
    required this.onCityChanged,
    required this.onCreditChanged,
    required this.isEdit,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: EdgeInsets.all(Sizes.paddingAll_16),
      child: Form(
        key: formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            CustomizedInputField(
              controller: nameController,
              labelText: 'اسم المورد',
              isRequired: true,
              errorText: nameError,
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'الرجاء إدخال اسم المورد';
                }
                return null;
              },
            ),
            SizedBox(height: Sizes.height_16),
            CustomizedInputField(
              controller: phoneController,
              labelText: 'رقم الهاتف',
              isRequired: true,
              keyboardType: TextInputType.phone,
              errorText: phoneError,
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'الرجاء إدخال رقم الهاتف';
                }
                return null;
              },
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
              errorText: addressError,
            ),
            SizedBox(height: Sizes.height_16),
            if (!isEdit)
              BalanceInput(
                balanceController: balanceController,
                isCredit: isCredit,
                onCreditChanged: onCreditChanged,
                balanceError: balanceError,
                showLabel: false,
              ),
            SizedBox(height: Sizes.height_20),
            isLoading
                ? const Center(child: CircularProgressIndicator())
                : ElevatedButton(
                    onPressed: onSubmit,
                    child: Text(isEdit ? 'تحديث' : 'إضافة'),
                  ),
          ],
        ),
      ),
    );
  }
}
