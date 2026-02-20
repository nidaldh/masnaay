import 'package:flutter/material.dart';
import 'package:mahaly/const/router.dart';
import 'package:mahaly/controllers/contact_provider.dart';
import 'package:mahaly/models/contact_model.dart';
import 'package:mahaly/models/response/failed_response_model.dart';
import 'package:mahaly/screens/base_screen.dart';
import 'package:mahaly/screens/contact/customer_detail_desktop_layout.dart';
import 'package:mahaly/screens/contact/customer_detail_mobile_layout.dart';
import 'package:mahaly/utils/contact_statement_service.dart';
import 'package:mahaly/utils/responsive_utils.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/utils/snack_bar.dart';
import 'package:provider/provider.dart';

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
        await contactProvider.fetchContactDetails(widget.contactId);
    if (fetchedContact != null) {
      setState(() {
        contact = fetchedContact;
      });
    }

    // Fetch both orders and payments
    await Future.wait([
      contactProvider.getContactOrders(widget.contactId),
      contactProvider.getContactPayments(widget.contactId)
    ]);

    setState(() => isLoading = false);
  }

  // Generate customer statement
  Future<void> _generateContactStatement() async {
    if (isGeneratingStatement) return;

    setState(() {
      isGeneratingStatement = true;
    });

    try {
      await ContactStatementService.generateAndShareStatement(contact!.id);
    } catch (e) {
      if (mounted) {
        errorSnackBar('فشل في إنشاء كشف الحساب: ${e.toString()}');
      }
    } finally {
      if (mounted) {
        setState(() {
          isGeneratingStatement = false;
        });
      }
    }
  }

  // Edit contact details
  Future<void> _editContact() async {
    final result = await router.push(
      '/contact-form',
      extra: contact,
    );
    if (result == 'updated') {
      final newContact = await contactProvider.fetchContactDetails(contact!.id);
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
        title: 'تفاصيل جهة الاتصال',
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Stack(
      children: [
        BaseScreen(
          title: 'تفاصيل ${contact!.name}',
          actions: [
            _buildActionsDropDown(colorScheme),
          ],
          body: RefreshIndicator(
            onRefresh: _fetchContactData,
            child: ResponsiveBuilder(
              mobileBuilder: (context) => CustomerDetailMobileLayout(
                contact: contact!,
                contactProvider: contactProvider,
                onRefresh: _fetchContactData,
                onEditContact: _editContact,
                onGenerateStatement: _generateContactStatement,
              ),
              desktopBuilder: (context) => CustomerDetailDesktopLayout(
                contact: contact!,
                contactProvider: contactProvider,
                onRefresh: _fetchContactData,
                onEditContact: _editContact,
                onGenerateStatement: _generateContactStatement,
                deletePayment: (payment) async {
                  try {
                    await contactProvider.deleteContactPayment(
                        contactId: contact!.id,
                        paymentId: payment.id,
                        paymentType: payment.type.code);
                    _fetchContactData();
                  } catch (e) {
                    if (e is FailedResponseModel) {
                      errorSnackBar(e.message ?? "فشل الحذف");
                    } else {
                      errorSnackBar('فشل في حذف الدفعة: ${e.toString()}');
                    }
                  }
                },
              ),
            ),
          ),
        ),
        if (isGeneratingStatement)
          Container(
            color: Colors.black.withOpacity(0.5),
            child: Center(
              child: Card(
                elevation: Sizes.elevation_8,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(Sizes.radius_16),
                ),
                child: Padding(
                  padding: EdgeInsets.all(Sizes.paddingAll_20),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CircularProgressIndicator(),
                      SizedBox(height: Sizes.height_16),
                      Text(
                        'جاري إنشاء كشف الحساب...',
                        style: TextStyle(
                          fontSize: Sizes.textSize_16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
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
            await _editContact();
            break;
          case 'statement':
            await _generateContactStatement();
            break;
        }
      },
      itemBuilder: (BuildContext context) => [
        PopupMenuItem<String>(
          value: 'edit',
          child: Row(
            children: [
              Icon(Icons.edit, color: colorScheme.primary),
              SizedBox(width: Sizes.width_8),
              const Text('تعديل'),
            ],
          ),
        ),
        PopupMenuItem<String>(
          value: 'statement',
          child: Row(
            children: [
              Icon(Icons.description, color: colorScheme.primary),
              SizedBox(width: Sizes.width_8),
              const Text('كشف حساب'),
            ],
          ),
        ),
      ],
    );
  }
}
