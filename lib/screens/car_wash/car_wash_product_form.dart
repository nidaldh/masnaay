import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mahaly/const/router.dart';
import 'package:mahaly/controllers/product_controller.dart';
import 'package:mahaly/models/product/car_wash_product_model.dart';
import 'package:mahaly/models/response/failed_response_model.dart';
import 'package:mahaly/utils/snack_bar.dart';
import 'package:mahaly/widgets/customized_input_field.dart';

class CarWashProductForm extends StatefulWidget {
  final CarWashProductModel? product;

  const CarWashProductForm({super.key, this.product});

  @override
  _CarWashProductFormState createState() => _CarWashProductFormState();
}

class _CarWashProductFormState extends State<CarWashProductForm> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _quantityController = TextEditingController();
  final TextEditingController _salePriceController = TextEditingController();
  final TextEditingController _costPriceController = TextEditingController();
  bool _countable = false;
  Map<String, dynamic> errors = {};

  @override
  void initState() {
    super.initState();
    if (widget.product != null) {
      _nameController.text = widget.product!.name;
      _quantityController.text = widget.product!.quantity.toString();
      _salePriceController.text = widget.product!.salePrice.toString();
      _costPriceController.text = widget.product!.costPrice.toString();
      _countable = widget.product!.countable;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CustomizedInputField(
              controller: _nameController,
              labelText: 'اسم المنتج',
              errorText: errors['name'],
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'يرجى إدخال اسم المنتج';
                }
                return null;
              },
            ),
            if (_countable)
              Padding(
                padding: const EdgeInsets.only(top: 16.0),
                child: CustomizedInputField(
                  controller: _quantityController,
                  labelText: 'الكمية',
                  isNumber: true,
                  errorText: errors['quantity'],
                  validator: (value) {
                    if (!_countable) return null;
                    if (value == null || value.isEmpty) {
                      return 'يرجى إدخال الكمية';
                    }
                    return null;
                  },
                ),
              ),
            Padding(
              padding: const EdgeInsets.only(top: 16.0),
              child: CustomizedInputField(
                controller: _salePriceController,
                labelText: 'سعر البيع',
                isNumber: true,
                errorText: errors['salePrice'],
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'يرجى إدخال سعر البيع';
                  }
                  return null;
                },
              ),
            ),
            if (_countable)
              Padding(
                padding: const EdgeInsets.only(top: 16.0),
                child: CustomizedInputField(
                  controller: _costPriceController,
                  labelText: 'سعر التكلفة',
                  isNumber: true,
                  errorText: errors['costPrice'],
                  validator: (value) {
                    if (!_countable) return null;
                    if (value == null || value.isEmpty) {
                      return 'يرجى إدخال سعر التكلفة';
                    }
                    return null;
                  },
                ),
              ),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 16.0),
              child: SwitchListTile(
                title: const Text('قابل للعد'),
                value: _countable,
                activeColor: Theme.of(context).primaryColor,
                onChanged: (bool value) {
                  setState(() {
                    _countable = value;
                  });
                },
              ),
            ),
            Center(
              child: ElevatedButton.icon(
                onPressed: () {
                  if (_formKey.currentState!.validate()) {
                    try {
                      final product = CarWashProductModel(
                        id: widget.product?.id ?? '',
                        name: _nameController.text,
                        quantity: _countable
                            ? int.parse(_quantityController.text)
                            : 0,
                        salePrice: num.parse(_salePriceController.text),
                        costPrice: _countable
                            ? num.parse(_costPriceController.text)
                            : 0,
                        countable: _countable,
                      );
                      Get.find<ProductController>().addProduct(product);
                      router.pop();
                    } catch (e) {
                      if (e is FailedResponseModel) {
                        setState(() {
                          errors = e.errors;
                        });
                      } else {
                        errorSnackBar('حدث خطأ ما');
                      }
                    }
                  }
                },
                icon: const Icon(Icons.save),
                label: const Text('حفظ'),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 24.0, vertical: 12.0),
                  textStyle: const TextStyle(fontSize: 16),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
