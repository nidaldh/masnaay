import 'package:flutter/material.dart';
import 'package:mahaly/models/return/return_model.dart';
import 'package:mahaly/utils/sizes.dart';

class ReturnTypeSelector extends StatelessWidget {
  final ReturnType selectedType;
  final Function(ReturnType) onTypeChanged;
  final bool enabled;

  const ReturnTypeSelector({
    super.key,
    required this.selectedType,
    required this.onTypeChanged,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Sizes.radius_10),
      ),
      child: Padding(
        padding: EdgeInsets.all(Sizes.paddingAll_16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'نوع المرتجع',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: theme.primaryColorDark,
              ),
            ),
            SizedBox(height: Sizes.height_12),
            Row(
              children: [
                Expanded(
                  child: _buildTypeOption(
                    context: context,
                    type: ReturnType.customer,
                    title: 'مرتجع عميل',
                    subtitle: 'العميل يرجع منتجات للمتجر',
                    icon: Icons.person_remove,
                    isSelected: selectedType == ReturnType.customer,
                  ),
                ),
                SizedBox(width: Sizes.width_12),
                Expanded(
                  child: _buildTypeOption(
                    context: context,
                    type: ReturnType.vendor,
                    title: 'مرتجع مورد',
                    subtitle: 'المتجر يرجع منتجات للمورد',
                    icon: Icons.business_center,
                    isSelected: selectedType == ReturnType.vendor,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTypeOption({
    required BuildContext context,
    required ReturnType type,
    required String title,
    required String subtitle,
    required IconData icon,
    required bool isSelected,
  }) {
    final theme = Theme.of(context);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(Sizes.radius_8),
        onTap: enabled ? () => onTypeChanged(type) : null,
        child: Container(
          padding: EdgeInsets.all(Sizes.paddingAll_12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(Sizes.radius_8),
            border: Border.all(
              color: isSelected ? theme.primaryColor : theme.dividerColor,
              width: isSelected ? 2 : 1,
            ),
            color: isSelected
                ? theme.primaryColor.withOpacity(0.1)
                : Colors.transparent,
          ),
          child: Column(
            children: [
              Icon(
                icon,
                size: 32,
                color: isSelected
                    ? theme.primaryColor
                    : theme.iconTheme.color?.withOpacity(0.7),
              ),
              SizedBox(height: Sizes.height_8),
              Text(
                title,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: isSelected
                      ? theme.primaryColor
                      : theme.textTheme.titleSmall?.color,
                ),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: Sizes.height_4),
              Text(
                subtitle,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: isSelected
                      ? theme.primaryColor.withOpacity(0.8)
                      : theme.textTheme.bodySmall?.color?.withOpacity(0.7),
                ),
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
