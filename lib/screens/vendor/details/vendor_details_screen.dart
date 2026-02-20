import 'package:flutter/material.dart';
import 'package:mahaly/models/contact_model.dart';
import 'package:mahaly/services/contact_api_service.dart';
import 'package:mahaly/utils/snack_bar.dart';
import 'package:mahaly/widgets/statement/statement_export_dialog.dart';
import 'package:provider/provider.dart';
import 'package:mahaly/const/router.dart';
import 'package:mahaly/models/vendor/purchase_model.dart';
import 'package:mahaly/models/vendor/payment_model.dart';
import 'package:mahaly/controllers/contact_provider.dart';
import 'package:mahaly/screens/base_screen.dart';
import 'package:mahaly/screens/vendor/details/vendor_detail_desktop_layout.dart';
import 'package:mahaly/screens/vendor/details/vendor_detail_mobile_layout.dart';
import 'package:mahaly/utils/responsive_utils.dart';
import 'package:easy_localization/easy_localization.dart';

class VendorDetailsScreen extends StatefulWidget {
  final dynamic vendorId;

  const VendorDetailsScreen({super.key, required this.vendorId});

  @override
  _VendorDetailsScreenState createState() => _VendorDetailsScreenState();
}

class _VendorDetailsScreenState extends State<VendorDetailsScreen> {
  late ContactProvider vendorProvider;
  ContactModel? vendor;
  bool isLoading = true;
  bool isGeneratingStatement = false;

  // For purchases table sorting
  int? _sortColumnIndex;
  bool _sortAscending = true;

  @override
  void initState() {
    super.initState();

    // Fetch data when initialized
    WidgetsBinding.instance.addPostFrameCallback((_) {
      vendorProvider = Provider.of<ContactProvider>(context, listen: false);
      _fetchVendorData();
    });
  }

