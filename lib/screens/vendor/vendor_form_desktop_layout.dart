import 'package:flutter/material.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/widgets/customized_input_field.dart';
import 'package:mahaly/utils/responsive_utils.dart';
import 'package:mahaly/models/city_model.dart';
import 'package:mahaly/widgets/city_dropdown.dart';
import 'package:mahaly/widgets/balance_input.dart';

class VendorFormDesktopLayout extends StatelessWidget {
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

  const VendorFormDesktopLayout({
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
            child: Form(
              key: formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    isEdit ? 'تحديث بيانات المورد' : 'إضافة مورد جديد',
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
                      ),
                      Expanded(
                        child: CustomizedInputField(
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
                      ),
                    ],
                  ),
                  SizedBox(height: Sizes.height_20),
                  Text(
                    'المدينة',
                    style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: Sizes.textSize_16),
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
                        fontWeight: FontWeight.w600,
                        fontSize: Sizes.textSize_16),
                  ),
                  SizedBox(height: Sizes.height_8),
                  CustomizedInputField(
                    controller: addressController,
                    labelText: 'العنوان',
                    maxLines: 3,
                    errorText: addressError,
                  ),
                  SizedBox(height: Sizes.height_24),
                  if (!isEdit)
                    BalanceInput(
                      balanceController: balanceController,
                      isCredit: isCredit,
                      onCreditChanged: onCreditChanged,
                      balanceError: balanceError,
                      showLabel: true,
                    ),
                  SizedBox(height: Sizes.height_20),
                  Align(
                    alignment: Alignment.centerRight,
                    child: isLoading
                        ? const CircularProgressIndicator()
                        : ElevatedButton(
                            onPressed: onSubmit,
                            style: ElevatedButton.styleFrom(
                              padding: EdgeInsets.symmetric(
                                horizontal: Sizes.paddingHorizontal_8,
                                vertical: Sizes.vertical_10,
                              ),
                              minimumSize:
                                  Size(Sizes.width_200, Sizes.height_45),
                              backgroundColor:
                                  Theme.of(context).colorScheme.primary,
                            ),
                            child: Text(
                              isEdit ? 'تحديث' : 'إضافة',
                              style: TextStyle(
                                  fontSize: Sizes.textSize_16,
                                  color: Colors.white),
                            ),
                          ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
