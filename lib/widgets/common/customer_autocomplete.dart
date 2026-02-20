import 'package:flutter/material.dart';
import 'package:mahaly/controllers/contact_provider.dart';
import 'package:mahaly/models/contact_model.dart';
import 'package:mahaly/providers/sales_provider.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/utils/snack_bar.dart';
import 'package:mahaly/widgets/customized_input_field.dart';
import 'package:provider/provider.dart';

class CustomerAutocomplete extends StatefulWidget {
  final Function(ContactModel?)? onContactSelected;

  const CustomerAutocomplete({
    super.key,
    this.onContactSelected,
  });

  @override
  _CustomerAutocompleteState createState() => _CustomerAutocompleteState();
}

class _CustomerAutocompleteState extends State<CustomerAutocomplete> {
  late ContactProvider contactProvider;
  late SalesProvider salesProvider;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    contactProvider = Provider.of<ContactProvider>(context);
    salesProvider = Provider.of<SalesProvider>(context);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (salesProvider.selectedContact == null) ...[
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
                  displayStringForOption: (ContactModel option) => option.name,
                  onSelected: (ContactModel? contact) {
                    salesProvider.setSelectedContact(contact);
                    // Call the callback if provided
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
                      labelText: 'اسم جهة الاتصال',
                      decoration: InputDecoration(
                        hintText: 'أدخل اسم جهة الاتصال للبحث',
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
                  _showAddContactBottomSheet(context);
                },
                icon: const Icon(Icons.person_add),
              ),
            ],
          ),
        ] else ...[
          Card(
            color: theme.cardColor,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(Sizes.radius_10),
            ),
            elevation: Sizes.elevation_1,
            child: ListTile(
              leading: const Icon(Icons.person),
              title: Text(salesProvider.selectedContact!.name),
              subtitle: Text(
                'رقم الهاتف: ${salesProvider.selectedContact!.phone}',
              ),
              trailing: IconButton(
                icon: const Icon(Icons.cancel, color: Colors.redAccent),
                onPressed: () {
                  salesProvider.setSelectedContact(null);
                  // Call the callback with null when contact is cleared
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

    showModalBottomSheet(
      context: context,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(Sizes.radius_16),
        ),
      ),
      isScrollControlled: true,
      builder: (BuildContext context) {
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
                SizedBox(height: Sizes.height_25),
                ElevatedButton.icon(
                  onPressed: () {
                    _addNewContact(
                      context,
                      nameController.text,
                      phoneController.text,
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
  }

  void _addNewContact(BuildContext context, String name, String phone) async {
    if (name.trim().isEmpty) {
      errorSnackBar('الرجاء إدخال اسم جهة الاتصال');
      return;
    }
    if (phone.trim().isEmpty) {
      errorSnackBar('الرجاء إدخال رقم الهاتف');
      return;
    }

    final newContact = ContactModel(
      name: name.trim(),
      phone: phone.trim(),
    );

    await contactProvider.addContact(newContact);

    salesProvider.setSelectedContact(contactProvider.latestContact);

    // Call the callback with the new contact
    if (widget.onContactSelected != null) {
      widget.onContactSelected!(contactProvider.latestContact);
    }

    Navigator.pop(context);

    successSnackBar('تم إضافة جهة الاتصال ${newContact.name} بنجاح');
  }
}