  /// Fetch all vendor-related data in a single method
  Future<void> _fetchVendorData() async {
    if (mounted) setState(() => isLoading = true);

    try {
      // Fetch vendor, purchases, payments, and orders concurrently
      await Future.wait([
        vendorProvider.fetchVendorById(widget.vendorId),
        vendorProvider.fetchPurchases(widget.vendorId),
        vendorProvider.fetchVendorPayments(widget.vendorId),
        vendorProvider.getContactOrders(context, widget.vendorId),
        // Assuming getContactOrders is still relevant for vendors
      ]);

      // Update local state with the fetched vendor
      if (mounted) vendor = vendorProvider.selectedVendor;
    } catch (e) {
      // Handle errors
      if (mounted) {
        errorSnackBar(
          context,
          'vendor_load_failed'.tr(args: [e.toString()]),
        );
      }
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  @override
  void dispose() {
    vendorProvider.clearVendor(); // This now clears selectedVendor
    vendorProvider.clearPurchases(); // This now clears vendorPurchases
    super.dispose();
  }

  /// Shows date selection dialog and generates statement using the StatementExporter
  Future<void> _showStatementDateRangeDialog() async {
    if (vendor == null) return;

    await StatementExporter.showExportDialog(
      context,
      contactId: vendor!.id,
      contactName: vendor!.name,
      isVendor: false,
    );
  }

  /// Sort the purchases list based on the given columnIndex and direction.
  void _sortPurchases(int columnIndex, bool ascending) {
    setState(() {
      _sortColumnIndex = columnIndex;
      _sortAscending = ascending;
    });

    vendorProvider.vendorPurchases.sort((a, b) {
      int compareResult;
      switch (columnIndex) {
        case 0: // Sort by date
          compareResult = a.date.compareTo(b.date);
          break;
        case 1: // Sort by total
          compareResult = a.total.compareTo(b.total);
          break;
        default:
          compareResult = 0;
      }
      return ascending ? compareResult : -compareResult;
    });
  }

  /// Edit vendor details
  Future<void> _editVendor() async {
    if (vendor == null) return;

    final result = await navigateTo(
      '/vendor-form',
      extra: vendor,
    );

    if (result == true && mounted) {
      _fetchVendorData();
    }
  }

  /// Add a new purchase
  Future<void> _addPurchase() async {
    if (vendor == null) return;

    final result = await navigateTo('/purchase', extra: vendor);

    if (result == true && mounted) {
      _fetchVendorData();
    }
  }

  /// Add a payment to this vendor
  Future<void> _addPayment() async {
    if (vendor == null) return;

    final result = await navigateTo(
      '/add-payment',
      extra: {'contact': vendor},
    );

    if (result == true && mounted) {
      _fetchVendorData();
    }
  }

  /// View payments history for this vendor
  Future<void> _viewPayments() async {
    if (vendor == null) return;

    final result = await navigateTo(
      '/vendor/${vendor!.id}/payments',
    );

    if (result == true && mounted) {
      _fetchVendorData();
    }
  }

  /// View purchase details
  Future<void> _viewPurchaseDetails(PurchaseModel purchase) async {
    if (vendor == null) return;

    final result = await navigateTo(
      '/vendor/${vendor!.id}/purchase/${purchase.id}',
    );

    if (result == true && mounted) {
      _fetchVendorData();
    }
  }

  /// Delete a payment
  Future<void> _deletePayment(PaymentModel payment) async {
    if (vendor == null) return;

    try {
      await ContactApiService.deleteContactPayment(
        contactId: widget.vendorId,
        paymentId: payment.id,
        paymentType: payment.type,
      );
      await _fetchVendorData();
    } catch (e) {
      if (mounted) {
        errorSnackBar(
            context, 'payment_delete_failed'.tr(args: [e.toString()]));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    // Loading state
    if (isLoading) {
      return BaseScreen(
        title: 'loading_vendor'.tr(),
        body: Center(child: CircularProgressIndicator()),
      );
    }

    // Error state
    if (vendor == null) {
      return BaseScreen(
        title: 'error'.tr(),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text('vendor_load_failed'.tr(), style: textTheme.bodyLarge),
              SizedBox(height: 16),
              ElevatedButton(
                onPressed: _fetchVendorData,
                child: Text('retry'.tr(), style: textTheme.labelLarge),
              ),
            ],
          ),
        ),
      );
    }

    // Main content with responsive layout
    return Stack(
      children: [
        BaseScreen(
          title: 'vendor_details'.tr(namedArgs: {'name': vendor!.name}),
          actions: [
            _buildActionsDropDown(colorScheme),
          ],
          body: RefreshIndicator(
            onRefresh: _fetchVendorData,
            child: ResponsiveBuilder(
              mobileBuilder: (context) => VendorDetailMobileLayout(
                vendor: vendor!,
                vendorProvider: vendorProvider,
                purchases: vendorProvider.vendorPurchases,
                payments: vendorProvider.payments,
                isLoadingPayments: vendorProvider.isLoadingVendorPayments,
                onEditVendor: _editVendor,
                onAddPurchase: _addPurchase,
                onAddPayment: _addPayment,
                onViewPayments: _viewPayments,
                onViewPurchase: _viewPurchaseDetails,
                onDeletePayment: _deletePayment,
              ),
              desktopBuilder: (context) => VendorDetailDesktopLayout(
                vendor: vendor!,
                purchases: vendorProvider.vendorPurchases,
                payments: vendorProvider.payments,
                isLoadingPayments: vendorProvider.isLoadingVendorPayments,
                onGenerateStatement: _showStatementDateRangeDialog,
                vendorProvider: vendorProvider,
                onEditVendor: _editVendor,
                onAddPurchase: _addPurchase,
                onAddPayment: _addPayment,
                onViewPayments: _viewPayments,
                onViewPurchase: _viewPurchaseDetails,
                onDeletePayment: _deletePayment,
                sortColumnIndex: _sortColumnIndex,
                sortAscending: _sortAscending,
                onSort: _sortPurchases,
              ),
            ),
          ),
        ),
        // Overlay loading indicator when generating statement
        if (isGeneratingStatement)
          Container(
            color: Colors.black.withAlpha(50),
            child: Center(
              child: Card(
                elevation: 8,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Padding(
                  padding: EdgeInsets.all(20),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CircularProgressIndicator(),
                      SizedBox(height: 16),
                      Text(
                        'generating_statement'.tr(),
                        style: textTheme.bodyLarge
                            ?.copyWith(fontWeight: FontWeight.bold),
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

  /// Build the dropdown menu for actions in the AppBar
  Widget _buildActionsDropDown(ColorScheme colorScheme) {
    final textTheme = Theme.of(context).textTheme;
    return PopupMenuButton<String>(
      icon: const Icon(Icons.more_vert, color: Colors.white),
      onSelected: (value) async {
        switch (value) {
          case 'edit':
            await _editVendor();
            break;
          case 'add_purchase':
            await _addPurchase();
            break;
          case 'add_payment':
            await _addPayment();
            break;
          case 'view_payments':
            await _viewPayments();
            break;
        }
      },
      itemBuilder: (BuildContext context) => [
        PopupMenuItem<String>(
          value: 'edit',
          child: Row(
            children: [
              Icon(Icons.edit, color: colorScheme.primary),
              SizedBox(width: 8),
              Text('edit_vendor'.tr(), style: textTheme.bodyMedium),
            ],
          ),
        ),
        PopupMenuItem<String>(
          value: 'add_purchase',
          child: Row(
            children: [
              Icon(Icons.add_shopping_cart, color: colorScheme.primary),
              SizedBox(width: 8),
              Text('add_purchase'.tr(), style: textTheme.bodyMedium),
            ],
          ),
        ),
        PopupMenuItem<String>(
          value: 'add_payment',
          child: Row(
            children: [
              Icon(Icons.payment, color: colorScheme.primary),
              SizedBox(width: 8),
              Text('add_payment'.tr(), style: textTheme.bodyMedium),
            ],
          ),
        ),
        PopupMenuItem<String>(
          value: 'view_payments',
          child: Row(
            children: [
              Icon(Icons.list_alt, color: colorScheme.primary),
              SizedBox(width: 8),
              Text('view_payments'.tr(), style: textTheme.bodyMedium),
            ],
          ),
        ),
      ],
    );
  }
}
