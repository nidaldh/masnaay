import 'package:flutter/material.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/widgets/customized_input_field.dart';
import 'package:mahaly/utils/responsive_utils.dart';
import 'package:mahaly/models/city_model.dart';
import 'package:mahaly/widgets/city_dropdown.dart';
import 'package:mahaly/widgets/balance_input.dart';

class ContactFormDesktopLayout extends StatelessWidget {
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

  const ContactFormDesktopLayout({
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
    return Center(
      child: Card(
        elevation: 4,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(Sizes.radius_16),
        ),
        margin: EdgeInsets.symmetric(
            vertical: Sizes.height_40, horizontal: Sizes.width_60),
        child: Padding(
          padding: EdgeInsets.all(Sizes.paddingAll_24),
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: Sizes.width_600),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  isEditing ? 'تعديل جهة اتصال' : 'إضافة جهة اتصال',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: Sizes.textSize_20,
                  ),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: Sizes.height_24),
                ResponsiveRowColumn(
                  spacing: Sizes.width_20,
                  children: [
                    Expanded(
                      child: CustomizedInputField(
                        controller: nameController,
                        labelText: 'الاسم',
                        errorText: nameError.isEmpty ? null : nameError,
                      ),
                    ),
                    Expanded(
                      child: CustomizedInputField(
                        controller: phoneNumberController,
                        labelText: 'رقم الهاتف',
                        errorText:
                            phoneNumberError.isEmpty ? null : phoneNumberError,
                        keyboardType: TextInputType.phone,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: Sizes.height_20),
                Text(
                  'المدينة',
                  style: TextStyle(
                      fontWeight: FontWeight.w600, fontSize: Sizes.textSize_16),
                ),
                SizedBox(height: Sizes.height_8),
                CityDropdown(
                  selectedCity: selectedCity,
                  onChanged: onCityChanged,
                  errorText: cityError,
                ),
                SizedBox(height: Sizes.height_20),
                Text(
                  'العنوان',
                  style: TextStyle(
                      fontWeight: FontWeight.w600, fontSize: Sizes.textSize_16),
                ),
                SizedBox(height: Sizes.height_8),
                CustomizedInputField(
                  controller: addressController,
                  labelText: 'العنوان',
                  maxLines: 3,
                ),
                SizedBox(height: Sizes.height_24),
                if (!isEditing)
                  BalanceInput(
                    balanceController: initialBalanceController,
                    isCredit: isCredit,
                    onCreditChanged: onCreditChanged,
                    balanceError: balanceError,
                    showLabel: true,
                  ),
                SizedBox(height: Sizes.height_20),
                Align(
                  alignment: Alignment.centerRight,
                  child: ElevatedButton(
                    onPressed: onSubmit,
                    style: ElevatedButton.styleFrom(
                      padding: EdgeInsets.symmetric(
                        horizontal: Sizes.paddingHorizontal_8,
                        vertical: Sizes.vertical_10,
                      ),
                      minimumSize: Size(Sizes.width_200, Sizes.height_45),
                      backgroundColor: Theme.of(context).colorScheme.primary,
                    ),
                    child: Text(
                      isEditing ? 'تعديل' : 'إضافة',
                      style:
                          TextStyle(fontSize: Sizes.textSize_16, color: Colors.white),
                    ),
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
