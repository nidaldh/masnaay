import 'package:flutter/material.dart';
import 'package:mahaly/const/router.dart';
import 'package:mahaly/models/vendor/purchase_model.dart';
import 'package:mahaly/providers/purchase_provider.dart';
import 'package:mahaly/screens/base_screen.dart';
import 'package:mahaly/utils/date_formatter.dart';
import 'package:mahaly/utils/responsive_utils.dart'; // Import ResponsiveBuilder
import 'package:mahaly/widgets/customized_input_field.dart';
import 'package:provider/provider.dart';
import 'package:mahaly/screens/vendor/purchase/ui/purchase_form_desktop_layout.dart';
import 'package:mahaly/screens/vendor/purchase/ui/purchase_form_mobile_layout.dart';

class PurchaseFormScreen extends StatefulWidget {
  final PurchaseModel? purchase;
  final dynamic vendorId;

  const PurchaseFormScreen({super.key, this.purchase, required this.vendorId});

  @override
  _PurchaseFormScreenState createState() => _PurchaseFormScreenState();
}

class _PurchaseFormScreenState extends State<PurchaseFormScreen> {
  final TextEditingController totalController = TextEditingController();
  final TextEditingController notesController = TextEditingController();
  DateTime selectedDate = DateTime.now();
  final _formKey = GlobalKey<FormState>();
  Map<String, String> errorMessages = {};
  bool isLoading = false;
  final TextEditingController searchController = TextEditingController();
  final purchaseProvider = PurchaseProvider();

  @override
  void initState() {
    super.initState();
    if (widget.purchase != null) {
      totalController.text = widget.purchase!.total.toString();
      notesController.text = widget.purchase?.notes ?? '';
      selectedDate = DateTime.parse(widget.purchase!.date);
      if (widget.purchase!.products.isNotEmpty) {
        for (var product in widget.purchase!.products) {
          purchaseProvider.addProduct(product);
          purchaseProvider.customPrices[product] = product.price;
          purchaseProvider.selectedProducts[product] = product.quantity;
        }
        purchaseProvider.toggleHasProducts(true);
      } else {
        purchaseProvider.toggleHasProducts(false);
      }
    }
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showAppDatePicker(
      context,
      initDate: selectedDate,
    );
    if (picked != null && picked != selectedDate) {
      setState(() {
        selectedDate = picked;
      });
    }
  }

  _changeIsLoding() {
    setState(() {
      isLoading = !isLoading;
    });
  }

  Future<void> _submitForm() async {
    _changeIsLoding();
    if (_formKey.currentState!.validate()) {
      final success = await purchaseProvider.submitPurchase(
        widget.vendorId,
        notesController.text,
        dateFormatter.format(selectedDate),
        num.tryParse(totalController.text) ?? 0,
        purchaseId: widget.purchase?.id,
      );
      if (success == true) {
        router.pop(true);
      }
    }
    _changeIsLoding();
  }

  // Removed _buildDateSelector - moved to layout files
  // Removed _buildTotalSection - moved to layout files

  @override
  Widget build(BuildContext context) {
    final bool isEditing = widget.purchase != null;
    return ChangeNotifierProvider.value(
      value: purchaseProvider,
      child: BaseScreen(
        paddingTop: false,
        title:
            widget.purchase == null ? 'إضافة عملية شراء' : 'تعديل عملية شراء',
        actions: [
          IconButton(
            icon: const Icon(Icons.save),
            onPressed: isLoading ? null : _submitForm,
          ),
        ],
        body: Consumer<PurchaseProvider>(
          builder: (context, provider, _) {
            if (provider.isLoading) {
              return const Center(child: CircularProgressIndicator());
            }

            // Use ResponsiveBuilder to switch between layouts
            return ResponsiveBuilder(
              mobileBuilder: (context) => PurchaseFormMobileLayout(
                formKey: _formKey,
                provider: provider,
                totalController: totalController,
                notesController: notesController,
                searchController: searchController,
                selectedDate: selectedDate,
                onDateChanged: (newDate) => setState(() {
                  selectedDate = newDate;
                }),
                isEditing: isEditing,
                onSubmit: _submitForm,
              ),
              desktopBuilder: (context) => PurchaseFormDesktopLayout(
                formKey: _formKey,
                provider: provider,
                totalController: totalController,
                notesController: notesController,
                searchController: searchController,
                selectedDate: selectedDate,
                onDateChanged: (newDate) => setState(() {
                  selectedDate = newDate;
                }),
                isEditing: isEditing,
                onSubmit: _submitForm,
              ),
            );
          },
        ),
        floatingActionButtons: [
          // Keep FAB logic here for now, controlled by BaseScreen
          if (purchaseProvider.hasProducts && !isEditing)
            FloatingActionButton(
              onPressed: isLoading ? null : _showAddProductDialog,
              tooltip: 'إضافة منتج جديد',
              child: const Icon(Icons.add),
            ),
        ],
      ),
    );
  }

  // Keep _showAddProductDialog in the main screen state
  Future<void> _showAddProductDialog() async {
    final nameController = TextEditingController();
    final formKey = GlobalKey<FormState>();

    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('إضافة منتج جديد'),
        content: Form(
          key: formKey,
          child: CustomizedInputField(
            controller: nameController,
            labelText: 'اسم المنتج',
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'يرجى إدخال اسم المنتج';
              }
              return null;
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('إلغاء'),
          ),
          TextButton(
            onPressed: () {
              if (formKey.currentState!.validate()) {
                final newProduct = PurchaseProductModel(
                  productName: nameController.text,
                  price: 0,
                  quantity: 0,
                  productId: '',
                );
                purchaseProvider.addProduct(newProduct);
                Navigator.pop(context);
              }
            },
            child: const Text('إضافة'),
          ),
        ],
      ),
    );
  }

  // Removed _buildDiscountSection - moved to layout files
}
