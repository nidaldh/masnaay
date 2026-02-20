import 'package:flutter/material.dart';
import 'package:mahaly/const/router.dart';
import 'package:mahaly/controllers/contact_provider.dart';
import 'package:mahaly/models/contact_model.dart';
import 'package:mahaly/models/response/failed_response_model.dart';
import 'package:mahaly/screens/base_screen.dart';
import 'package:mahaly/widgets/customized_input_field.dart';
import 'package:provider/provider.dart';

class ContactFormScreen extends StatefulWidget {
  final ContactModel? contact;

  const ContactFormScreen({super.key, this.contact});

  @override
  State<ContactFormScreen> createState() => _ContactFormScreenState();
}

class _ContactFormScreenState extends State<ContactFormScreen> {
  late TextEditingController nameController;
  late TextEditingController phoneNumberController;
  String _nameError = '';
  String _phoneNumberError = '';

  @override
  void initState() {
    super.initState();
    nameController = TextEditingController(text: widget.contact?.name ?? '');
    phoneNumberController =
        TextEditingController(text: widget.contact?.phone ?? '');
  }

  @override
  void dispose() {
    nameController.dispose();
    phoneNumberController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BaseScreen(
      title: widget.contact == null ? 'إضافة جهة اتصال' : 'تعديل جهة اتصال',
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Consumer<ContactProvider>(
          builder: (context, provider, child) {
            if (provider.isLoading) {
              return const Center(child: CircularProgressIndicator());
            }
            return Column(
              children: [
                CustomizedInputField(
                  controller: nameController,
                  labelText: 'الاسم',
                  errorText: _nameError.isEmpty ? null : _nameError,
                ),
                const SizedBox(height: 20),
                CustomizedInputField(
                  controller: phoneNumberController,
                  labelText: 'رقم الهاتف',
                  errorText:
                      _phoneNumberError.isEmpty ? null : _phoneNumberError,
                ),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: () async {
                    FailedResponseModel? response;
                    if (widget.contact == null) {
                      final newContact = ContactModel(
                        name: nameController.text,
                        phone: phoneNumberController.text,
                      );
                      response = await provider.addContact(newContact);
                    } else {
                      final updatedContact = ContactModel(
                        id: widget.contact!.id,
                        name: nameController.text,
                        phone: phoneNumberController.text,
                      );
                      response = await provider.updateContact(updatedContact);
                    }
                    if (response != null) {
                      setState(() {
                        _nameError = response!.errors['name'] ?? '';
                        _phoneNumberError =
                            response.errors['phoneNumber'] ?? '';
                      });
                    } else {
                      router.pop('updated');
                    }
                  },
                  child: Text(widget.contact == null ? 'إضافة' : 'تعديل'),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
