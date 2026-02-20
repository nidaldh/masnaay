import 'package:flutter/material.dart';
import 'package:mahaly/const/router.dart';
import 'package:mahaly/screens/base_screen.dart';
import 'package:mahaly/utils/sizes.dart';

class NotFoundScreen extends StatelessWidget {
  final String? path;

  const NotFoundScreen({
    this.path,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return BaseScreen(
      title: 'الصفحة غير موجودة',
      paddingTop: true,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.error_outline,
              size: 80,
              color: Colors.red,
            ),
            const SizedBox(height: 20),
            Text(
              'الصفحة التي تبحث عنها غير موجودة',
              style: TextStyle(
                fontSize: Sizes.textSize_18,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
            if (path != null) ...[
              const SizedBox(height: 12),
              Text(
                'المسار: $path',
                style: TextStyle(
                  fontSize: Sizes.textSize_14,
                  color: Colors.grey[600],
                ),
              ),
            ],
            const SizedBox(height: 30),
            ElevatedButton(
              onPressed: () => navigateTo('/', forceGo: true),
              child: Text(
                'الذهاب إلى الصفحة الرئيسية',
                style: TextStyle(
                  fontSize: Sizes.textSize_16,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
