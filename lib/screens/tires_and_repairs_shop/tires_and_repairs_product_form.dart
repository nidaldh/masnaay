import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:stocktaking/const/common.dart';
import 'package:stocktaking/models/tires_and_repairs_product_model.dart';
import 'package:stocktaking/auth_controller.dart';
import 'package:stocktaking/controllers/product_controller.dart';
import 'package:stocktaking/widgets/error_box.dart';
import 'package:stocktaking/widgets/success_box.dart';

class TiresAndRepairsProductForm extends StatefulWidget {
  final TiresAndRepairsProductModel? product;

  const TiresAndRepairsProductForm({super.key, this.product});

  @override
  _TiresAndRepairsProductFormState createState() =>
      _TiresAndRepairsProductFormState();
}

class _TiresAndRepairsProductFormState
    extends State<TiresAndRepairsProductForm> {
  final _formKey = GlobalKey<FormState>();
  final nameController = TextEditingController();
  final quantityController = TextEditingController();
  final salePriceController = TextEditingController();
  final costPriceController = TextEditingController();
  TiresAndRepairsProductStatus? status;
  bool isLoading = false;
  final productController = Get.find<ProductController>();
  final authController = Get.find<AuthController>();
  bool isEditing = false;
  dynamic productID;
  String? errorMessage;
  String? successMessage;
  String? selectedBrand;

  @override
  void initState() {
    isEditing = widget.product != null;
    super.initState();
    if (widget.product != null) {
      _populateFields(widget.product!);
    }
  }

  void _populateFields(TiresAndRepairsProductModel product) {
    productID = product.id;
    nameController.text = product.name;
    quantityController.text = product.quantity.toString();
    salePriceController.text = product.salePrice.toString();
    costPriceController.text = product.costPrice.toString();
    selectedBrand = product.brandName;
    status = product.status;
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (errorMessage != null)
              ErrorBox(
                  message: errorMessage!,
                  onClose: () => setState(() => errorMessage = null)),
            if (successMessage != null)
              SuccessBox(
                  message: successMessage!,
                  onClose: () => setState(() => successMessage = null)),
            _buildTextField(
              nameController,
              'رقم القياس',
              (value) => _validateText(value, 'يرجى إدخال اسم المنتج'),
              icon: Icons.text_fields,
            ),
            _buildBrandDropdown(),
            _buildTextField(
              quantityController,
              'الكمية',
              (value) => _validateNumber(value, 'يرجى إدخال الكمية'),
              icon: Icons.confirmation_number,
            ),
            _buildTextField(
              salePriceController,
              'سعر البيع',
              (value) => _validateNumber(value, 'يرجى إدخال سعر البيع'),
              isNumber: true,
              icon: Icons.attach_money,
            ),
            _buildTextField(
              costPriceController,
              'سعر التكلفة',
              (value) => _validateNumber(value, 'يرجى إدخال سعر التكلفة'),
              isNumber: true,
              icon: Icons.money_off,
            ),
            _buildStatusDropdown(),
            const SizedBox(height: 20),
            if (isLoading) const Center(child: CircularProgressIndicator()),
            if (!isLoading)
              SizedBox(
                height: 50,
                child: Flex(
                  direction:
                      isMobileDevice(context) ? Axis.vertical : Axis.horizontal,
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _buildSubmitButton(productController, authController),
                    const SizedBox(width: 20),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField(
    TextEditingController controller,
    String label,
    String? Function(String?)? validator, {
    bool isNumber = false,
    IconData? icon,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: TextFormField(
        controller: controller,
        decoration: InputDecoration(
          labelText: label,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          filled: true,
          fillColor: Colors.white,
          prefixIcon: icon != null ? Icon(icon) : null,
        ),
        keyboardType: isNumber ? TextInputType.number : TextInputType.text,
        validator: validator,
        textDirection: TextDirection.ltr,
      ),
    );
  }

  Widget _buildBrandDropdown() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: DropdownButtonFormField<String>(
        value: selectedBrand,
        hint: const Text("اختر العلامة التجارية"),
        onChanged: (newValue) {
          if (newValue == 'add_new') {
            _showAddBrandDialog();
          } else {
            setState(() => selectedBrand = newValue);
          }
        },
        items: [
          ...productController.brands.map((brand) {
            return DropdownMenuItem(
              value: brand,
              child: Text(brand),
            );
          }),
          const DropdownMenuItem(
            value: 'add_new',
            child: Text('إضافة علامة تجارية جديدة'),
          ),
        ],
        validator: (value) =>
            value == null ? 'يرجى اختيار العلامة التجارية' : null,
        decoration: InputDecoration(
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          filled: true,
          fillColor: Colors.white,
        ),
      ),
    );
  }

  void _showAddBrandDialog() {
    final brandNameController = TextEditingController();
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('إضافة علامة تجارية جديدة'),
          content: TextField(
            controller: brandNameController,
            decoration: const InputDecoration(hintText: 'أدخل اسم العلامة التجارية'),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: const Text('إلغاء'),
            ),
            TextButton(
              onPressed: () {
                final newBrand = brandNameController.text.trim();
                if (newBrand.isNotEmpty) {
                  _addNewBrand(newBrand);
                }
                Navigator.of(context).pop();
              },
              child: const Text('إضافة'),
            ),
          ],
        );
      },
    );
  }

  void _addNewBrand(String brandName) async {
    productController.brands.add(brandName);
    setState(() {
      selectedBrand = brandName;
    });
  }

  String? _validateText(String? value, String errorMessage) {
    return (value == null || value.isEmpty) ? errorMessage : null;
  }

  String? _validateNumber(String? value, String errorMessage) {
    if (value == null || value.isEmpty) return errorMessage;
    return num.tryParse(value) == null ? 'يرجى إدخال رقم صالح' : null;
  }

  Widget _buildStatusDropdown() {
    return DropdownButtonFormField<TiresAndRepairsProductStatus>(
      value: status,
      hint: const Text("اختر الحالة"),
      onChanged: (newValue) => setState(() => status = newValue),
      items: TiresAndRepairsProductStatus.values.map((status) {
        return DropdownMenuItem(
          value: status,
          child: Text(status.name),
        );
      }).toList(),
      validator: (value) => value == null ? 'يرجى اختيار الحالة' : null,
      decoration: InputDecoration(
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
        ),
        filled: true,
        fillColor: Colors.white,
      ),
    );
  }

  Widget _buildSubmitButton(
    ProductController productController,
    AuthController authController,
  ) {
    return ElevatedButton(
        onPressed: () async {
          if (_formKey.currentState!.validate()) {
            setState(() => isLoading = true);
            final product = _buildProduct(authController);
            await _submitProduct(productController, authController, product);
            setState(() => isLoading = false);
          }
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.blueGrey,
          textStyle: const TextStyle(fontSize: 20),
        ),
        child: isLoading
            ? const CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
              )
            : Text(isEditing ? "حفظ التعديلات" : "إضافة المنتج"));
  }

  TiresAndRepairsProductModel _buildProduct(AuthController authController) {
    return TiresAndRepairsProductModel(
      id: isEditing ? productID : "",
      name: nameController.text.trim(),
      quantity: int.parse(quantityController.text.trim()),
      salePrice: double.parse(salePriceController.text.trim()),
      costPrice: double.parse(costPriceController.text.trim()),
      addedBy: isEditing
          ? widget.product!.addedBy
          : authController.auth.currentUser!.uid,
      editedBy: authController.auth.currentUser!.uid,
      addedOn: isEditing ? widget.product!.addedOn : DateTime.now(),
      editedOn: DateTime.now(),
      status: status ?? TiresAndRepairsProductStatus.unknown,
      brandName: selectedBrand ?? '',
    );
  }

  Future _submitProduct(
      ProductController productController,
      AuthController authController,
      TiresAndRepairsProductModel product) async {
    if (isEditing) {
      await productController.updateProduct(product);
      showSuccess();
    } else {
      final exists = await productController.productExists(
        product.name,
        brand: product.brandName,
        status: product.status.name,
      );
      if (exists) {
        setState(() {
          errorMessage = " “يوجد منتج بنفس الاسم والموقع”";
          successMessage = null;
        });
        return;
      }
      final productId = await productController.addProduct(product);

      final newProduct = await productController.getProductById(productId);

      setState(() {
        isEditing = true;
      });
      _populateFields(newProduct as TiresAndRepairsProductModel);

      showSuccess();
    }
  }

  void showSuccess({update = false}) {
    setState(() {
      successMessage =
          update ? "تم تحديث المنتج بنجاح" : "تم إضافة المنتج بنجاح";
      errorMessage = null;
    });
  }
}
