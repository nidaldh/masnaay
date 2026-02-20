import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/widgets/customized_input_field.dart';
import 'package:mahaly/utils/responsive/responsive_utils.dart';
import 'package:mahaly/models/city_model.dart';
import 'package:mahaly/models/area_model.dart';
import 'package:mahaly/widgets/city_dropdown.dart';
import 'package:mahaly/widgets/area_dropdown.dart';
import 'package:mahaly/widgets/balance_input.dart';
import 'package:mahaly/models/contact_model.dart'; // Added for ContactType

class ContactFormDesktopLayout extends StatelessWidget {
  final TextEditingController nameController;
  final TextEditingController phoneNumberController;
  final TextEditingController addressController;
  final TextEditingController initialBalanceController;
  final String nameError;
  final String phoneNumberError;
  final String cityError;
  final String areaError;
  final String balanceError;
  final String contactTypeError; // Added
  final bool isCredit;
  final CityModel? selectedCity;
  final AreaModel? selectedArea;
  final bool isEditing;
  final ContactType? selectedContactType; // Added
  final List<ContactType> availableContactTypes; // Added
  final bool customersEnabled; // Added
  final bool vendorsEnabled; // Added
  final Function(CityModel?) onCityChanged;
  final Function(AreaModel?) onAreaChanged;
  final Function(bool?) onCreditChanged;
  final Function(ContactType?) onContactTypeChanged; // Added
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
    required this.areaError,
    required this.balanceError,
    required this.contactTypeError, // Added
    required this.isCredit,
    required this.selectedCity,
    required this.selectedArea,
    required this.isEditing,
    required this.selectedContactType, // Added
    required this.availableContactTypes, // Added
    required this.customersEnabled, // Added
    required this.vendorsEnabled, // Added
    required this.onCityChanged,
    required this.onAreaChanged,
    required this.onCreditChanged,
    required this.onContactTypeChanged, // Added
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
                  isEditing
                      ? (selectedContactType == ContactType.customer
                          ? 'editCustomer'.tr()
                          : 'editVendor'.tr())
                      : (selectedContactType == ContactType.customer
                          ? 'addCustomer'.tr()
                          : selectedContactType == ContactType.vendor
                              ? 'addVendor'.tr()
                              : 'addContact'.tr()),
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: Sizes.height_24),
                // Contact Type Dropdown - only show if both types are enabled
                if (customersEnabled && vendorsEnabled)
                  Padding(
                    padding: EdgeInsets.only(bottom: Sizes.height_20),
                    child: DropdownButtonFormField<ContactType>(
                      decoration: InputDecoration(
                        labelText: 'contactTypeLabel'.tr(),
                        errorText:
                            contactTypeError.isEmpty ? null : contactTypeError,
                        border: const OutlineInputBorder(),
                      ),
                      initialValue: selectedContactType,
                      items: availableContactTypes.map((ContactType type) {
                        return DropdownMenuItem<ContactType>(
                          value: type,
                          child: Text(type == ContactType.customer
                              ? 'customer'.tr()
                              : 'vendor'.tr()),
                        );
                      }).toList(),
                      onChanged: onContactTypeChanged,
                      validator: (value) =>
                          value == null ? 'selectContactType'.tr() : null,
                    ),
                  ),
                ResponsiveRowColumn(
                  spacing: Sizes.width_20,
                  children: [
                    Expanded(
                      child: CustomizedInputField(
                        controller: nameController,
                        labelText: 'name'.tr(),
                        errorText: nameError.isEmpty ? null : nameError,
                      ),
                    ),
                    Expanded(
                      child: CustomizedInputField(
                        controller: phoneNumberController,
                        labelText: 'phoneNumber'.tr(),
                        errorText:
                            phoneNumberError.isEmpty ? null : phoneNumberError,
                        keyboardType: TextInputType.phone,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: Sizes.height_20),
                Text(
                  'cityLabel'.tr(),
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                ),
                SizedBox(height: Sizes.height_8),
                CityDropdown(
                  selectedCity: selectedCity,
                  onChanged: onCityChanged,
                  errorText: cityError,
                ),
                // Show area dropdown if a city is selected
                if (selectedCity != null) ...[
                  SizedBox(height: Sizes.height_20),
                  AreaDropdown(
                    selectedArea: selectedArea,
                    onChanged: onAreaChanged,
                    errorText: areaError,
                    cityId: selectedCity?.id,
                    label: 'areaLabel'.tr(),
                  ),
                ],
                SizedBox(height: Sizes.height_20),
                Text(
                  'address'.tr(),
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                ),
                SizedBox(height: Sizes.height_8),
                CustomizedInputField(
                  controller: addressController,
                  labelText: 'address'.tr(),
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
                      isEditing ? 'edit'.tr() : 'add'.tr(),
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                            color: Colors.white,
                          ),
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
