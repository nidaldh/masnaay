import 'package:flutter/material.dart';
import 'package:mahaly/const/app_paths.dart';
import 'package:mahaly/const/router.dart';
import 'package:mahaly/controllers/contact_provider.dart';
import 'package:mahaly/models/contact_model.dart';
import 'package:mahaly/models/response/failed_response_model.dart';
import 'package:mahaly/models/vendor/payment_model.dart';
import 'package:mahaly/screens/base_screen.dart';
import 'package:mahaly/screens/contact/detail/layouts/contact_detail_mobile_layout.dart';
import 'package:mahaly/screens/contact/detail/layouts/contact_detail_desktop_layout.dart';
import 'package:mahaly/utils/responsive/responsive_utils.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/utils/snack_bar.dart';
import 'package:mahaly/widgets/statement/statement_export_dialog.dart';
import 'package:provider/provider.dart';
import 'package:easy_localization/easy_localization.dart';

/// Unified Contact Detail Screen for both customers and vendors
class ContactDetailScreen extends StatefulWidget {
  final dynamic contactId;

  const ContactDetailScreen({super.key, required this.contactId});

  @override
  State<ContactDetailScreen> createState() => _ContactDetailScreenState();
}

class _ContactDetailScreenState extends State<ContactDetailScreen> {
  late ContactProvider contactProvider;
  ContactModel? contact;
  bool isLoading = true;
  bool isGeneratingStatement = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      contactProvider = Provider.of<ContactProvider>(context, listen: false);
      _fetchContactData();
    });
  }

  Future<void> _fetchContactData() async {
    if (mounted) setState(() => isLoading = true);

    final fetchedContact =
        await contactProvider.fetchContactDetails(context, widget.contactId);
    if (fetchedContact != null && mounted) {
      setState(() {
        contact = fetchedContact;
      });
    }

    if (contact != null) {
      if (contact!.type == ContactType.customer) {
        await Future.wait([
          contactProvider.getContactOrders(context, widget.contactId),
          contactProvider.getContactPayments(context, widget.contactId),
        ]);
      } else {
        await Future.wait([
          contactProvider.fetchPurchases(widget.contactId),
          contactProvider.fetchVendorPayments(widget.contactId),
          // Keep orders for merged transactions where needed
          contactProvider.getContactOrders(context, widget.contactId),
        ]);
      }
    }

    if (mounted) setState(() => isLoading = false);
  }

  // Edit contact details
  Future<void> _editContact() async {
    if (contact == null) return;
    final path = contact!.type == ContactType.customer
        ? '/contact-form'
        : '/vendor-form';
    final result = await navigateTo(path, extra: contact);
    if (result == 'updated' || result == true) {
      await _fetchContactData();
    }
  }

  // Vendor-specific actions
  Future<void> _addPurchase() async {
    if (contact == null) return;
    final result = await navigateTo('/purchase', extra: contact);
    if (result == true && mounted) {
      _fetchContactData();
    }
  }

  Future<void> _addSale() async {
    if (contact == null) return;
    final result = await navigateTo(AppPaths.sales);
    if (result == true && mounted) {
      _fetchContactData();
    }
  }

  Future<void> _addPayment() async {
    if (contact == null) return;
    final result = await navigateTo(
      '/add-payment',
      extra: {'contact': contact},
    );
    if (result == true && mounted) {
      _fetchContactData();
    }
  }

  Future<void> _deletePayment(PaymentModel payment) async {
    if (contact == null) return;
    try {
      await contactProvider.deleteContactPayment(
        contactId: contact!.id,
        paymentId: payment.id,
        paymentType: payment.type.code,
      );
      await _fetchContactData();
    } catch (e) {
      if (e is FailedResponseModel) {
        if (mounted) errorSnackBar(context, e.message ?? 'deleteFailed'.tr());
      } else {
        if (mounted) {
          errorSnackBar(context, 'deleteFailed'.tr(args: [e.toString()]));
        }
      }
    }
  }

  // Delete contact
  Future<void> _deleteContact() async {
    if (contact == null) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) => AlertDialog(
        title: Text('deleteContact'.tr()),
        content: Text(
          'deleteContactConfirmation'.tr(args: [contact!.name]),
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

    if (confirmed == true && mounted) {
      try {
        final fail = await contactProvider.deleteContact(context, contact!.id);
        if (fail == null) {
          if (mounted) {
            Navigator.of(context).pop(); // Return to previous screen
          }
        } else {
          errorSnackBar(context, fail.message ?? 'deleteFailed'.tr());
        }
      } catch (e) {
        if (mounted) {
          if (e is FailedResponseModel) {
            errorSnackBar(context, e.message ?? 'deleteFailed'.tr());
          } else {
            errorSnackBar(context, 'deleteFailed'.tr(args: [e.toString()]));
          }
        }
      }
    }
  }

  Future<void> _showStatementDateRangeDialog() async {
    if (contact == null) return;
    await StatementExporter.showExportDialog(
      context,
      contactId: contact!.id,
      contactName: contact!.name,
      isVendor: contact!.type == ContactType.vendor,
    );
  }

  @override
  Widget build(BuildContext context) {
    contactProvider = Provider.of<ContactProvider>(context);
    final colorScheme = Theme.of(context).colorScheme;

    if (isLoading || contact == null) {
      return BaseScreen(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final isDesktop = ResponsiveUtils.isLargeScreen(context);

    return Stack(
      children: [
        BaseScreen(
          actions: [_buildActionsDropDown(colorScheme)],
          body: isDesktop
              ? ContactDetailDesktopLayout(
                  contact: contact!,
                  contactProvider: contactProvider,
                  onEditContact: _editContact,
                  onGenerateStatement: _showStatementDateRangeDialog,
                  onDeletePayment: (payment) async {
                    try {
                      await contactProvider.deleteContactPayment(
                          contactId: contact!.id,
                          paymentId: payment.id,
                          paymentType: payment.type.code);
                      _fetchContactData();
                    } catch (e) {
                      if (e is FailedResponseModel) {
                        errorSnackBar(
                            context, e.message ?? 'deleteFailed'.tr());
                      } else {
                        errorSnackBar(
                            context, 'deleteFailed'.tr(args: [e.toString()]));
                      }
                    }
                  },
                )
              : ContactDetailMobileLayout(
                  contact: contact!,
                  contactProvider: contactProvider,
                  onRefresh: _fetchContactData,
                  onEditContact: _editContact,
                  onAddPurchase: _addPurchase,
                  onAddPayment: _addPayment,
                  onAddCustomerOrder: () async {
                    await navigateTo('/order-form', extra: contact);
                  },
                  onDeletePayment: _deletePayment,
                ),
        ),
        if (isGeneratingStatement)
          Container(
            color: Colors.black.withAlpha(50),
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: Sizes.height_16),
                  Text(
                    'generating_statement'.tr(),
                    style: TextStyle(color: Colors.white),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildActionsDropDown(ColorScheme colorScheme) {
    final isCustomer = contact?.type == ContactType.customer;
    return PopupMenuButton<String>(
      icon: const Icon(Icons.more_vert, color: Colors.white),
      onSelected: (value) async {
        switch (value) {
          case 'edit':
            await _editContact();
            break;
          case 'statement':
            await _showStatementDateRangeDialog();
            break;
          case 'add_sale':
            await _addSale();
            break;
          case 'add_purchase':
            await _addPurchase();
            break;
          case 'add_payment':
            await _addPayment();
            break;
          case 'refresh':
            await _fetchContactData();
            break;
          case 'delete':
            await _deleteContact();
            break;
        }
      },
      itemBuilder: (BuildContext context) => [
        PopupMenuItem<String>(
          value: 'edit',
          child: Text('edit'.tr()),
        ),
        if (isCustomer)
          PopupMenuItem<String>(
            value: 'statement',
            child: Text('accountStatement'.tr()),
          ),
        PopupMenuItem<String>(
          value: 'add_sale',
          child: Text('addSale'.tr()),
        ),
        PopupMenuItem<String>(
          value: 'add_purchase',
          child: Text('addPurchase'.tr()),
        ),
        PopupMenuItem<String>(
          value: 'add_payment',
          child: Text('addPayment'.tr()),
        ),
        PopupMenuItem<String>(
          value: 'refresh',
          child: Text('refresh'.tr()),
        ),
        PopupMenuItem<String>(
          value: 'delete',
          child: Row(
            children: [
              Icon(Icons.delete, color: Colors.red),
              SizedBox(width: 8),
              Text(
                'delete'.tr(),
                style: TextStyle(color: Colors.red),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
