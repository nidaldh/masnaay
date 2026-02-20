import 'package:flutter/material.dart';
import 'package:mahaly/utils/sizes.dart';

class DashboardErrorView extends StatelessWidget {
  final String errorMessage;
  final VoidCallback onRetry;

  const DashboardErrorView({
    super.key,
    required this.errorMessage,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        padding: EdgeInsets.all(Sizes.paddingAll_24),
        constraints: BoxConstraints(maxWidth: 500),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: EdgeInsets.all(Sizes.paddingAll_16),
              decoration: BoxDecoration(
                color: Colors.red.shade50,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.error_outline,
                color: Colors.red.shade700,
                size: Sizes.iconSize_60,
              ),
            ),
            SizedBox(height: Sizes.height_24),
            Text(
              'حدث خطأ',
              style: TextStyle(
                fontSize: Sizes.textSize_24,
                fontWeight: FontWeight.bold,
                color: Colors.red.shade700,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: Sizes.height_12),
            Text(
              errorMessage,
              style: TextStyle(
                fontSize: Sizes.textSize_16,
                color: Colors.black87,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: Sizes.height_32),
            ElevatedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text('إعادة المحاولة'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red.shade700,
                foregroundColor: Colors.white,
                padding: EdgeInsets.symmetric(
                  horizontal: Sizes.horizontal_25,
                  vertical: Sizes.vertical_12,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(Sizes.radius_10),
                ),
                elevation: Sizes.elevation_3,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
