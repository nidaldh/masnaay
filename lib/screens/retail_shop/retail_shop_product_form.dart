import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mahaly/models/product/product_model.dart';
import 'package:mahaly/models/product/retail_shop_product_model.dart';
import 'package:mahaly/controllers/product_controller.dart';
import 'package:mahaly/models/response/failed_response_model.dart';
import 'package:mahaly/utils/api_serice.dart';
import 'package:mahaly/widgets/customized_input_field.dart';
import 'package:mahaly/widgets/error_box.dart';
import 'package:mahaly/widgets/success_box.dart';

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
  bool isEditing = false;
  dynamic productID;
  String? errorMessage;
  String? successMessage;
  Map<String, dynamic> errors = {};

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
                isNumber: true,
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
                    _buildSubmitButton(productController),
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
      child: CustomizedInputField(
        controller: controller,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
          filled: true,
          fillColor: Colors.white70,
        ),
        isNumber: isNumber,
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
  ) {
    return ElevatedButton(
        onPressed: () async {
          if (_formKey.currentState!.validate()) {
            setState(() => isLoading = true);
            final product = _buildProduct();
            await _submitProduct(productController, product);
            setState(() => isLoading = false);
          }
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.white,
          textStyle: const TextStyle(fontSize: 20),
        ),
        child: Text(isEditing ? "حفظ التعديلات" : "إضافة المنتج"));
  }

  RetailShopProductModel _buildProduct() {
    return RetailShopProductModel(
      id: isEditing ? productID : "",
      name: nameController.text.trim(),
      quantity: int.parse(quantityController.text.trim()),
      salePrice: double.parse(salePriceController.text.trim()),
      costPrice: double.parse(costPriceController.text.trim()),
      location: location ?? 'unknown',
      minPrice: double.parse(minPriceController.text.trim()),
      description: descriptionController.text.trim(),
      quantityPerBox: int.parse(quantityPerBoxController.text.trim()),
    );
  }

  Future _submitProduct(ProductController productController,
      RetailShopProductModel product) async {
    try {
      late ProductModel newProduct;
      if (!isEditing) {
        newProduct = await productController.addProduct(product);
      } else {
        newProduct = await productController.updateProduct(product);
      }
      showSuccess(update: isEditing);
      setState(() {
        errors = {};
        productID = newProduct.id;
        isEditing = true;
      });
    } catch (e, s) {
      if (e is DioException) {
        ApiService().logError(e, s);
      }
      if (e is FailedResponseModel) {
        setState(() {
          errors = e.errors;
        });
      }
    }
  }

  void showSuccess({update = false}) {
    setState(() {
      successMessage =
          update ? 'تم تحديث المنتج بنجاح' : 'تم إضافة المنتج بنجاح';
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
