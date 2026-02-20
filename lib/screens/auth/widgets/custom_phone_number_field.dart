import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:mahaly/auth_provider.dart';
import 'package:mahaly/providers/app_config_provider.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:provider/provider.dart';

class CustomPhoneNumberField extends StatelessWidget {
  final String? errorText;

  const CustomPhoneNumberField({super.key, this.errorText});

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    final showWhatsappIcon =
        context.watch<AppConfigProvider>().showWhatsappIcon;

    return Container(
      padding: EdgeInsets.symmetric(
          horizontal: Sizes.width_12, vertical: Sizes.height_4),
      decoration: BoxDecoration(
        border: Border.all(
          color: errorText != null ? colorScheme.error : colorScheme.outline,
        ),
        borderRadius: BorderRadius.circular(Sizes.radius_8),
        color: colorScheme.surface,
      ),
      child: Row(
        children: [
          if (showWhatsappIcon)
            Row(
              children: [
                Image.asset(
                  'assets/image/whatsapp.webp',
                  width: Sizes.width_24,
                  height: Sizes.height_24,
                ),
                SizedBox(width: Sizes.width_8),
              ],
            ),
          Expanded(
            child: TextFormField(
              controller: authProvider.phoneNumberController,
              keyboardType: TextInputType.phone,
              style: textTheme.bodyLarge,
              decoration: InputDecoration(
                border: InputBorder.none,
                labelText: showWhatsappIcon
                    ? 'auth.fields.whatsapp_number'.tr()
                    : 'auth.fields.phone_number'.tr(),
                labelStyle: textTheme.bodyMedium?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
                contentPadding: EdgeInsets.zero,
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'auth.validation.phone_required'.tr();
                }
                return null;
              },
            ),
          ),
          DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: authProvider.countryCode,
              style: textTheme.bodyLarge,
              items: <String>['970', '972'].map((String value) {
                return DropdownMenuItem<String>(
                  value: value,
                  child: Text(value),
                );
              }).toList(),
              onChanged: (String? newValue) {
                if (newValue != null) {
                  authProvider.setCountryCode(newValue);
                }
              },
            ),
          ),
        ],
      ),
    );
  }
}
