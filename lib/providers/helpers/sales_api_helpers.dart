import 'package:mahaly/const/api_uris.dart';
import 'package:mahaly/models/product/product_model.dart';
import 'package:mahaly/services/offline_service.dart';
import 'package:mahaly/utils/api_client.dart';
import 'package:mahaly/utils/offline_feature_helper.dart';
import 'package:mahaly/utils/user_manager.dart';
import 'package:mahaly/widgets/sales/confirm_bottom_sheet/types/confirm_sheet_types.dart';
import 'package:easy_localization/easy_localization.dart';

/// Helper class for handling sales API operations.
///
/// This class encapsulates all API-related functionality for sales operations,
/// including both online and offline processing, order data building, and
/// connectivity-based decision making.
///
/// Features:
/// - Online/offline sale creation
/// - Order data building and formatting
/// - Product list formatting with attributes
/// - Connectivity-based operation routing
class SalesApiHelpers {
  final OfflineService _offlineService = OfflineService();

  /// Determines whether to create the sale online or offline.
  ///
  /// Uses connectivity status and feature flags to decide the processing mode:
  /// - If offline support is disabled, always tries online
  /// - If offline support is enabled, uses connectivity status
  ///
  /// Returns true if the sale should be created online, false for offline
  bool shouldCreateSaleOnline() {
    final isConnected = _offlineService.connectivityService.isConnected;
    if (!OfflineFeatureHelper.isModuleOfflineSupported('sales')) {
      return true;
    }
    return isConnected;
  }

  /// Creates a sale online via API call.
  ///
  /// Submits the order to the API and logs the operation for monitoring.
  ///
  /// [order] The order data to submit
  ///
  /// Throws an exception if the API call fails
  Future<void> createSaleOnline(Map<String, dynamic> order) async {
    await ApiClient.post(ApiUris.sales, order);
    OfflineFeatureHelper.logOfflineOperation(
        'sales', 'created_online', 'Sale created via API');
  }

  /// Creates a sale offline by queueing it for later sync.
  ///
  /// Adds the order to the offline queue for processing when connectivity
  /// is restored. Validates that offline support is enabled.
  ///
  /// [order] The order data to queue
  ///
  /// Throws an exception if offline support is disabled
  Future<void> createSaleOffline(Map<String, dynamic> order) async {
    if (!OfflineFeatureHelper.isModuleOfflineSupported('sales')) {
      throw Exception(OfflineFeatureHelper.getOfflineDisabledMessage(
          'createSale'.tr(),
          module: 'sales'));
    }

    await _offlineService.addToQueue(
      OperationType.create,
      'sales',
      order,
    );
    OfflineFeatureHelper.logOfflineOperation(
        'sales', 'queued_offline', 'Sale queued for sync');
  }

  /// Builds the complete order data structure for API submission.
  ///
  /// Creates a comprehensive order object including products, pricing,
  /// contact information, payment details, and metadata.
  ///
  /// [selectedProducts] Map of selected products with quantities
  /// [customPrices] Map of custom prices for products
  /// [netTotalPrice] Net total after discount
  /// [discountAmount] Applied discount amount
  /// [selectedContact] Selected contact for the sale
  /// [paymentDetails] Payment details from payment provider
  /// [noteText] Additional notes for the order
  /// [paymentState] The payment state for this order
  /// [selectedDate] Date for the sale
  /// [hasProducts] Whether the order includes products or is manual total only
  ///
  /// Returns a map containing all order data for API submission
  Map<String, dynamic> buildOrderData({
    required Map<ProductModel, num> selectedProducts,
    required Map<ProductModel, num> customPrices,
    required num netTotalPrice,
    required num discountAmount,
    required dynamic selectedContact,
    required Map<String, dynamic> paymentDetails,
    required String noteText,
    required PaymentState paymentState,
    required DateTime? selectedDate,
    required bool hasProducts,
  }) {
    final invoiceAttributes = UserManager.store?.invoiceAttributes ?? [];

    return {
      if (hasProducts)
        'products': buildProductsList(
          selectedProducts: selectedProducts,
          customPrices: customPrices,
          invoiceAttributes: invoiceAttributes,
        ),
      'totalPrice': netTotalPrice,
      'totalDiscount': discountAmount,
      'contact_id': selectedContact?.id,
      'name': selectedContact?.name,
      'paymentDetails': paymentDetails,
      'notes': noteText,
      'payment_status': paymentState.name,
      'date':
          selectedDate?.toIso8601String() ?? DateTime.now().toIso8601String(),
    };
  }

