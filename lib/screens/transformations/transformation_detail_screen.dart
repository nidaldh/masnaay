import 'package:flutter/material.dart';
import 'package:mahaly/models/transformation/product_transformation.dart';
import 'package:mahaly/models/transformation/transformation_input.dart';
import 'package:mahaly/models/transformation/transformation_output.dart';
import 'package:mahaly/screens/base_screen.dart';
import 'package:mahaly/services/transformation_api_service.dart';
import 'package:mahaly/utils/date_formatter.dart';
import 'package:mahaly/utils/number_formatter.dart';
import 'package:mahaly/utils/sizes.dart';

class TransformationDetailScreen extends StatefulWidget {
  final int transformationId;

  const TransformationDetailScreen({super.key, required this.transformationId});

  @override
  State<TransformationDetailScreen> createState() =>
      _TransformationDetailScreenState();
}

class _TransformationDetailScreenState
    extends State<TransformationDetailScreen> {
  late Future<ProductTransformation?> _transformationFuture;
  final TransformationApiService _apiService = TransformationApiService();

  @override
  void initState() {
    super.initState();
    _transformationFuture =
        _apiService.getTransformationDetails(widget.transformationId);
  }

  @override
  Widget build(BuildContext context) {
    return BaseScreen(
      title: 'تفاصيل التحويل #${widget.transformationId}', // Arabic Title
      body: FutureBuilder<ProductTransformation?>(
        future: _transformationFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(
                child: Text('Error: ${snapshot.error}',
                    style:
                        TextStyle(color: Theme.of(context).colorScheme.error)));
          } else if (!snapshot.hasData || snapshot.data == null) {
            return const Center(
                child: Text('التحويل غير موجود.')); // Arabic Not Found
          }

          final transformation = snapshot.data!;

          return SingleChildScrollView(
            padding: EdgeInsets.all(Sizes.paddingAll_16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildDetailRow(
                    'التاريخ:', // Arabic Label
                    dateFormatter.format(transformation.transformationDate)),
                _buildDetailRow(
                    'تخصيص التكلفة:', // Arabic Label
                    transformation.costAllocationMethod
                        .replaceAll('_', ' ')
                        .toUpperCase()), // Keep method name as is for now
                if (transformation.notes != null &&
                    transformation.notes!.isNotEmpty)
                  _buildDetailRow(
                      'ملاحظات:', transformation.notes!), // Arabic Label
                if (transformation.status != null)
                  _buildDetailRow(
                      'الحالة:', transformation.status!), // Arabic Label
                _buildDetailRow(
                    'تاريخ الإنشاء:', // Arabic Label
                    dateFormatter.format(transformation.createdAt)),
                _buildDetailRow(
                    'آخر تحديث:', // Arabic Label
                    dateFormatter.format(transformation.updatedAt)),
                SizedBox(height: Sizes.height_20),
                _buildProductListSection(context, 'المدخلات',
                    transformation.inputs), // Arabic Section Title
                SizedBox(height: Sizes.height_20),
                _buildProductListSection(context, 'المخرجات',
                    transformation.outputs), // Arabic Section Title
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: Sizes.paddingAll_4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('$label ', style: const TextStyle(fontWeight: FontWeight.bold)),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }

  Widget _buildProductListSection(
      BuildContext context, String title, List<dynamic> items) {
    // Determine item type for formatting
    bool isInput = items is List<TransformationInput>;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title,
            style: Theme.of(context)
                .textTheme
                .titleLarge), // Keep section title as passed
        SizedBox(height: Sizes.height_8),
        if (items.isEmpty)
          const Text('لا توجد عناصر.') // Arabic Empty State
        else
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: items.length,
            itemBuilder: (context, index) {
              final item = items[index];
              String productName = '';
              double quantity = 0;
              double costPrice = 0;

              if (isInput && item is TransformationInput) {
                productName = item.productName;
                quantity = item.quantity;
                costPrice = item.costPrice;
              } else if (!isInput && item is TransformationOutput) {
                productName = item.productName;
                quantity = item.quantity;
                costPrice = item.costPrice;
              }

              return Card(
                margin: EdgeInsets.only(bottom: Sizes.paddingAll_8),
                child: Padding(
                  padding: EdgeInsets.all(Sizes.paddingAll_12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(productName,
                          style: Theme.of(context).textTheme.titleMedium),
                      SizedBox(height: Sizes.height_4),
                      Text(
                          'الكمية: ${numberFormatter.format(quantity)}'), // Arabic Label
                      // Use numberFormatter instead of currencyFormatter
                      Text(
                          'سعر التكلفة: ${numberFormatter.format(costPrice)}'), // Arabic Label
                    ],
                  ),
                ),
              );
            },
          ),
      ],
    );
  }
}
