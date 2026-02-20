import 'package:flutter/material.dart';
import 'package:mahaly/utils/number_formatter.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:provider/provider.dart';
import 'package:mahaly/const/router.dart';
import 'package:mahaly/providers/product_provider.dart';
import 'package:mahaly/utils/user_manager.dart';

class MobileProductList extends StatelessWidget {
  const MobileProductList({super.key});

  @override
  Widget build(BuildContext context) {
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
                  style: TextStyle(
                      fontSize: Sizes.textSize_16, color: Colors.grey[700]),
                ),
              ],
            ),
          );
        }

        return ListView.builder(
          padding: EdgeInsets.zero,
          itemCount: productProvider.filteredProducts.length,
          itemBuilder: (context, index) {
            final product = productProvider.filteredProducts[index];

            return Card(
              margin: EdgeInsets.symmetric(
                  horizontal: Sizes.paddingAll_4, vertical: Sizes.paddingAll_2),
              elevation: 1,
              child: InkWell(
                onTap: () => router.push('/product-form', extra: product.id),
                child: Padding(
                  padding: EdgeInsets.symmetric(
                      horizontal: Sizes.paddingAll_8,
                      vertical: Sizes.paddingAll_8),
                  child: Row(
                    children: [
                      Container(
                        width: Sizes.size_50,
                        height: Sizes.size_50,
                        // padding: EdgeInsets.all( Sizes.height_8),
                        decoration: BoxDecoration(
                          color: product.quantity <= 0
                              ? Colors.red[100]
                              : Colors.grey[200],
                          borderRadius: BorderRadius.circular(Sizes.radius_8),
                        ),
                        child: Center(
                          child: Text(
                            '${product.quantity}',
                            style: TextStyle(
                              fontSize: Sizes.textSize_12,
                              color: product.quantity <= 0
                                  ? Colors.red
                                  : Colors.grey[600],
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                      SizedBox(width: Sizes.width_8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              product.name,
                              style: TextStyle(
                                fontSize: Sizes.textSize_16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            SizedBox(height: Sizes.height_4),
                            Wrap(
                              spacing: Sizes.horizontal_8,
                              runSpacing: Sizes.vertical_5,
                              children: [
                                ...(UserManager.store?.mobileAttributes ?? [])
                                    .where((attr) => product.attributes[attr.key] != null)
                                    .map(
                                      (attr) => Container(
                                        padding: EdgeInsets.symmetric(
                                          horizontal: Sizes.paddingAll_8,
                                          vertical: Sizes.paddingAll_4,
                                        ),
                                        decoration: BoxDecoration(
                                          border: Border.all(
                                            color: Colors.grey[300]!,
                                            width: 1,
                                          ),
                                          borderRadius: BorderRadius.circular(Sizes.radius_8),
                                        ),
                                        child: RichText(
                                          text: TextSpan(
                                            text: '${attr.name}: ',
                                            style: TextStyle(
                                              fontSize: Sizes.textSize_12,
                                              color: Colors.grey[600],
                                            ),
                                            children: [
                                              TextSpan(
                                                text: '${product.attributes[attr.key]}',
                                                style: TextStyle(
                                                  fontWeight: FontWeight.bold,
                                                  color: Theme.of(context).primaryColor,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      Text(
                        numberFormatter.format(product.salePrice),
                        style: TextStyle(
                          fontSize: Sizes.textSize_14,
                          fontWeight: FontWeight.bold,
                          color: Theme.of(context).primaryColor,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}
