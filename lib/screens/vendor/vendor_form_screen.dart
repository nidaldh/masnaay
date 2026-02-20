import 'package:flutter/material.dart';
import 'package:mahaly/models/contact_model.dart';
import 'package:provider/provider.dart';
import 'package:mahaly/const/router.dart';
import 'package:mahaly/models/vendor/vendor_model.dart';
import 'package:mahaly/controllers/contact_provider.dart';
import 'package:mahaly/screens/base_screen.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/widgets/customized_input_field.dart';

class VendorFormScreen extends StatefulWidget {
  final ContactModel? vendor;

  const VendorFormScreen({super.key, this.vendor});

  @override
  _VendorFormScreenState createState() => _VendorFormScreenState();
}

class _VendorFormScreenState extends State<VendorFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    if (widget.vendor != null) {
      _nameController.text = widget.vendor!.name;
      _phoneController.text = widget.vendor!.phone;
    }
  }

  Future<void> _submitForm() async {
    if (_formKey.currentState!.validate()) {
      setState(() {
        isLoading = true;
      });

      final vendor = VendorModel(
        id: widget.vendor?.id,
        name: _nameController.text,
        phone: _phoneController.text,
      );

      try {
        final vendorProvider =
            Provider.of<ContactProvider>(context, listen: false);
        if (widget.vendor == null) {
          await vendorProvider.addVendor(vendor);
        } else {
          await vendorProvider.updateVendor(vendor);
        }
        router.pop(true);
      } catch (e) {
        // Handle error
      } finally {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return BaseScreen(
      title: widget.vendor == null ? 'إضافة مورد' : 'تحديث مورد',
      body: Padding(
        padding: EdgeInsets.all(Sizes.paddingAll_16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              CustomizedInputField(
                controller: _nameController,
                labelText: 'اسم المورد',
                isRequired: true,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'الرجاء إدخال اسم المورد';
                  }
                  return null;
                },
              ),
              SizedBox(height: Sizes.height_16),
              CustomizedInputField(
                controller: _phoneController,
                labelText: 'رقم الهاتف',
                isRequired: true,
                keyboardType: TextInputType.phone,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'الرجاء إدخال رقم الهاتف';
                  }
                  return null;
                },
              ),
              SizedBox(height: Sizes.height_20),
              isLoading
                  ? CircularProgressIndicator()
                  : ElevatedButton(
                      onPressed: _submitForm,
                      child: Text(widget.vendor == null ? 'إضافة' : 'تحديث'),
                    ),
            ],
          ),
        ),
      ),
    );
  }
}
