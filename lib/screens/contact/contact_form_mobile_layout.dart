import 'package:flutter/material.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/widgets/customized_input_field.dart';
import 'package:mahaly/models/city_model.dart';
import 'package:mahaly/widgets/city_dropdown.dart';
import 'package:mahaly/widgets/balance_input.dart';
import 'package:mahaly/models/contact_model.dart'; // Added for ContactType

class ContactFormMobileLayout extends StatelessWidget {
  final TextEditingController nameController;
  final TextEditingController phoneNumberController;
  final TextEditingController addressController;
  final TextEditingController initialBalanceController;
  final String nameError;
  final String phoneNumberError;
  final String cityError;
  final String balanceError;
  final String contactTypeError; // Added
  final bool isCredit;
  final CityModel? selectedCity;
  final bool isEditing;
  final ContactType? selectedContactType; // Added
  final List<ContactType> availableContactTypes; // Added
  final Function(CityModel?) onCityChanged;
  final Function(bool?) onCreditChanged;
  final Function(ContactType?) onContactTypeChanged; // Added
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
    required this.contactTypeError, // Added
    required this.isCredit,
    required this.selectedCity,
    required this.isEditing,
    required this.selectedContactType, // Added
    required this.availableContactTypes, // Added
    required this.onCityChanged,
    required this.onCreditChanged,
    required this.onContactTypeChanged, // Added
    required this.onSubmit,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: EdgeInsets.all(Sizes.paddingAll_16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Contact Type Dropdown
          DropdownButtonFormField<ContactType>(
            decoration: InputDecoration(
              labelText: 'نوع جهة الاتصال',
              errorText: contactTypeError.isEmpty ? null : contactTypeError,
              border: const OutlineInputBorder(),
            ),
            value: selectedContactType,
            items: availableContactTypes.map((ContactType type) {
              return DropdownMenuItem<ContactType>(
                value: type,
                child: Text(type == ContactType.customer
                    ? 'عميل'
                    : 'مورد'), // Customize display name as needed
              );
            }).toList(),
            onChanged: onContactTypeChanged,
            validator: (value) =>
                value == null ? 'الرجاء اختيار نوع جهة الاتصال' : null,
          ),
          SizedBox(height: Sizes.height_16), // Always show SizedBox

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
