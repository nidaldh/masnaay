import 'package:flutter/material.dart';
import 'package:mahaly/models/transformation/product_transformation.dart';
import 'package:mahaly/providers/product_transformation_provider.dart';
import 'package:mahaly/screens/base_screen.dart';
import 'package:mahaly/screens/transformations/create_transformation_screen.dart';
import 'package:mahaly/screens/transformations/transformation_detail_screen.dart';
import 'package:mahaly/utils/date_formatter.dart'; // For date formatting
import 'package:mahaly/utils/sizes.dart'; // For padding/margins
import 'package:provider/provider.dart';

class TransformationListScreen extends StatefulWidget {
  const TransformationListScreen({super.key});

  @override
  State<TransformationListScreen> createState() =>
      _TransformationListScreenState();
}

class _TransformationListScreenState extends State<TransformationListScreen> {
  @override
  void initState() {
    super.initState();
    // Fetch transformations when the screen loads, without blocking build
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<ProductTransformationProvider>(context, listen: false)
          .fetchTransformations();
    });
  }

  @override
  Widget build(BuildContext context) {
    return BaseScreen(
      title: 'تحويلات المنتجات', // Arabic Title
      body: Consumer<ProductTransformationProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading && provider.transformations.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }

          if (provider.error != null && provider.transformations.isEmpty) {
            return Center(
              child: Padding(
                padding: EdgeInsets.all(
                    Sizes.paddingAll_8), // Use paddingAll_8 and remove const
                child: Text(
                  'خطأ في تحميل التحويلات: ${provider.error}', // Arabic Error
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ),
            );
          }

          if (provider.transformations.isEmpty) {
            return const Center(
                child:
                    Text('لم يتم العثور على تحويلات.')); // Arabic Empty State
          }

          return RefreshIndicator(
            onRefresh: () => provider.fetchTransformations(),
            child: ListView.builder(
              padding: EdgeInsets.all(
                  Sizes.paddingAll_8 / 2), // Use paddingAll_8 and remove const
              itemCount: provider.transformations.length,
              itemBuilder: (context, index) {
                final transformation = provider.transformations[index];
                return Card(
                  margin: EdgeInsets.symmetric(
                      vertical: Sizes.paddingAll_8 /
                          4), // Use paddingAll_8 and remove const
                  child: ListTile(
                    title:
                        Text('تحويل رقم ${transformation.id}'), // Arabic Title
                    subtitle: Text(
                        'التاريخ: ${dateFormatter.format(transformation.transformationDate)}\nالحالة: ${transformation.status ?? 'غير متاح'}'), // Arabic Subtitle
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => TransformationDetailScreen(
                              transformationId: transformation.id),
                        ),
                      );
                      // TODO: Consider if detail screen needs to refetch or if data can be passed
                    },
                  ),
                );
              },
            ),
          );
        },
      ),
      // Use floatingActionButtons and wrap the FAB in a list
      floatingActionButtons: [
        FloatingActionButton(
          onPressed: () async {
            // Navigate and refetch list if creation was successful
            final result = await Navigator.push<bool>(
              context,
              MaterialPageRoute(
                  builder: (context) => const CreateTransformationScreen()),
            );
            if (result == true && mounted) {
              // No need to explicitly call fetchTransformations here
              // as the provider handles refetching after successful creation.
              // Provider.of<ProductTransformationProvider>(context, listen: false).fetchTransformations();
            }
          },
          child: const Icon(Icons.add),
        ),
      ],
    );
  }
}
