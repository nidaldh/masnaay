import 'package:flutter/material.dart';
import 'package:mahaly/controllers/customer_provider.dart';
import 'package:mahaly/models/customer_model.dart';
import 'package:mahaly/providers/sales_provider.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/utils/snack_bar.dart';
import 'package:mahaly/widgets/customized_input_field.dart';
import 'package:provider/provider.dart';

class CustomerAutocomplete extends StatefulWidget {
  const CustomerAutocomplete({super.key});

  @override
  _CustomerAutocompleteState createState() => _CustomerAutocompleteState();
}

class _CustomerAutocompleteState extends State<CustomerAutocomplete> {
  late CustomerProvider customerProvider;
  late SalesProvider salesProvider;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    customerProvider = Provider.of<CustomerProvider>(context);
    salesProvider = Provider.of<SalesProvider>(context);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      color: theme.cardColor.withValues(alpha: 0.9),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Sizes.radius_10),
      ),
      elevation: Sizes.elevation_4,
      margin: EdgeInsets.zero,
      child: Padding(
        padding: EdgeInsets.all(Sizes.paddingAll_16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (salesProvider.selectedCustomer == null) ...[
              Row(
                children: [
                  Expanded(
                    child: Autocomplete<CustomerModel>(
                      optionsBuilder: (TextEditingValue textEditingValue) {
                        if (textEditingValue.text.isEmpty) {
                          return const Iterable<CustomerModel>.empty();
                        }
                        return customerProvider.customers.where((
                            CustomerModel customer,
                            ) {
                          return customer.name.toLowerCase().contains(
                            textEditingValue.text.toLowerCase(),
                          );
                        });
                      },
                      displayStringForOption:
                          (CustomerModel option) => option.name,
                      onSelected: (CustomerModel? customer) {
                        salesProvider.setSelectedCustomer(customer);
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
                          labelText: 'اسم الزبون',
                          decoration: InputDecoration(
                            hintText: 'أدخل اسم الزبون للبحث',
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
                    tooltip: 'إضافة زبون',
                    onPressed: () {
                      _showAddCustomerBottomSheet(context);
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
                  title: Text(salesProvider.selectedCustomer!.name),
                  subtitle: Text(
                    'رقم الهاتف: ${salesProvider.selectedCustomer!.phoneNumber}',
                  ),
                  trailing: IconButton(
                    icon: const Icon(Icons.cancel, color: Colors.redAccent),
                    onPressed: () {
                      salesProvider.setSelectedCustomer(null);
                    },
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  void _showAddCustomerBottomSheet(BuildContext context) {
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
                  'إضافة زبون جديد',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: Sizes.height_16),
                CustomizedInputField(
                  controller: nameController,
                  labelText: 'اسم الزبون',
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
                    _addNewCustomer(
                      context,
                      nameController.text,
                      phoneController.text,
                    );
                  },
                  icon: const Icon(Icons.check),
                  label: const Text('إضافة زبون'),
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

  void _addNewCustomer(BuildContext context, String name, String phone) async {
    if (name.trim().isEmpty) {
      errorSnackBar('الرجاء إدخال اسم الزبون');
      return;
    }
    if (phone.trim().isEmpty) {
      errorSnackBar('الرجاء إدخال رقم الهاتف');
      return;
    }

    final newCustomer = CustomerModel(
      name: name.trim(),
      phoneNumber: phone.trim(),
    );

    await customerProvider.addCustomer(newCustomer);

    salesProvider.setSelectedCustomer(customerProvider.latestCustomer);

    Navigator.pop(context);

    successSnackBar('تم إضافة الزبون ${newCustomer.name} بنجاح');
  }
}
