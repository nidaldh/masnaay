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
  // Helper function to get status configuration (color, text, icon)
  Map<String, dynamic> _getStatusConfig(BuildContext context, String? status) {
    status ??= 'unknown'; // Handle null status
    final Map<String, Map<String, dynamic>> statusConfigMap = {
      'completed': {
        'text': 'مكتمل', // Arabic: Completed
        'color': Colors.green,
        'icon': Icons.check_circle_outline // Using outline for consistency
      },
      'pending': {
        'text': 'قيد الانتظار', // Arabic: Pending
        'color': Colors.orangeAccent, // Slightly different orange
        'icon': Icons.hourglass_empty
      },
      'failed': {
        'text': 'فشل', // Arabic: Failed
        'color': Theme.of(context).colorScheme.error,
        'icon': Icons.error_outline // Using outline
      },
      'unknown': {
        'text': 'غير معروف', // Arabic: Unknown
        'color': Colors.grey.shade600,
        'icon': Icons.help_outline
      },
    };
    return statusConfigMap[status.toLowerCase()] ?? statusConfigMap['unknown']!;
  }

  // Helper function to build the status badge UI
  Widget _buildStatusBadge(BuildContext context, String? status) {
    final config = _getStatusConfig(context, status); // Use the helper
    final Color color = config['color'];
    final String text = config['text'];

    return Container(
      padding: EdgeInsets.symmetric(
          horizontal: Sizes.paddingAll_8, vertical: Sizes.paddingAll_8 / 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.15), // Slightly more visible background
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min, // Important to keep the badge tight
        children: [
          Container(
            // Small status indicator dot
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
            ),
          ),
          SizedBox(width: Sizes.paddingAll_8 / 2),
          Text(
            text,
            style: TextStyle(
              fontSize: 12,
              color: color
                  .withOpacity(0.9), // Slightly less intense color for text
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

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
            // Enhanced Error State
            return Center(
              child: Padding(
                padding:
                    EdgeInsets.all(Sizes.paddingAll_16), // Consistent padding
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.error_outline,
                      color: Theme.of(context).colorScheme.error,
                      size: 60,
                    ),
                    SizedBox(height: Sizes.paddingAll_16),
                    Text(
                      'حدث خطأ', // Arabic: An error occurred
                      style: Theme.of(context)
                          .textTheme
                          .headlineSmall
                          ?.copyWith(
                              color: Theme.of(context).colorScheme.error,
                              fontWeight: FontWeight.w600),
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(height: Sizes.paddingAll_8),
                    Text(
                      'لم نتمكن من تحميل التحويلات. يرجى المحاولة مرة أخرى.\n(${provider.error})', // Arabic: We couldn't load the transformations. Please try again.
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Theme.of(context).hintColor,
                          ),
                    ),
                    SizedBox(height: Sizes.paddingAll_16),
                    ElevatedButton.icon(
                      icon: const Icon(Icons.refresh),
                      label: const Text('إعادة المحاولة'), // Arabic: Retry
                      onPressed: () =>
                          Provider.of<ProductTransformationProvider>(context,
                                  listen: false)
                              .fetchTransformations(),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Theme.of(context).colorScheme.error,
                        foregroundColor: Theme.of(context).colorScheme.onError,
                      ),
                    )
                  ],
                ),
              ),
            );
          }

          if (provider.transformations.isEmpty) {
            // Enhanced Empty State
            return Center(
              child: Padding(
                padding:
                    EdgeInsets.all(Sizes.paddingAll_16), // Increased padding
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    // Optional: Add an illustration or icon
                    // Image.asset('assets/image/empty_box.png', height: 120), // Example asset
                    Icon(Icons.inventory_2_outlined,
                        size: 80,
                        color: Theme.of(context).hintColor.withOpacity(0.6)),
                    SizedBox(height: Sizes.paddingAll_16),
                    Text(
                      'لا توجد تحويلات حتى الآن', // Arabic: No transformations yet
                      style: Theme.of(context)
                          .textTheme
                          .headlineSmall
                          ?.copyWith(fontWeight: FontWeight.w600),
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(height: Sizes.paddingAll_8),
                    Text(
                      'اضغط على زر الإضافة (+) لإنشاء أول تحويلة.', // Arabic: Press the add button (+) to create the first transformation.
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Theme.of(context).hintColor,
                          ),
                    ),
                  ],
                ),
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: () => provider.fetchTransformations(),
            child: ListView.builder(
              padding: EdgeInsets.all(
                  Sizes.paddingAll_8 / 2), // Use paddingAll_8 and remove const
              itemCount: provider.transformations.length,
              itemBuilder: (context, index) {
                final transformation = provider.transformations[index];
                // Get status config for icon and color consistency
                final status = transformation.status ?? 'unknown';
                final config = _getStatusConfig(context, status);
                final Color statusColor = config['color'];
                final IconData statusIcon = config['icon'];

                return Card(
                  elevation: 2, // Add some elevation
                  margin: EdgeInsets.symmetric(
                      vertical: Sizes.paddingAll_8 / 2, // Adjusted margin
                      horizontal: Sizes.paddingAll_8 / 4),
                  shape: RoundedRectangleBorder(
                    // Add rounded corners
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: ListTile(
                    leading: Icon(
                      // Add leading status icon
                      statusIcon,
                      color: statusColor,
                      size: 28,
                    ),
                    title: Text(
                      'تحويل رقم ${transformation.id}', // Arabic Title
                      style: Theme.of(context)
                          .textTheme
                          .titleMedium
                          ?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Column(
                      // Use Column for better layout
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(height: Sizes.paddingAll_8 / 4),
                        Text(
                            'التاريخ: ${dateFormatter.format(transformation.transformationDate)}'), // Arabic Date
                        // Add other relevant details if available in the model
                        // e.g., Text('من مخزن: ${transformation.fromWarehouseName ?? 'N/A'}'),
                        // e.g., Text('إلى مخزن: ${transformation.toWarehouseName ?? 'N/A'}'),
                        SizedBox(height: Sizes.paddingAll_8 / 4),
                        _buildStatusBadge(context,
                            transformation.status), // Use the status badge
                      ],
                    ),
                    trailing:
                        const Icon(Icons.chevron_left), // RTL friendly icon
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
