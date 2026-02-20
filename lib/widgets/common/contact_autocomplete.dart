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
  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
        create: (context) => ContactProvider()..fetchContacts(),
        child: Consumer<ContactProvider>(
          builder: (context, contactProvider, child) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (widget.selectedContact == null) ...[
                  Row(
                    children: [
                      Expanded(
                        child: Autocomplete<ContactModel>(
                          optionsBuilder: (TextEditingValue textEditingValue) {
                            if (textEditingValue.text.isEmpty) {
                              return const Iterable<ContactModel>.empty();
                            }
                            return contactProvider.contacts.where((
                              ContactModel contact,
                            ) {
                              return contact.name.toLowerCase().contains(
                                    textEditingValue.text.toLowerCase(),
                                  );
                            });
                          },
                          displayStringForOption: (ContactModel option) =>
                              option.name,
                          onSelected: (ContactModel? contact) {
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
                              labelText: widget.labelText,
                              decoration: InputDecoration(
                                hintText: widget.hintText,
                                prefixIcon: const Icon(Icons.person_search),
                                filled: true,
                                fillColor: Colors.white,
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
                          _showAddContactBottomSheet(context, contactProvider);
                        },
                        icon: const Icon(Icons.person_add),
                      ),
                    ],
                  ),
                ] else ...[
                  Card(
                    color: Theme.of(context).cardColor,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(Sizes.radius_10),
                    ),
                    elevation: Sizes.elevation_1,
                    child: ListTile(
                      leading: const Icon(Icons.person),
                      title: Text(widget.selectedContact!.name),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('رقم الهاتف: ${widget.selectedContact!.phone}'),
                          if (widget.selectedContact!.cityName != null &&
                              widget.selectedContact!.cityName!.isNotEmpty)
                            Text(
                                'المدينة: ${widget.selectedContact!.cityName}'),
                          if (widget.selectedContact!.address != null &&
                              widget.selectedContact!.address!.isNotEmpty)
                            Text('العنوان: ${widget.selectedContact!.address}'),
                        ],
                      ),
                      trailing: IconButton(
                        icon: const Icon(Icons.cancel, color: Colors.redAccent),
                        onPressed: () {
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
          },
        ));
  }

  void _showAddContactBottomSheet(
      BuildContext context, ContactProvider contactProvider) {
    final TextEditingController nameController = TextEditingController();
    final TextEditingController phoneController = TextEditingController();
    final TextEditingController addressController = TextEditingController();
    CityModel? selectedCity;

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
                          selectedCity = value;
                        });
                      },
                      label: 'اختر المدينة',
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
                          selectedCity,
                          addressController.text,
                          contactProvider,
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
      CityModel? city, String address, ContactProvider contactProvider) async {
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
      cityName: city?.name,
      address: address.trim(),
      type: widget.contactTypeToAdd,
    );

    await contactProvider.addContact(newContact);

    if (widget.onContactSelected != null &&
        contactProvider.latestContact != null) {
      widget.onContactSelected!(contactProvider.latestContact);
    }

    Navigator.pop(context);

    successSnackBar(context, 'تم إضافة جهة الاتصال ${newContact.name} بنجاح');
  }
}
