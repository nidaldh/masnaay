import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:mahaly/models/payment_method_model.dart';
import 'package:mahaly/services/payment_method_service.dart';
import 'package:mahaly/screens/base_screen.dart';
import 'package:mahaly/utils/responsive/responsive_layout.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/widgets/customized_input_field.dart';
import 'package:go_router/go_router.dart';

class PaymentMethodFormScreen extends StatefulWidget {
  final int? paymentMethodId;

  const PaymentMethodFormScreen({
    super.key,
    this.paymentMethodId,
  });

  @override
  State<PaymentMethodFormScreen> createState() =>
      _PaymentMethodFormScreenState();
}

class _PaymentMethodFormScreenState extends State<PaymentMethodFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  bool _requiresReference = false;
  bool _isActive = true;
  bool _isLoading = false;
  bool _isSaving = false;
  PaymentMethodModel? _existingMethod;

  @override
  void initState() {
    super.initState();
    if (widget.paymentMethodId != null) {
      _loadPaymentMethod();
    }
  }

  Future<void> _loadPaymentMethod() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final result =
          await PaymentMethodService.getById(widget.paymentMethodId!);
      if (result.data != null) {
        setState(() {
          _existingMethod = result.data!;
          _nameController.text = result.data!.name;
          _requiresReference = result.data!.requiresReference;
          _isActive = result.data!.isActive;
          _isLoading = false;
        });
      } else if (result.error != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(result.error!.message ?? 'Failed to load'),
            backgroundColor: Colors.red,
          ),
        );
        setState(() {
          _isLoading = false;
        });
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to load payment method'),
          backgroundColor: Colors.red,
        ),
      );
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _savePaymentMethod() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (_existingMethod?.isSystem == true) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('cannotUpdateSystemMethod'.tr()),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    setState(() {
      _isSaving = true;
    });

    try {
      final result = widget.paymentMethodId == null
          ? await PaymentMethodService.create(
              name: _nameController.text.trim(),
              requiresReference: _requiresReference,
              isActive: _isActive,
            )
          : await PaymentMethodService.update(
              widget.paymentMethodId!,
              name: _nameController.text.trim(),
              requiresReference: _requiresReference,
              isActive: _isActive,
            );

      if (result.data != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              widget.paymentMethodId == null
                  ? 'paymentMethodCreated'.tr()
                  : 'paymentMethodUpdated'.tr(),
            ),
            backgroundColor: Colors.green,
          ),
        );
        if (mounted) {
          context.pop(true); // Return true to indicate success
        }
      } else if (result.error != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(result.error!.message ?? 'Failed to save'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('An error occurred while saving'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      setState(() {
        _isSaving = false;
      });
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isEdit = widget.paymentMethodId != null;

    return BaseScreen(
      title: isEdit
          ? 'editPaymentMethod'.tr()
          : 'addPaymentMethod'.tr(),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : ResponsiveLayout(
              mobileBody: _buildForm(theme),
              desktopBody: Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: 600),
                  child: _buildForm(theme),
                ),
              ),
            ),
    );
  }

  Widget _buildForm(ThemeData theme) {
    return SingleChildScrollView(
      padding: EdgeInsets.all(Sizes.paddingAll_16),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Name field
            CustomizedInputField(
              controller: _nameController,
              labelText: 'paymentMethodName'.tr(),
              enabled: _existingMethod?.isSystem != true,
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'paymentMethodNameRequired'.tr();
                }
                return null;
              },
            ),
            SizedBox(height: Sizes.height_16),

            // Requires Reference checkbox
            CheckboxListTile(
              title: Text('requiresReference'.tr()),
              subtitle: Text('referenceRequiredDescription'.tr()),
              value: _requiresReference,
              onChanged: _existingMethod?.isSystem == true
                  ? null
                  : (value) {
                      setState(() {
                        _requiresReference = value ?? false;
                      });
                    },
            ),
            SizedBox(height: Sizes.height_8),

            // Is Active checkbox
            CheckboxListTile(
              title: Text('isActive'.tr()),
              subtitle: Text('isActiveDescription'.tr()),
              value: _isActive,
              onChanged: _existingMethod?.isSystem == true
                  ? null
                  : (value) {
                      setState(() {
                        _isActive = value ?? true;
                      });
                    },
            ),
            SizedBox(height: Sizes.height_24),

            // Save button
            ElevatedButton(
              onPressed: _isSaving ? null : _savePaymentMethod,
              style: ElevatedButton.styleFrom(
                padding: EdgeInsets.symmetric(vertical: Sizes.paddingAll_16),
              ),
              child: _isSaving
                  ? SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text('save'.tr()),
            ),
            SizedBox(height: Sizes.height_12),

            // Cancel button
            OutlinedButton(
              onPressed: () => context.pop(),
              style: OutlinedButton.styleFrom(
                padding: EdgeInsets.symmetric(vertical: Sizes.paddingAll_16),
              ),
              child: Text('cancel'.tr()),
            ),
          ],
        ),
      ),
    );
  }
}
