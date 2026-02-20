import 'package:flutter/material.dart';

class AccessDeniedScreenPlaceholder extends StatelessWidget {
  const AccessDeniedScreenPlaceholder({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 50, color: Colors.red),
            SizedBox(height: 16),
            Text(
              'Access Denied',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 8),
            Text(
              'You do not have the required permissions to view this page.',
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 8),
            Text(
              '(Placeholder Screen - Full screen will be implemented later)',
              style: TextStyle(fontSize: 12, fontStyle: FontStyle.italic),
            ),
          ],
        ),
      ),
    );
  }
}
