import 'package:flutter/material.dart';
import 'package:mahaly/const/router.dart';
import 'package:mahaly/controllers/contact_provider.dart';
import 'package:mahaly/models/contact_model.dart';
import 'package:mahaly/models/response/failed_response_model.dart';
import 'package:mahaly/screens/base_screen.dart';
import 'package:mahaly/screens/contact/detail/customer_detail_desktop_layout.dart';
import 'package:mahaly/screens/contact/detail/customer_detail_mobile_layout.dart';
import 'package:mahaly/utils/responsive/responsive_utils.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/utils/snack_bar.dart';
import 'package:mahaly/widgets/statement/statement_export_dialog.dart';
import 'package:provider/provider.dart';
import 'package:easy_localization/easy_localization.dart';

class CustomerDetailScreen extends StatefulWidget {
  final dynamic contactId;

  const CustomerDetailScreen({super.key, required this.contactId});

  @override
  State<CustomerDetailScreen> createState() => _CustomerDetailScreenState();
}

class _CustomerDetailScreenState extends State<CustomerDetailScreen> {
  late ContactProvider contactProvider;
  ContactModel? contact;
  bool isLoading = true;
  bool isGeneratingStatement = false;

  @override
  void initState() {
    super.initState();
    // Fetch data when initialized
    WidgetsBinding.instance.addPostFrameCallback((_) {
      contactProvider = Provider.of<ContactProvider>(context, listen: false);
      _fetchContactData();
    });
  }

  Future<void> _fetchContactData() async {
    setState(() => isLoading = true);

    final fetchedContact =
        await contactProvider.fetchContactDetails(context, widget.contactId);
    if (fetchedContact != null) {
      setState(() {
        contact = fetchedContact;
      });
    }

    // Fetch both orders and payments
    await Future.wait([
      contactProvider.getContactOrders(context, widget.contactId),
      contactProvider.getContactPayments(context, widget.contactId)
    ]);

    setState(() => isLoading = false);
  }

  // Edit contact details
  Future<void> _editContact() async {
    final result = await navigateTo(
      '/contact-form',
      extra: contact,
    );
    if (result == 'updated') {
      final newContact =
          await contactProvider.fetchContactDetails(context, contact!.id);
      if (newContact != null && mounted) {
        setState(() {
          contact = newContact;
        });
      }
    }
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

    return Stack(
      children: [
        BaseScreen(
          actions: [_buildActionsDropDown(colorScheme)],
          body: ResponsiveUtils.isLargeScreen(context)
              ? CustomerDetailDesktopLayout(
                  contact: contact!,
                  contactProvider: contactProvider,
                  onRefresh: _fetchContactData,
                  onEditContact: _editContact,
                  onGenerateStatement: _showStatementDateRangeDialog,
                  deletePayment: (payment) async {
                    try {
                      await contactProvider.deleteContactPayment(
                          contactId: contact!.id,
                          paymentId: payment.id,
                          paymentType: payment.type.code);
                      _fetchContactData();
                    } catch (e) {
                      if (e is FailedResponseModel) {
                        errorSnackBar(
                            context, e.message ?? "فشل الحذف"); // Added context
                      } else {
                        errorSnackBar(context,
                            'فشل في حذف الدفعة: ${e.toString()}'); // Added context
                      }
                    }
                  },
                )
              : CustomerDetailMobileLayout(
                  contact: contact!,
                  contactProvider: contactProvider,
                  onRefresh: _fetchContactData,
                  onEditContact: _editContact,
                  onGenerateStatement: _showStatementDateRangeDialog,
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
    return PopupMenuButton<String>(
      icon: const Icon(Icons.more_vert, color: Colors.white),
      onSelected: (value) async {
        switch (value) {
          case 'edit':
            _editContact();
            break;
          case 'statement':
            _showStatementDateRangeDialog();
            break;
        }
      },
      itemBuilder: (BuildContext context) => [
        PopupMenuItem<String>(
          value: 'edit',
          child: Text('edit'.tr()),
        ),
        PopupMenuItem<String>(
          value: 'statement',
          child: Text('accountStatement'.tr()),
        ),
      ],
    );
  }

  /// Shows date selection dialog and generates statement using the StatementExporter
  Future<void> _showStatementDateRangeDialog() async {
    if (contact == null) return;

    await StatementExporter.showExportDialog(
      context,
      contactId: contact!.id,
      contactName: contact!.name,
      isVendor: false,
    );
  }
}
