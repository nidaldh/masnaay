import 'package:collection/collection.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:mahaly/controllers/contact_provider.dart';
import 'package:mahaly/models/order_model.dart';
import 'package:mahaly/models/product/product_model.dart';
import 'package:mahaly/providers/product_provider.dart';
import 'package:mahaly/providers/sales_provider.dart';
import 'package:mahaly/screens/base_screen.dart';
import 'package:mahaly/utils/responsive/responsive_layout.dart';
import 'package:mahaly/screens/sale/desktop_sale_layout.dart';
import 'package:mahaly/screens/sale/mobile_sale_layout.dart';
import 'package:mahaly/utils/user_manager.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:provider/provider.dart';

class SaleScreen extends StatefulWidget {
  final OrderModel? order;

  const SaleScreen({super.key, this.order});

  @override
  State<SaleScreen> createState() => _SaleScreenState();
}

class _SaleScreenState extends State<SaleScreen> {
  final TextEditingController searchController = TextEditingController();
  final invoiceAttributes = UserManager.getInvoiceAttributes();
  final MobileScannerController cameraController = MobileScannerController();
  late SalesProvider _salesProvider;
  bool _canEditOrder = true;
  String? _editError;

  @override
  void initState() {
    super.initState();
    _salesProvider = Provider.of<SalesProvider>(context, listen: false);

    // Add listener for barcode scanning
    searchController.addListener(_onSearchChanged);

    // Load payment methods safely after initial build
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _salesProvider.loadPaymentMethods();
    });

    // Check if order can be edited (has contact ID)
    if (widget.order != null) {
      _validateOrderForEditing();
    }

    context.read<ProductProvider>().products;
    if (context.read<ProductProvider>().products.isEmpty) {
      context
          .read<ProductProvider>()
          .fetchProducts(showLoading: false)
          .then((_) {
        // Initialize order data after products are loaded
        if (widget.order != null && _canEditOrder) {
          _initializeOrder();
        }
      });
    }
    if (widget.order != null && _canEditOrder) {
      _initializeOrder();
    }
  }

  void _onSearchChanged() {
    final text = searchController.text;
    if (text.isEmpty) return;

    // Find product by barcode
    final product = context.read<ProductProvider>().products.firstWhereOrNull(
          (p) => p.barcodes?.contains(text) ?? false,
        );

    if (product != null) {
      // Schedule the update to avoid "setState during build" error
      WidgetsBinding.instance.addPostFrameCallback((_) {
        // Double check if the text is still the same (optional but safe)
        if (searchController.text != text) return;

        _salesProvider.addProduct(product);
        searchController.clear();
      });
    }
  }

  void _validateOrderForEditing() {
    if (widget.order!.contactId == null || widget.order!.contactId == 0) {
      setState(() {
        _canEditOrder = false;
        _editError = "orderEditNoContactError".tr();
      });
    }
  }

  void _initializeOrder() {
    widget.order!.products?.forEach((orderProduct) {
      final product = context.read<ProductProvider>().products.firstWhere(
            (p) => p.id == orderProduct.productId,
            orElse: () => ProductModel(
              id: orderProduct.productId,
              name: orderProduct.name,
              salePrice: orderProduct.price,
              costPrice: orderProduct.costPrice,
              quantity: orderProduct.quantity,
            ),
          );

      _salesProvider.selectedProducts[product] = orderProduct.quantity;
      _salesProvider.customPrices[product] = orderProduct.price;
    });

    // Set discount amount
    _salesProvider.discountAmountController.text =
        widget.order!.totalDiscount?.toString() ?? '0';
    _salesProvider.selectedContact =
        context.read<ContactProvider>().contacts.firstWhereOrNull(
              (contact) => contact.id == widget.order!.contactId,
            );
    _salesProvider.totalController.text =
        (widget.order!.totalPrice + (widget.order!.totalDiscount ?? 0))
            .toString();
    _salesProvider.noteController.text = widget.order!.notes ?? '';
    _salesProvider.hasProducts = widget.order!.products?.isNotEmpty ?? false;
    _salesProvider.selectedDate = widget.order?.date ?? DateTime.now();
  }

  @override
  Widget build(BuildContext context) {
    // Show error message if order can't be edited
    if (widget.order != null && !_canEditOrder) {
      return BaseScreen(
        selectable: false,
        title: "editSale".tr(),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(32.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.error_outline,
                  size: 64,
                  color: Theme.of(context).colorScheme.error,
                ),
                const SizedBox(height: 16),
                Text(
                  _editError ?? "orderEditNoContactError".tr(),
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        color: Theme.of(context).colorScheme.error,
                      ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                Text(
                  "orderEditNoContactDescription".tr(),
                  style: Theme.of(context).textTheme.bodyLarge,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                ElevatedButton.icon(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.arrow_back),
                  label: Text("goBack".tr()),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return BaseScreen(
      selectable: false,
      title: widget.order != null ? "editSale".tr() : "addSale".tr(),
      actions: widget.order != null
          ? <Widget>[
              IconButton(
                icon: const Icon(
                  Icons.discount_outlined,
                  color: Colors.white,
                ),
                onPressed: () {
                  _salesProvider.toggleDiscountField();
                },
              ),
            ]
          : const <Widget>[],
      body: ResponsiveLayout(
        mobileBody: MobileSaleLayout(
          searchController: searchController,
          invoiceAttributes: invoiceAttributes,
          cameraController: cameraController,
          orderId: widget.order?.id,
        ),
        desktopBody: DesktopSaleLayout(
          searchController: searchController,
          invoiceAttributes: invoiceAttributes,
          cameraController: cameraController,
          orderId: widget.order?.id,
        ),
      ),
    );
  }

  @override
  void dispose() {
    searchController.removeListener(_onSearchChanged);
    searchController.dispose();
    cameraController.dispose();
    super.dispose();
  }
}
