import 'package:flutter/material.dart';
import 'package:mahaly/models/contact_model.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:easy_localization/easy_localization.dart';

class ContactTypeSelector extends StatelessWidget {
  final ContactType selectedType;
  final Function(ContactType) onTypeChanged;
  final bool customersEnabled;
  final bool vendorsEnabled;

  const ContactTypeSelector({
    super.key,
    required this.selectedType,
    required this.onTypeChanged,
    required this.customersEnabled,
    required this.vendorsEnabled,
  });

  @override
  Widget build(BuildContext context) {
    // Hide the selector if only one contact type is enabled
    if (!customersEnabled || !vendorsEnabled) {
      return const SizedBox.shrink();
    }

    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(Sizes.radius_12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(5),
            blurRadius: Sizes.blurRadius_10,
            offset: Offset(0, Sizes.offset_2),
          ),
        ],
      ),
      padding: EdgeInsets.all(Sizes.paddingAll_16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'contactType'.tr(),
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: colorScheme.primary,
            ),
          ),
          SizedBox(height: Sizes.height_12),
          Row(
            children: [
              Expanded(
                child: _buildTypeCard(
                  context,
                  ContactType.customer,
                  'customers'.tr(),
                  Icons.people,
                  colorScheme.primary,
                ),
              ),
              SizedBox(width: Sizes.width_12),
              Expanded(
                child: _buildTypeCard(
                  context,
                  ContactType.vendor,
                  'vendors'.tr(),
                  Icons.business,
                  colorScheme.secondary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTypeCard(
    BuildContext context,
    ContactType type,
    String label,
    IconData icon,
    Color color,
  ) {
    final theme = Theme.of(context);
    final isSelected = selectedType == type;

    return GestureDetector(
      onTap: () => onTypeChanged(type),
      child: Container(
        padding: EdgeInsets.all(Sizes.paddingAll_16),
        decoration: BoxDecoration(
          color: isSelected ? color.withAlpha(20) : theme.colorScheme.surface,
          borderRadius: BorderRadius.circular(Sizes.radius_10),
          border: Border.all(
            color: isSelected ? color : theme.colorScheme.outline.withAlpha(30),
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Column(
          children: [
            Icon(
              icon,
              color: isSelected
                  ? color
                  : theme.colorScheme.onSurface.withAlpha(60),
              size: 32,
            ),
            SizedBox(height: Sizes.height_8),
            Text(
              label,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                color: isSelected ? color : theme.colorScheme.onSurface,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
