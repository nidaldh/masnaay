import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:mahaly/utils/localization_service.dart';

class LanguageSwitcher extends StatelessWidget {
  const LanguageSwitcher({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final currentLocale = context.locale;
    final isArabic = currentLocale.languageCode == 'ar';

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        TextButton.icon(
          onPressed: isArabic
              ? null
              : () => LocalizationService.changeLanguage(context, 'ar', 'SA'),
          icon: const Text('🇸🇦'),
          label: const Text('العربية'),
          style: TextButton.styleFrom(
            backgroundColor:
                isArabic ? Colors.grey.shade200 : Colors.transparent,
          ),
        ),
        const SizedBox(width: 8),
        TextButton.icon(
          onPressed: isArabic
              ? () => LocalizationService.changeLanguage(context, 'en', 'US')
              : null,
          icon: const Text('🇺🇸'),
          label: const Text('English'),
          style: TextButton.styleFrom(
            backgroundColor:
                !isArabic ? Colors.grey.shade200 : Colors.transparent,
          ),
        ),
      ],
    );
  }
}
