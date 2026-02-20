import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:stocktaking/models/retail_shop_product_model.dart';
import 'package:stocktaking/auth_controller.dart';
import 'package:stocktaking/controllers/product_controller.dart';
import 'package:stocktaking/widgets/error_box.dart';
import 'package:stocktaking/widgets/success_box.dart';

class RetailShopProductForm extends StatefulWidget {
  final RetailShopProductModel? product;

  const RetailShopProductForm({super.key, this.product});

  @override
  _RetailShopProductFormState createState() => _RetailShopProductFormState();
}

class _RetailShopProductFormState extends State<RetailShopProductForm> {
  final _formKey = GlobalKey<FormState>();
  final nameController = TextEditingController();
  final descriptionController = TextEditingController();
  final quantityController = TextEditingController();
  final quantityPerBoxController = TextEditingController();
  final salePriceController = TextEditingController();
  final costPriceController = TextEditingController();
  final minPriceController = TextEditingController();
  String? location;
  bool isLoading = false;
  final productController = Get.find<ProductController>();
  final authController = Get.find<AuthController>();
  bool isEditing = false;
  dynamic productID;
  String? errorMessage;
  String? successMessage;

  @override
  void initState() {
    isEditing = widget.product != null;
    super.initState();
    if (widget.product != null) {
      _populateFields(widget.product!);
    }
  }

  void _populateFields(RetailShopProductModel product) {
    productID = product.id;
    nameController.text = product.name;
    quantityController.text = product.quantity.toString();
    salePriceController.text = product.salePrice.toString();
    costPriceController.text = product.costPrice.toString();
    location = product.location;
    minPriceController.text = product.minPrice.toString();
    descriptionController.text = product.description;
    quantityPerBoxController.text = product.quantityPerBox.toString();
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (errorMessage != null)
                ErrorBox(
                  message: errorMessage!,
                  onClose: () => setState(() => errorMessage = null),
                ),
              if (successMessage != null)
                SuccessBox(
                  message: successMessage!,
                  onClose: () => setState(() => successMessage = null),
                ),
              _buildTextField(
                nameController,
                'الاسم',
                (value) => _validateText(value, 'يرجى إدخال اسم المنتج'),
              ),
              _buildTextField(descriptionController, 'الوصف', (value) => null),
              _buildTextField(
                quantityController,
                'الكمية',
                (value) => _validateNumber(value, 'يرجى إدخال الكمية'),
              ),
              _buildTextField(
                  quantityPerBoxController,
                  'الكمية لكل صندوق',
                  (value) =>
                      _validateNumber(value, 'يرجى إدخال الكمية لكل صندوق'),
                  isNumber: true),
              _buildTextField(
                salePriceController,
                'سعر البيع',
                (value) => _validateNumber(value, 'يرجى إدخال سعر البيع'),
                isNumber: true,
              ),
              _buildTextField(minPriceController, 'السعر الأدنى',
                  (value) => _validateNumber(value, 'يرجى إدخال السعر الأدنى'),
                  isNumber: true),
              _buildTextField(costPriceController, 'سعر التكلفة',
                  (value) => _validateNumber(value, 'يرجى إدخال سعر التكلفة'),
                  isNumber: true),
              _buildLocationDropdown(),
              const SizedBox(height: 20),
              if (isLoading) const Center(child: CircularProgressIndicator()),
              if (!isLoading)
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _buildSubmitButton(productController, authController),
                    const SizedBox(width: 20),
                    // if (isEditing)
                    //   ElevatedButton(
                    //     onPressed: () async {
                    //       if (_formKey.currentState!.validate()) {
                    //         isEditing = false;
                    //         setState(() => isLoading = true);
                    //         final product = _buildProduct(authController);
                    //         await _submitProduct(
                    //             productController, authController, product);
                    //         setState(() => isLoading = false);
                    //       }
                    //     },
                    //     child: const Text(
                    //       "حفظ كمنتج جديد",
                    //       style: TextStyle(fontSize: 16),
                    //     ),
                    //   ),
                    const SizedBox(width: 20),
                    ElevatedButton(
                      onPressed: _resetForm,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.redAccent,
                        textStyle: const TextStyle(fontSize: 16),
                      ),
                      child: const Text("إعادة تعيين"),
                    ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField(TextEditingController controller, String label,
      String? Function(String?)? validator,
      {bool isNumber = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: TextFormField(
        controller: controller,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
          filled: true,
          fillColor: Colors.white70,
        ),
        keyboardType: isNumber ? TextInputType.number : TextInputType.text,
        validator: validator,
      ),
    );
  }

  String? _validateText(String? value, String errorMessage) {
    return (value == null || value.isEmpty) ? errorMessage : null;
  }

  String? _validateNumber(String? value, String errorMessage) {
    if (value == null || value.isEmpty) return errorMessage;
    return num.tryParse(value) == null ? 'يرجى إدخال رقم صالح' : null;
  }

  Widget _buildLocationDropdown() {
    return DropdownButtonFormField<String>(
      value: location,
      hint: const Text("اختر الموقع"),
      onChanged: (newValue) => setState(() => location = newValue),
      items: ['فوق السدة', 'المحل الصغير', 'المحل الكبير'].map((location) {
        return DropdownMenuItem(value: location, child: Text(location));
      }).toList(),
      validator: (value) => value == null ? 'يرجى اختيار الموقع' : null,
      decoration: const InputDecoration(
        border: OutlineInputBorder(),
        filled: true,
        fillColor: Colors.white70,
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
          backgroundColor: Colors.white,
          textStyle: const TextStyle(fontSize: 20),
        ),
        child: Text(isEditing ? "حفظ التعديلات" : "إضافة المنتج"));
  }

  RetailShopProductModel _buildProduct(AuthController authController) {
    return RetailShopProductModel(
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
      location: location ?? 'unknown',
      minPrice: double.parse(minPriceController.text.trim()),
      description: descriptionController.text.trim(),
      quantityPerBox: int.parse(quantityPerBoxController.text.trim()),
    );
  }

  Future _submitProduct(ProductController productController,
      AuthController authController, RetailShopProductModel product) async {
    if (isEditing) {
      await productController.updateProduct(product);
      showSuccess();
    } else {
      final exists = await productController.productExists(
        product.name,
        location: product.location,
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
      _populateFields(newProduct as RetailShopProductModel);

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

  void _resetForm() {
    _formKey.currentState!.reset();
    nameController.clear();
    descriptionController.clear();
    quantityController.clear();
    quantityPerBoxController.clear();
    salePriceController.clear();
    costPriceController.clear();
    minPriceController.clear();
    setState(() {
      location = null;
      successMessage = null;
      errorMessage = null;
    });
  }
}
