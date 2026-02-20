import 'package:flutter/material.dart';
import 'package:mahaly/models/product/product_attributes.dart';
import 'package:mahaly/utils/user_manager.dart';
import 'package:provider/provider.dart';
import 'package:mahaly/const/router.dart';
import 'package:mahaly/providers/product_provider.dart';

class DesktopProductTable extends StatelessWidget {
  final double fontSize;
  final double screenWidth;

  const DesktopProductTable({
    super.key,
    required this.fontSize,
    required this.screenWidth,
  });

  @override
  Widget build(BuildContext context) {
    final filterableAttributes = UserManager.store?.tableAttributes;
    return SingleChildScrollView(
      scrollDirection: Axis.vertical,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: SizedBox(
          width: screenWidth - 100,
          child: Consumer<ProductProvider>(
            builder: (context, productProvider, child) {
              if (productProvider.isLoading) {
                return const Center(child: CircularProgressIndicator());
              }
              return Table(
                border: TableBorder.all(color: Colors.grey),
                columnWidths:
                    _buildColumnWidths(screenWidth, filterableAttributes),
                children: [
                  _buildTableHeader(
                      productProvider, fontSize, filterableAttributes),
                  ..._buildTableRows(
                      productProvider, fontSize, filterableAttributes),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Map<int, TableColumnWidth> _buildColumnWidths(
      double screenWidth, List<ProductAttribute>? filterableAttributes) {
    final columnWidths = {
      0: FixedColumnWidth(screenWidth * 0.3),
      1: FixedColumnWidth(screenWidth * 0.1),
      2: FixedColumnWidth(screenWidth * 0.1),
      3: FixedColumnWidth(screenWidth * 0.1),
    };

    if (filterableAttributes != null) {
      for (int i = 0; i < filterableAttributes.length; i++) {
        columnWidths[4 + i] = FixedColumnWidth(screenWidth * 0.1);
      }
    }

    columnWidths[columnWidths.length] = FixedColumnWidth(screenWidth * 0.1);
    return columnWidths;
  }

  TableRow _buildTableHeader(ProductProvider productProvider, double fontSize,
      List<ProductAttribute>? filterableAttributes) {
    final headers = [
      _buildTableHeaderCell('اسم المنتج', fontSize),
      _buildSortableTableHeaderCell(
        'الكمية',
        fontSize,
        productProvider.sortByQuantityAsc,
        productProvider.sortProductsByQuantity,
      ),
      _buildTableHeaderCell('سعر البيع', fontSize),
    ];

    if (filterableAttributes != null) {
      headers.addAll(filterableAttributes
          .map((attr) => _buildTableHeaderCell(attr.name, fontSize))
          .toList());
    }
    headers.add(_buildTableHeaderCell('تحرير', fontSize));

    return TableRow(
      decoration: BoxDecoration(color: Colors.grey[300]),
      children: headers,
    );
  }

  List<TableRow> _buildTableRows(ProductProvider productProvider,
      double fontSize, List<ProductAttribute>? filterableAttributes) {
    return productProvider.filteredProducts.map((product) {
      final retailProduct = product;
      final cells = [
        _buildTableCell(retailProduct.name, fontSize),
        _buildTableCell('${retailProduct.quantity}', fontSize),
        _buildTableCell('${retailProduct.salePrice}', fontSize),
      ];

      if (filterableAttributes != null) {
        cells.addAll(filterableAttributes
            .map((attr) => _buildTableCell(
                '${retailProduct.attributes[attr.key] ?? '-'}', fontSize))
            .toList());
      }

      cells.add(_buildEditButtonCell(retailProduct));
      return TableRow(children: cells);
    }).toList();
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
    bool sortByAsc,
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
            Icon(
              sortByAsc ? Icons.arrow_downward : Icons.arrow_upward,
              size: 18,
            ),
          ],
        ),
      ),
    );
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

  Widget _buildEditButtonCell(product) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: IconButton(
        icon: const Icon(Icons.edit, size: 24),
        onPressed: () => router.push('/product-form', extra: product.productId),
      ),
    );
  }
}
