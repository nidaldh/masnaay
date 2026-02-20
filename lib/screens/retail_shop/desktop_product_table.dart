import 'package:flutter/material.dart';
import 'package:mahaly/models/product/product_attributes.dart';
import 'package:mahaly/utils/number_formatter.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/utils/user_manager.dart';
import 'package:provider/provider.dart';
import 'package:mahaly/const/router.dart';
import 'package:mahaly/providers/product_provider.dart';

class DesktopProductTable extends StatelessWidget {
  const DesktopProductTable({super.key});

  @override
  Widget build(BuildContext context) {
    final filterableAttributes = UserManager.store?.tableAttributes;
    final fontSize = Sizes.textSize_16;

    return Consumer<ProductProvider>(
      builder: (context, productProvider, child) {
        if (productProvider.isLoading) {
          return const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CircularProgressIndicator(),
                SizedBox(height: 16),
                Text('جاري تحميل المنتجات...'),
              ],
            ),
          );
        }

        if (productProvider.filteredProducts.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.inventory_2_outlined, size: 64, color: Colors.grey),
                SizedBox(height: 16),
                Text(
                  'لا توجد منتجات مطابقة للبحث',
                  style: TextStyle(fontSize: fontSize, color: Colors.grey[700]),
                ),
              ],
            ),
          );
        }

        return Card(
          elevation: 2,
          margin: const EdgeInsets.all(8),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildTableHeader(context, productProvider, filterableAttributes),
              Expanded(
                child: _buildTableBody(
                  context,
                  productProvider,
                  fontSize,
                  filterableAttributes,
                ),
              ),
              _buildTableFooter(context, productProvider),
            ],
          ),
        );
      },
    );
  }

  Widget _buildTableHeader(
    BuildContext context,
    ProductProvider productProvider,
    List<ProductAttribute>? filterableAttributes,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Theme.of(context).primaryColor.withAlpha(10),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(8)),
      ),
      child: Row(
        children: [
          Text(
            'قائمة المنتجات',
            style: TextStyle(
              fontSize: Sizes.textSize_18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const Spacer(),
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'تحديث',
            onPressed: () {
              // productProvider.loadProducts();
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
    );
  }

  Widget _buildTableBody(
    BuildContext context,
    ProductProvider productProvider,
    double fontSize,
    List<ProductAttribute>? filterableAttributes,
  ) {
    return SingleChildScrollView(
      scrollDirection: Axis.vertical,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Container(
          constraints: BoxConstraints(
            minWidth: MediaQuery.of(context).size.width - 40,
          ),
          child: DataTable(
            headingRowColor: MaterialStateProperty.all(Colors.grey[100]),
            dataRowMaxHeight: 60,
            dataRowMinHeight: 48,
            horizontalMargin: 16,
            columnSpacing: 16,
            showCheckboxColumn: false,
            headingRowHeight: 56,
            headingTextStyle: const TextStyle(
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
            dividerThickness: 1,
            border: TableBorder(
              horizontalInside: BorderSide(
                color: Colors.grey[300]!,
                width: 1,
              ),
            ),
            columns:
                _buildColumns(context, productProvider, filterableAttributes),
            rows: _buildRows(
              context,
              productProvider,
              fontSize,
              filterableAttributes,
            ),
          ),
        ),
      ),
    );
  }

  List<DataColumn> _buildColumns(
    BuildContext context,
    ProductProvider productProvider,
    List<ProductAttribute>? filterableAttributes,
  ) {
    final List<DataColumn> columns = [
      _buildSortableColumn(
        'اسم المنتج',
        'name',
        productProvider,
      ),
      _buildSortableColumn(
        'الكمية',
        'quantity',
        productProvider,
      ),
      _buildSortableColumn(
        'سعر البيع',
        'salePrice',
        productProvider,
      ),
    ];

    if (filterableAttributes != null) {
      for (final attr in filterableAttributes) {
        columns.add(
          _buildColumn(attr.name),
        );
      }
    }

    columns.add(const DataColumn(
      label: Text('تحرير'),
    ));

    return columns;
  }

  DataColumn _buildSortableColumn(
    String title,
    String field,
    ProductProvider productProvider,
  ) {
    final isSorted = productProvider.sortField == field;
    final isAscending = productProvider.sortAscending;

    return DataColumn(
      label: Row(
        children: [
          Text(title),
          const SizedBox(width: 4),
          if (isSorted)
            Icon(
              isAscending ? Icons.arrow_upward : Icons.arrow_downward,
              size: 14,
              color: Colors.blue,
            ),
        ],
      ),
      onSort: (_, __) {
        productProvider.sortProducts(field);
      },
    );
  }

  DataColumn _buildColumn(String title) {
    return DataColumn(
      label: Row(
        children: [
          Text(title),
        ],
      ),
    );
  }

  List<DataRow> _buildRows(
    BuildContext context,
    ProductProvider productProvider,
    double fontSize,
    List<ProductAttribute>? filterableAttributes,
  ) {
    return productProvider.filteredProducts.asMap().entries.map((entry) {
      final index = entry.key;
      final product = entry.value;

      final cells = [
        DataCell(
          Tooltip(
            message: product.name,
            child: Text(
              product.name,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ),
        DataCell(
          Text(
            '${product.quantity}',
            style: TextStyle(
              color: product.quantity <= 5 ? Colors.red : null,
              fontWeight: product.quantity <= 5 ? FontWeight.bold : null,
            ),
          ),
        ),
        DataCell(Text('${product.salePrice}')),
      ];

      if (filterableAttributes != null) {
        cells.addAll(filterableAttributes.map((attr) {
          final value = product.attributes[attr.key];
          return DataCell(
            Text('${value ?? '-'}'),
          );
        }).toList());
      }

      cells.add(
        DataCell(
          IconButton(
            icon: const Icon(Icons.edit, color: Colors.blue),
            tooltip: 'تعديل',
            onPressed: () => router.push('/product-form', extra: product.id),
          ),
        ),
      );

      return DataRow(
        color: WidgetStateProperty.resolveWith<Color?>((states) {
          if (states.contains(WidgetState.selected)) {
            return Colors.blue.withAlpha(10);
          }
          return index % 2 == 0 ? Colors.grey.withAlpha(50) : null;
        }),
        cells: cells,
      );
    }).toList();
  }

  Widget _buildTableFooter(
      BuildContext context, ProductProvider productProvider) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.grey[100],
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(8)),
      ),
      child: Row(
        spacing: Sizes.width_5,
        children: [
          Text(
            'عدد المنتجات: ${productProvider.filteredProducts.length}',
            style: TextStyle(
              fontWeight: FontWeight.w500,
            ),
          ),
          // const Spacer(),
          Text('|'),
          if (productProvider.filteredProducts.isNotEmpty)
            RichText(
              text: TextSpan(
                style: DefaultTextStyle.of(context).style,
                children: [
                  const TextSpan(
                    text: 'قيمة المنتجات: ',
                    style: TextStyle(fontWeight: FontWeight.w500),
                  ),
                  TextSpan(
                    text: numberFormatter
                        .format(productProvider.productTotalAmount),
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.green,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
