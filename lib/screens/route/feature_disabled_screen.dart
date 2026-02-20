import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:mahaly/utils/sizes.dart';

class FeatureDisabledScreen extends StatelessWidget {
  final String featureName;

  const FeatureDisabledScreen({
    super.key,
    required this.featureName,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('الميزة غير مفعلة'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => kIsWeb
              ? Navigator.of(context).pushReplacementNamed('/home')
              : Navigator.of(context).pop(),
        ),
      ),
      body: Center(
        child: Padding(
          padding: EdgeInsets.all(Sizes.paddingAll_20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.lock_outline,
                size: Sizes.iconSize_64,
                color: Colors.grey,
              ),
              SizedBox(height: Sizes.height_24),
              Text(
                'ميزة $featureName غير مفعلة',
                style: Theme.of(context).textTheme.headlineSmall,
                textAlign: TextAlign.center,
              ),
              SizedBox(height: Sizes.height_16),
              const Text(
                'يرجى التواصل مع المسؤول لتفعيل هذه الميزة',
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.grey,
                ),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: Sizes.height_24),
              ElevatedButton(
                onPressed: () => kIsWeb
                    ? Navigator.of(context).pushReplacementNamed('/home')
                    : Navigator.of(context).pop(),
                child: const Text('رجوع'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
