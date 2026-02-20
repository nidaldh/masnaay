import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:mahaly/models/product/product_model.dart';
import 'package:mahaly/models/product/product_sales_model.dart';
import 'package:mahaly/providers/product_provider.dart';
import 'package:mahaly/screens/base_screen.dart';
import 'package:mahaly/screens/products/layouts/product_details_desktop_layout.dart';
import 'package:mahaly/screens/products/layouts/product_details_mobile_layout.dart';
import 'package:mahaly/services/product_service.dart';
import 'package:mahaly/const/app_paths.dart';
import 'package:mahaly/utils/responsive/responsive_utils.dart';
import 'package:mahaly/utils/snack_bar.dart';
import 'package:mahaly/utils/user_manager.dart';
import 'package:mahaly/models/product/product_attributes.dart';
import 'package:provider/provider.dart';

class ProductDetailsScreen extends StatefulWidget {
  final dynamic productId;
  final String? productName;

  const ProductDetailsScreen({
    super.key,
    required this.productId,
    this.productName,
  });

  @override
  State<ProductDetailsScreen> createState() => _ProductDetailsScreenState();
}

class _ProductDetailsScreenState extends State<ProductDetailsScreen> {
  bool isLoading = true;
  ProductModel? product;
  ProductSales? productSales;
  List<ProductModel> variations = [];
  List<ProductAttribute> attributeDefinitions = [];

  @override
  void initState() {
    super.initState();
    _fetchData();
  }

  Future<void> _fetchData() async {
    setState(() {
      isLoading = true;
    });

    try {
      // Fetch Product Details if not available or strictly just re-fetch to be fresh
      // Utilizing ProductProvider to get product by ID if needed or direct service
      final productProvider =
          Provider.of<ProductProvider>(context, listen: false);

      // Try to find in provider first to show immediately?
      // But we want fresh details usually.

      // Fetch product details
      try {
        product = await productProvider.getProductById(widget.productId);
      } catch (e) {
        // Handle error fetching product
        if (!mounted) return;
        errorSnackBar(context, 'فشل في استرجاع بيانات المنتج');
      }

      // Fetch sales
      if (product != null) {
        await Future.wait([
          _fetchSales(),
          _fetchVariations(),
          _fetchAttributeDefinitions(),
        ]);
      }
    } catch (e) {
      if (!mounted) return;
      errorSnackBar(context, 'حدث خطأ غير متوقع');
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  Future<void> _fetchSales() async {
    final now = DateTime.now();
    final startDate = now.subtract(const Duration(days: 30));

    final result = await ProductService.getSales(
      productId: widget.productId,
      startDate: startDate,
      endDate: now,
    );

    if (result.data != null) {
      productSales = result.data;
    } else {
      if (!mounted) return;
      errorSnackBar(
          context, result.error?.message ?? 'فشل في استرجاع المبيعات');
    }
  }

  Future<void> _fetchVariations() async {
    final result =
        await ProductService.getVariations(widget.productId.toString());
    if (result.data != null && result.data!['variations'] != null) {
      variations = (result.data!['variations'] as List)
          .map((e) => ProductModel.fromJson(e))
          .toList();
    }
  }

  Future<void> _fetchAttributeDefinitions() async {
    final attrs = await UserManager.getProductAttributes();
    attributeDefinitions = attrs ?? [];
  }

  Widget _buildLoading() {
    return const Center(child: CircularProgressIndicator());
  }

  @override
  Widget build(BuildContext context) {
    return BaseScreen(
      title: widget.productName ?? (product?.name ?? 'productInfo'.tr()),
      body: product == null && isLoading
          ? _buildLoading()
          : product == null
              ? const Center(child: Text('المنتج غير موجود'))
              : ResponsiveUtils.isLargeScreen(context)
                  ? ProductDetailsDesktopLayout(
                      product: product!,
                      productSales: productSales,
                      variations: variations,
                      attributeDefinitions: attributeDefinitions,
                      isLoading: isLoading,
                      onKpiTap: () {
                        context.push(
                          AppPaths.productSalesReport.replaceFirst(
                              ':productId', product!.id.toString()),
                          extra: product!.name,
                        );
                      },
                    )
                  : ProductDetailsMobileLayout(
                      product: product!,
                      productSales: productSales,
                      variations: variations,
                      attributeDefinitions: attributeDefinitions,
                      isLoading: isLoading,
                      onKpiTap: () {
                        context.push(
                          AppPaths.productSalesReport.replaceFirst(
                              ':productId', product!.id.toString()),
                          extra: product!.name,
                        );
                      },
                    ),
    );
  }
}
