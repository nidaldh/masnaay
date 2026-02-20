import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mahaly/const/router.dart';
import 'package:mahaly/controllers/product_controller.dart';
import 'package:mahaly/models/product/retail_shop_product_model.dart';
import 'package:mahaly/screens/product_form_screen.dart';

class RetailShopProductTable extends StatelessWidget {
  final double fontSize;
  final double screenWidth;

  const RetailShopProductTable({
    super.key,
    required this.fontSize,
    required this.screenWidth,
  });

  @override
  Widget build(BuildContext context) {
    final productController = Get.find<ProductController>();

    return SingleChildScrollView(
      scrollDirection: Axis.vertical,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: SizedBox(
          width: screenWidth - 100,
          child: Obx(() {
            if (productController.isLoading.value) {
              return const Center(child: CircularProgressIndicator());
            }
            return Table(
              border: TableBorder.all(color: Colors.grey),
              columnWidths: {
                0: FixedColumnWidth(screenWidth * 0.3),
                1: FixedColumnWidth(screenWidth * 0.1),
                2: FixedColumnWidth(screenWidth * 0.1),
                3: FixedColumnWidth(screenWidth * 0.1),
                4: FixedColumnWidth(screenWidth * 0.1),
                5: FixedColumnWidth(screenWidth * 0.1),
                6: FixedColumnWidth(screenWidth * 0.2),
                7: FixedColumnWidth(screenWidth * 0.2),
              },
              children: [
                _buildTableHeader(productController, fontSize),
                ..._buildTableRows(productController, fontSize),
              ],
            );
          }),
        ),
      ),
    );
  }

  TableRow _buildTableHeader(
      ProductController productController, double fontSize) {
    return TableRow(
      decoration: BoxDecoration(color: Colors.grey[300]),
      children: [
        _buildTableHeaderCell('اسم المنتج', fontSize),
        _buildSortableTableHeaderCell(
          'الكمية',
          fontSize,
          productController.sortByQuantityAsc,
          productController.sortProductsByQuantity,
        ),
        _buildTableHeaderCell('سعر البيع', fontSize),
        _buildTableHeaderCell('الموقع', fontSize),
        _buildTableHeaderCell('السعر الأدنى', fontSize),
        _buildTableHeaderCell('تحرير', fontSize),
      ],
    );
  }

  Widget _buildTableHeaderCell(String title, double fontSize) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Text(
        title,
        style: TextStyle(fontSize: fontSize, fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget _buildSortableTableHeaderCell(
    String title,
    double fontSize,
    RxBool sortByAsc,
    VoidCallback onTap,
  ) {
    return GestureDetector(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Row(
          children: [
            Text(
              title,
              style: TextStyle(fontSize: fontSize, fontWeight: FontWeight.bold),
            ),
            Obx(() {
              return Icon(
                sortByAsc.value ? Icons.arrow_downward : Icons.arrow_upward,
                size: 18,
              );
            }),
          ],
        ),
      ),
    );
  }

  List<TableRow> _buildTableRows(
      ProductController productController, double fontSize) {
    return productController.filteredProducts.map((product) {
      final retailProduct = product as RetailShopProductModel;
      return TableRow(
        children: [
          _buildTableCell(retailProduct.name, fontSize),
          _buildTableCell('${retailProduct.quantity}', fontSize),
          _buildTableCell('${retailProduct.salePrice}', fontSize),
          _buildTableCell(retailProduct.location ?? '---', fontSize),
          _buildTableCell('${retailProduct.minPrice}', fontSize),
          _buildEditButtonCell(retailProduct),
        ],
      );
    }).toList();
  }

  Widget _buildTableCell(String text, double fontSize, {Color? color}) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Text(
        text,
        style: TextStyle(fontSize: fontSize, color: color),
      ),
    );
  }

  Widget _buildEditButtonCell(RetailShopProductModel product) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: IconButton(
        icon: const Icon(Icons.edit, size: 24),
        onPressed: () => router.push('/product/${product.id}'),
      ),
    );
  }
}
