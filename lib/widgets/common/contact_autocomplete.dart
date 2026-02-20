import 'package:flutter/material.dart';
import 'package:mahaly/controllers/contact_provider.dart';
import 'package:mahaly/models/contact_model.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/models/city_model.dart';
import 'package:mahaly/utils/snack_bar.dart';
import 'package:mahaly/widgets/city_dropdown.dart';
import 'package:mahaly/widgets/customized_input_field.dart';
import 'package:provider/provider.dart';

class ContactAutocomplete extends StatefulWidget {
  final Function(ContactModel?)? onContactSelected;
  final ContactType contactTypeToAdd;
  final ContactModel? selectedContact;
  final String labelText;
  final String hintText;

  const ContactAutocomplete({
    super.key,
    this.onContactSelected,
    required this.contactTypeToAdd,
    this.selectedContact,
    this.labelText = 'اسم جهة الاتصال',
    this.hintText = 'أدخل اسم جهة الاتصال للبحث',
  });

  @override
  _ContactAutocompleteState createState() => _ContactAutocompleteState();
}

class _ContactAutocompleteState extends State<ContactAutocomplete> {
  late ContactProvider contactProvider;

  // Removed SalesProvider dependency

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    contactProvider = Provider.of<ContactProvider>(context);
    // Removed SalesProvider initialization
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (widget.selectedContact == null) ...[
          // Use widget.selectedContact
          Row(
            children: [
              Expanded(
                child: Autocomplete<ContactModel>(
                  optionsBuilder: (TextEditingValue textEditingValue) {
                    if (textEditingValue.text.isEmpty) {
                      return const Iterable<ContactModel>.empty();
                    }
                    // Use widget.contactsToSearch
                    return contactProvider.contacts.where((
                      ContactModel contact,
                    ) {
                      return contact.name.toLowerCase().contains(
                            textEditingValue.text.toLowerCase(),
                          );
                    });
                  },
                  displayStringForOption: (ContactModel option) => option.name,
                  onSelected: (ContactModel? contact) {
                    // Directly call the callback
                    if (widget.onContactSelected != null) {
                      widget.onContactSelected!(contact);
                    }
                  },
                  fieldViewBuilder: (
                    BuildContext context,
                    TextEditingController fieldTextEditingController,
                    FocusNode fieldFocusNode,
                    VoidCallback onFieldSubmitted,
                  ) {
                    return CustomizedInputField(
                      controller: fieldTextEditingController,
                      focusNode: fieldFocusNode,
                      labelText: widget.labelText, // Use parameter
                      decoration: InputDecoration(
                        hintText: widget.hintText,
                        // Use parameter
                        prefixIcon: const Icon(Icons.person_search),
                        filled: true,
                        fillColor: Colors.white,
                        // Consider theme color
                        contentPadding: EdgeInsets.symmetric(
                          vertical: Sizes.paddingAll_12,
                          horizontal: Sizes.paddingAll_16,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(
                            Sizes.radius_10,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              IconButton(
                tooltip: 'إضافة جهة اتصال',
                onPressed: () {
                  _showAddContactBottomSheet(context);
                },
                icon: const Icon(Icons.person_add),
              ),
            ],
          ),
        ] else ...[
          Card(
            color: theme.cardColor, // Use theme color
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(Sizes.radius_10),
            ),
            elevation: Sizes.elevation_1,
            child: ListTile(
              leading: const Icon(Icons.person),
              title: Text(
                  widget.selectedContact!.name), // Use widget.selectedContact
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('رقم الهاتف: ${widget.selectedContact!.phone}'),
                  // Use widget.selectedContact
                  if (widget.selectedContact!.cityName != null &&
                      widget.selectedContact!.cityName!.isNotEmpty)
                    Text('المدينة: ${widget.selectedContact!.cityName}'),
                  // Use widget.selectedContact
                  if (widget.selectedContact!.address != null &&
                      widget.selectedContact!.address!.isNotEmpty)
                    Text('العنوان: ${widget.selectedContact!.address}'),
                  // Use widget.selectedContact
                ],
              ),
              trailing: IconButton(
                icon: const Icon(Icons.cancel, color: Colors.redAccent),
                onPressed: () {
                  // Directly call the callback with null
                  if (widget.onContactSelected != null) {
                    widget.onContactSelected!(null);
                  }
                },
              ),
            ),
          ),
        ],
      ],
    );
  }

  void _showAddContactBottomSheet(BuildContext context) {
    final TextEditingController nameController = TextEditingController();
    final TextEditingController phoneController = TextEditingController();
    final TextEditingController addressController =
        TextEditingController(); // New
    CityModel? selectedCity; // New state variable for the modal

    showModalBottomSheet(
      context: context,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(Sizes.radius_16),
        ),
      ),
      isScrollControlled: true,
      builder: (BuildContext context) {
        return StatefulBuilder(
          // Wrap with StatefulBuilder
          builder: (BuildContext context, StateSetter setModalState) {
            return SingleChildScrollView(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
              ),
              child: Padding(
                padding: EdgeInsets.all(Sizes.paddingAll_16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'إضافة جهة اتصال جديدة',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    SizedBox(height: Sizes.height_16),
                    CustomizedInputField(
                      controller: nameController,
                      labelText: 'اسم جهة الاتصال',
                      icon: Icons.person,
                    ),
                    SizedBox(height: Sizes.height_16),
                    CustomizedInputField(
                      controller: phoneController,
                      labelText: 'رقم الهاتف',
                      keyboardType: TextInputType.number,
                      icon: Icons.phone,
                    ),
                    SizedBox(height: Sizes.height_16),
                    CityDropdown(
                      selectedCity: selectedCity,
                      onChanged: (value) {
                        setModalState(() {
                          // Use setModalState to update the city
                          selectedCity = value;
                        });
                      },
                      label: 'اختر المدينة', // Optional label
                    ),
                    SizedBox(height: Sizes.height_16),
                    CustomizedInputField(
                      controller: addressController,
                      labelText: 'العنوان',
                      icon: Icons.location_on,
                    ),
                    SizedBox(height: Sizes.height_25),
                    ElevatedButton.icon(
                      onPressed: () {
                        _addNewContact(
                          context,
                          nameController.text,
                          phoneController.text,
                          selectedCity, // Pass the selected city
                          addressController.text, // Pass the address text
                        );
                      },
                      icon: const Icon(Icons.check),
                      label: const Text('إضافة جهة اتصال'),
                      style: ElevatedButton.styleFrom(
                        minimumSize: Size(double.infinity, Sizes.height_45),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(Sizes.radius_10),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _addNewContact(BuildContext context, String name, String phone,
      CityModel? city, String address) async {
    if (name.trim().isEmpty) {
      errorSnackBar(context, 'الرجاء إدخال اسم جهة الاتصال');
      return;
    }
    if (phone.trim().isEmpty) {
      errorSnackBar(context, 'الرجاء إدخال رقم الهاتف');
      return;
    }

    final newContact = ContactModel(
      name: name.trim(),
      phone: phone.trim(),
      cityId: city?.id,
      // Add city ID
      cityName: city?.name,
      // Add city name
      address: address.trim(),
      // Add address
      type: widget.contactTypeToAdd, // Use parameter
    );

    // Add contact using provider
    await contactProvider.addContact(newContact);

    // Call the callback with the newly added contact (fetched from provider)
    if (widget.onContactSelected != null &&
        contactProvider.latestContact != null) {
      widget.onContactSelected!(contactProvider.latestContact);
    }
    // Removed duplicated call and extra brace

    Navigator.pop(context);

    successSnackBar(context, 'تم إضافة جهة الاتصال ${newContact.name} بنجاح');
  }
}