  /// Builds order data specifically for editing operations.
  ///
  /// Creates a simplified order object containing only the fields
  /// that can be modified during order editing (products, total, discount, notes).
  ///
  /// [selectedProducts] Map of selected products with quantities
  /// [customPrices] Map of custom prices for products
  /// [netTotalPrice] Net total after discount
  /// [discountAmount] Applied discount amount
  /// [hasProducts] Whether the order includes products or is manual total only
  /// [noteText] Additional notes for the order (can be added during editing)
  ///
  /// Returns a map containing editable order data
  Map<String, dynamic> buildEditOrderData({
    required Map<ProductModel, num> selectedProducts,
    required Map<ProductModel, num> customPrices,
    required num netTotalPrice,
    required num discountAmount,
    required bool hasProducts,
    String? noteText,
  }) {
    final invoiceAttributes = UserManager.store?.invoiceAttributes ?? [];
    final result = {
      if (hasProducts)
        'products': buildProductsList(
          selectedProducts: selectedProducts,
          customPrices: customPrices,
          invoiceAttributes: invoiceAttributes,
        ),
      'totalPrice': netTotalPrice,
      'totalDiscount': discountAmount,
    };
    
    // Include notes if provided (allows adding/updating notes during edit)
    if (noteText != null && noteText.isNotEmpty) {
      result['notes'] = noteText;
    }
    
    return result;
  }

  /// Builds the products list for API submission.
  ///
  /// Transforms the selected products into the format expected by the API,
  /// including product attributes and calculated pricing.
  ///
  /// [selectedProducts] Map of selected products with quantities
  /// [customPrices] Map of custom prices for products
  /// [invoiceAttributes] List of product attributes to include in names
  ///
  /// Returns a list of product objects formatted for API submission
  List<Map<String, dynamic>> buildProductsList({
    required Map<ProductModel, num> selectedProducts,
    required Map<ProductModel, num> customPrices,
    required List<dynamic> invoiceAttributes,
  }) {
    return selectedProducts.entries.map((entry) {
      String name =
          entry.key.name + _buildAttributesString(entry.key, invoiceAttributes);
      return {
        'productId': entry.key.id,
        'name': name,
        'quantity': entry.value,
        'price': customPrices[entry.key] ?? entry.key.salePrice,
        'costPrice': entry.key.costPrice,
      };
    }).toList();
  }

  /// Builds the attributes string for a product name.
  ///
  /// Concatenates product attribute values into a formatted string
  /// that gets appended to the product name for display and storage.
  ///
  /// [product] The product to build attributes for
  /// [invoiceAttributes] List of attributes to include
  ///
  /// Returns a formatted string containing attribute values
  String _buildAttributesString(
      ProductModel product, List<dynamic> invoiceAttributes) {
    return invoiceAttributes.map((attribute) {
      if (product.attributes[attribute.key] == null) return '';
      final value = product.attributes[attribute.key];
      return " /$value";
    }).join('  ');
  }

  /// Updates the cash amount based on the payment state.
  ///
  /// Returns the appropriate cash amount for common payment scenarios:
  /// - Fully paid: Returns required amount
  /// - Not paid: Returns 0
  /// - Other states: Returns null (no change)
  ///
  /// [paymentState] The payment state to configure for
  /// [requiredAmount] The total required amount for the sale
  ///
  /// Returns the cash amount to set, or null if no change needed
  String? calculateCashAmountForPaymentState(
      PaymentState paymentState, num requiredAmount) {
    switch (paymentState) {
      case PaymentState.fullyPaid:
        return requiredAmount.toString();
      case PaymentState.notPaid:
        return '0';
      default:
        return null;
    }
  }
}
