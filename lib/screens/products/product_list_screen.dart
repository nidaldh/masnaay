import 'package:flutter/material.dart';
import 'package:mahaly/screens/base_screen.dart';
import 'package:mahaly/screens/retail_shop/mobile_product_list.dart';
import 'package:mahaly/const/router.dart';

class ProductListScreen extends StatelessWidget {
  const ProductListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BaseScreen(
        title: 'قائمة البضائع',
        paddingTop: true,
        body: MobileProductList(),
        floatingActionButtons: [
          FloatingActionButton(
            onPressed: () async {
              final add = await router.push('/product-form');
            },
            child: const Icon(Icons.add),
          ),
        ]);
  }
}
