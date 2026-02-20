import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:stocktaking/controllers/product_controller.dart';
import 'package:stocktaking/models/tires_and_repairs_product_model.dart';
import 'package:stocktaking/screens/product_form_screen.dart';

class TiresAndRepairsProductTable extends StatelessWidget {
  final double fontSize;
  final double screenWidth;

  const TiresAndRepairsProductTable({
    super.key,
    required this.fontSize,
    required this.screenWidth,
  });

  @override
  Widget build(BuildContext context) {
    final productController = Get.find<ProductController>();

    return SingleChildScrollView(
      scrollDirection: Axis.vertical,
      child: SizedBox(
        width: screenWidth,
        child: Obx(() {
          return Table(
            border: TableBorder.all(color: Colors.grey),
            columnWidths: {
              0: FixedColumnWidth(screenWidth * 0.1),
              1: FixedColumnWidth(screenWidth * 0.2),
              2: FixedColumnWidth(screenWidth * 0.1),
              3: FixedColumnWidth(screenWidth * 0.1),
              4: FixedColumnWidth(screenWidth * 0.1),
              5: FixedColumnWidth(screenWidth * 0.1),
              6: FixedColumnWidth(screenWidth * 0.1),
            },
            children: [
              _buildTableHeader(productController, fontSize),
              ..._buildTableRows(productController, fontSize),
            ],
          );
        }),
      ),
    );
  }

  TableRow _buildTableHeader(
      ProductController productController, double fontSize) {
    return TableRow(
      decoration: BoxDecoration(color: Colors.grey[300]),
      children: [
        _buildTableHeaderCell('الحالة', fontSize),
        _buildSortableTableHeaderCell(
          'اسم المنتج',
          fontSize,
          productController.sortByNameAsc,
          productController.sortProductsByName,
        ),
        _buildSortableTableHeaderCell(
          'الكمية',
          fontSize,
          productController.sortByQuantityAsc,
          productController.sortProductsByQuantity,
        ),
        _buildTableHeaderCell('سعر البيع', fontSize),
        _buildSortableTableHeaderCell(
          'الموقع',
          fontSize,
          productController.sortByLocationAsc,
          productController.sortProductsByLocation,
        ),
        _buildTableHeaderCell('اسم العلامة التجارية', fontSize),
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
      final tiresProduct = product as TiresAndRepairsProductModel;
      return TableRow(
        children: [
          _buildTableCell(tiresProduct.status.name, fontSize),
          _buildTableCell(tiresProduct.name, fontSize),
          _buildTableCell('${tiresProduct.quantity}', fontSize),
          _buildTableCell('${tiresProduct.salePrice}', fontSize),
          _buildTableCell(tiresProduct.location, fontSize),
          _buildTableCell(tiresProduct.brandName, fontSize),
          _buildEditButtonCell(tiresProduct),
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

  Widget _buildEditButtonCell(TiresAndRepairsProductModel product) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: IconButton(
        icon: const Icon(Icons.edit, size: 24),
        onPressed: () => Get.to(() => ProductFormScreen(product: product)),
      ),
    );
  }
}
