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
    final isArabic = true;

    return BaseScreen(
      title: isArabic ? 'الصفحة غير موجودة' : 'Page Not Found',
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
              isArabic
                  ? 'الصفحة التي تبحث عنها غير موجودة'
                  : 'The page you\'re looking for doesn\'t exist',
              style: TextStyle(
                fontSize: Sizes.textSize_18,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
            if (path != null) ...[
              const SizedBox(height: 12),
              Text(
                isArabic ? 'المسار: $path' : 'Path: $path',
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
                isArabic ? 'الذهاب إلى الصفحة الرئيسية' : 'Go to Home',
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
