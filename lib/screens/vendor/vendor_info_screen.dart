import 'package:flutter/material.dart';
import 'package:mahaly/models/contact_model.dart';
import 'package:provider/provider.dart';
import 'package:mahaly/const/router.dart';
import 'package:mahaly/models/vendor/purchase_model.dart';
import 'package:mahaly/models/vendor/vendor_payment_model.dart';
import 'package:mahaly/controllers/contact_provider.dart';
import 'package:mahaly/screens/base_screen.dart';
import 'package:mahaly/screens/vendor/vendor_detail_desktop_layout.dart';
import 'package:mahaly/screens/vendor/vendor_detail_mobile_layout.dart';
import 'package:mahaly/utils/responsive_utils.dart';
import 'package:mahaly/utils/vendor_statement_service.dart';
import 'package:mahaly/utils/api_client.dart';

class VendorInfoScreen extends StatefulWidget {
  final dynamic vendorId;

  const VendorInfoScreen({super.key, required this.vendorId});

  @override
  _VendorInfoScreenState createState() => _VendorInfoScreenState();
}

class _VendorInfoScreenState extends State<VendorInfoScreen> {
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
        vendorProvider.getContactOrders(widget
            .vendorId), // Assuming getContactOrders is still relevant for vendors
      ]);

      // Update local state with the fetched vendor
      if (mounted) vendor = vendorProvider.selectedVendor;
    } catch (e) {
      // Handle errors
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('فشل تحميل بيانات المورد: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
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

  /// Generate vendor statement
  Future<void> _generateVendorStatement() async {
    if (isGeneratingStatement || vendor == null) return;

    setState(() {
      isGeneratingStatement = true;
    });

    try {
      await VendorStatementService.generateAndShareStatement(vendor!.id);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('فشل في إنشاء كشف الحساب: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          isGeneratingStatement = false;
        });
      }
    }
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

    final result = await router.push(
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

    final result = await router.push(
      '/vendor/${vendor!.id}/purchase',
    );

    if (result == true && mounted) {
      _fetchVendorData();
    }
  }

  /// Add a payment to this vendor
  Future<void> _addPayment() async {
    if (vendor == null) return;

    final result = await router.push(
      '/add-contact-payment',
      extra: {'contact': vendor},
    );

    if (result == true && mounted) {
      _fetchVendorData();
    }
  }

  /// View payments history for this vendor
  Future<void> _viewPayments() async {
    if (vendor == null) return;

    final result = await router.push(
      '/vendor/${vendor!.id}/payments',
    );

    if (result == true && mounted) {
      _fetchVendorData();
    }
  }

  /// View purchase details
  Future<void> _viewPurchaseDetails(PurchaseModel purchase) async {
    if (vendor == null) return;

    final result = await router.push(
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
      await ApiClient.delete(
          '/api/v1/contacts/${vendor!.id}/payment/${payment.id}');
      // Refresh data after deletion
      if (mounted) {
        await vendorProvider.fetchVendorPayments(vendor!.id);
        await vendorProvider.fetchVendorById(vendor!.id);
        setState(() {}); // Refresh UI
      }
    } catch (e, s) {
      ApiClient.logError(e, s);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('فشل في حذف الدفعة: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    // Loading state
    if (isLoading) {
      return BaseScreen(
        title: 'جاري التحميل...',
        body: Center(child: CircularProgressIndicator()),
      );
    }

    // Error state
    if (vendor == null) {
      return BaseScreen(
        title: 'خطأ',
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text('فشل تحميل بيانات المورد.'),
              SizedBox(height: 16),
              ElevatedButton(
                onPressed: _fetchVendorData,
                child: Text('إعادة المحاولة'),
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
          title: 'تفاصيل ${vendor!.name}',
          actions: [
            _buildActionsDropDown(colorScheme),
          ],
          body: RefreshIndicator(
            onRefresh: _fetchVendorData,
            child: ResponsiveBuilder(
              mobileBuilder: (context) => VendorDetailMobileLayout(
                vendor: vendor!,
                vendorProvider: vendorProvider,
                purchases:
                    vendorProvider.vendorPurchases, // Use vendorPurchases
                payments: vendorProvider.payments,
                isLoadingPayments: vendorProvider
                    .isLoadingVendorPayments, // Use isLoadingVendorPayments
                onEditVendor: _editVendor,
                onAddPurchase: _addPurchase,
                onAddPayment: _addPayment,
                onViewPayments: _viewPayments,
                onViewPurchase: _viewPurchaseDetails,
                onDeletePayment: _deletePayment,
              ),
              desktopBuilder: (context) => VendorDetailDesktopLayout(
                vendor: vendor!,
                purchases:
                    vendorProvider.vendorPurchases, // Use vendorPurchases
                payments: vendorProvider.payments,
                isLoadingPayments: vendorProvider
                    .isLoadingVendorPayments, // Use isLoadingVendorPayments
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
            color: Colors.black.withOpacity(0.5),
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
                        'جاري إنشاء كشف الحساب...',
                        style: TextStyle(
                          fontSize: 16,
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

  /// Build the dropdown menu for actions in the AppBar
  Widget _buildActionsDropDown(ColorScheme colorScheme) {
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
          // case 'statement':
          //   await _generateVendorStatement();
          //   break;
        }
      },
      itemBuilder: (BuildContext context) => [
        PopupMenuItem<String>(
          value: 'edit',
          child: Row(
            children: [
              Icon(Icons.edit, color: colorScheme.primary),
              SizedBox(width: 8),
              const Text('تعديل المورد'),
            ],
          ),
        ),
        PopupMenuItem<String>(
          value: 'add_purchase',
          child: Row(
            children: [
              Icon(Icons.add_shopping_cart, color: colorScheme.primary),
              SizedBox(width: 8),
              const Text('إضافة مشتريات'),
            ],
          ),
        ),
        PopupMenuItem<String>(
          value: 'add_payment',
          child: Row(
            children: [
              Icon(Icons.payment, color: colorScheme.primary),
              SizedBox(width: 8),
              const Text('إضافة دفعة'),
            ],
          ),
        ),
        PopupMenuItem<String>(
          value: 'view_payments',
          child: Row(
            children: [
              Icon(Icons.list_alt, color: colorScheme.primary),
              SizedBox(width: 8),
              const Text('عرض الدفعات'),
            ],
          ),
        ),
        // PopupMenuItem<String>(
        //   value: 'statement',
        //   child: Row(
        //     children: [
        //       Icon(Icons.description, color: colorScheme.primary),
        //       SizedBox(width: 8),
        //       const Text('كشف حساب'),
        //     ],
        //   ),
        // ),
      ],
    );
  }
}
