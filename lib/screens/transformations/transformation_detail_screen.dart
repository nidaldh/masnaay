import 'package:flutter/material.dart';
import 'package:mahaly/models/transformation/product_transformation.dart';
import 'package:mahaly/screens/base_screen.dart';
import 'package:mahaly/screens/transformations/transformation_detail_desktop.dart';
import 'package:mahaly/screens/transformations/transformation_detail_mobile.dart';
import 'package:mahaly/services/transformation_api_service.dart';
import 'package:mahaly/utils/responsive/responsive_utils.dart';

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
      title: 'تفاصيل التحويل #${widget.transformationId}',
      body: FutureBuilder<ProductTransformation?>(
        future: _transformationFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(
              child: Text(
                'Error: ${snapshot.error}',
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            );
          } else if (!snapshot.hasData || snapshot.data == null) {
            return const Center(child: Text('التحويل غير موجود.'));
          }

          return ResponsiveBuilder(
            mobileBuilder: (context) => TransformationDetailMobile(
              transformation: snapshot.data!,
            ),
            desktopBuilder: (context) => TransformationDetailDesktop(
              transformation: snapshot.data!,
            ),
          );
        },
      ),
    );
  }
}
