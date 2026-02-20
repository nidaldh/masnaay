import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:mahaly/const/app_paths.dart';
import 'package:mahaly/models/payment_method_model.dart';
import 'package:mahaly/services/payment_method_service.dart';
import 'package:mahaly/screens/base_screen.dart';
import 'package:mahaly/utils/responsive/responsive_layout.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/widgets/customized_input_field.dart';
import 'package:mahaly/const/router.dart';
import 'package:mahaly/screens/payment_methods/payment_methods_list_layout.dart';

class PaymentMethodsListScreen extends StatefulWidget {
  const PaymentMethodsListScreen({super.key});

  @override
  State<PaymentMethodsListScreen> createState() =>
      _PaymentMethodsListScreenState();
}

class _PaymentMethodsListScreenState extends State<PaymentMethodsListScreen> {
  List<PaymentMethodModel> _paymentMethods = [];
  List<PaymentMethodModel> _filteredMethods = [];
  bool _isLoading = false;
  String? _errorMessage;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _loadPaymentMethods();
  }

  Future<void> _loadPaymentMethods() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final result = await PaymentMethodService.getAvailablePaymentMethods(
        includeInactive: true,
      );
      if (result.data != null) {
        setState(() {
          _paymentMethods = result.data!;
          _filteredMethods = result.data!;
          _isLoading = false;
        });
      } else if (result.error != null) {
        setState(() {
          _errorMessage = result.error!.message;
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'Failed to load payment methods';
        _isLoading = false;
      });
    }
  }

  void _filterMethods(String query) {
    setState(() {
      _searchQuery = query;
      if (query.isEmpty) {
        _filteredMethods = _paymentMethods;
      } else {
        _filteredMethods = _paymentMethods
            .where((method) =>
                method.name.toLowerCase().contains(query.toLowerCase()))
            .toList();
      }
    });
  }

  Future<void> _deletePaymentMethod(PaymentMethodModel method) async {
    if (method.isSystem) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('cannotDeleteSystemMethod'.tr()),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('confirmDelete'.tr()),
        content: Text(
          'Are you sure you want to delete "${method.name}"?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text('cancel'.tr()),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: TextButton.styleFrom(
              foregroundColor: Colors.red,
            ),
            child: Text('delete'.tr()),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      final result = await PaymentMethodService.delete(method.id);
      if (result.data == true) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('paymentMethodDeleted'.tr()),
            backgroundColor: Colors.green,
          ),
        );
        _loadPaymentMethods();
      } else if (result.error != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(result.error!.message ?? 'Failed to delete'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _toggleActiveStatus(PaymentMethodModel method) async {
    if (method.isSystem) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('cannotUpdateSystemMethod'.tr()),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    final result = await PaymentMethodService.update(
      method.id,
      isActive: !method.isActive,
    );

    if (result.data != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('paymentMethodUpdated'.tr()),
          backgroundColor: Colors.green,
        ),
      );
      _loadPaymentMethods();
    } else if (result.error != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result.error!.message ?? 'Failed to update'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return BaseScreen(
      title: 'managePaymentMethods'.tr(),
      actions: [
        IconButton(
          icon: Icon(Icons.search, size: Sizes.iconSize_24),
          onPressed: () {
            showDialog(
              context: context,
              builder: (context) => AlertDialog(
                title: Text('search'.tr()),
                content: CustomizedInputField(
                  labelText: 'searchPaymentMethods'.tr(),
                  initialValue: _searchQuery,
                  onChanged: (value) => _filterMethods(value),
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: Text('close'.tr()),
                  ),
                ],
              ),
            );
          },
        ),
      ],
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _errorMessage != null
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.error_outline, size: 64, color: Colors.red),
                      SizedBox(height: Sizes.height_16),
                      Text(_errorMessage!),
                      SizedBox(height: Sizes.height_16),
                      ElevatedButton(
                        onPressed: _loadPaymentMethods,
                        child: Text('retry'.tr()),
                      ),
                    ],
                  ),
                )
              : ResponsiveLayout(
                  mobileBody: PaymentMethodsListLayout(
                    paymentMethods: _filteredMethods,
                    onEdit: (method) {
                      navigateTo(
                          '${AppPaths.paymentMethodForm}?id=${method.id}');
                    },
                    onDelete: _deletePaymentMethod,
                    onToggleActive: _toggleActiveStatus,
                    onRefresh: _loadPaymentMethods,
                  ),
                  desktopBody: PaymentMethodsListLayout(
                    paymentMethods: _filteredMethods,
                    onEdit: (method) {
                      navigateTo(
                          '${AppPaths.paymentMethodForm}?id=${method.id}');
                    },
                    onDelete: _deletePaymentMethod,
                    onToggleActive: _toggleActiveStatus,
                    onRefresh: _loadPaymentMethods,
                  ),
                ),
      floatingActionButtons: [
        FloatingActionButton(
          onPressed: () {
            navigateTo(AppPaths.paymentMethodForm);
          },
          tooltip: 'addPaymentMethod'.tr(),
          child: Icon(Icons.add, size: Sizes.iconSize_24),
        ),
      ],
    );
  }
}
