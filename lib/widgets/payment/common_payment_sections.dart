import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:mahaly/const/app_permissions.dart';
import 'package:mahaly/models/contact_model.dart';
import 'package:mahaly/models/vendor/payment_model.dart';
import 'package:mahaly/providers/base_payment_provider.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/widgets/common/contact_autocomplete.dart';
import 'package:mahaly/widgets/common/protected_widget.dart';
import 'package:provider/provider.dart';

/// Common payment sections and components shared between desktop and mobile layouts
class CommonPaymentSections {
  /// Builds payment direction toggle
  static Widget buildPaymentDirectionToggle(
    ThemeData theme,
    BasePaymentProvider provider,
  ) {
    final isReceive = provider.paymentDirection == PaymentDirection.receive;

    // Mobile version uses Card wrapper
    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Sizes.radius_10),
      ),
      margin: EdgeInsets.zero,
      child: Padding(
        padding: EdgeInsets.all(Sizes.paddingAll_12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: ProtectedWidget(
                    permissionKey: AppPermissions.actionPaymentReceiveCreate,
                    child: _buildDirectionOption(
                      theme,
                      title: "receive".tr(),
                      icon: Icons.arrow_downward,
                      isSelected: isReceive,
                      onTap: () {
                        provider.paymentDirection = PaymentDirection.receive;
                        provider.notifyListeners();
                      },
                    ),
                  ),
                ),
                SizedBox(width: Sizes.paddingAll_10),
                Expanded(
                  child: ProtectedWidget(
                    permissionKey: AppPermissions.actionPaymentPayCreate,
                    child: _buildDirectionOption(
                      theme,
                      title: 'pay'.tr(),
                      icon: Icons.arrow_upward,
                      isSelected: !isReceive,
                      onTap: () {
                        provider.paymentDirection = PaymentDirection.pay;
                        provider.notifyListeners();
                      },
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// Builds contact selection section
  static Widget buildContactSelection(
    BuildContext context,
    BasePaymentProvider provider,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Selector<BasePaymentProvider, ContactModel?>(
          selector: (_, p) => p.selectedContact,
          builder: (context, selectedContact, child) {
            return ContactAutocomplete(
              contactTypeToAdd: ContactType.customer,
              selectedContact: selectedContact,
              onContactSelected: (contact) {
                provider.selectedContact = contact;
                provider.notifyListeners();
              },
              labelText: 'اسم جهة الاتصال',
              hintText: 'ابحث عن اسم جهة الاتصال',
            );
          },
        ),
      ],
    );
  }

  /// Builds error messages section
  static Widget buildErrorMessages(
    ThemeData theme,
    String? errorMessages,
  ) {
    if (errorMessages == null || errorMessages.isEmpty) {
      return const SizedBox.shrink();
    }

    return Container(
      padding: EdgeInsets.all(Sizes.paddingAll_12),
      margin: EdgeInsets.only(bottom: Sizes.paddingAll_15),
      decoration: BoxDecoration(
        color: theme.colorScheme.error.withOpacity(0.1),
        borderRadius: BorderRadius.circular(Sizes.radius_10),
        border: Border.all(
          color: theme.colorScheme.error,
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.error_outline,
                color: theme.colorScheme.error,
                size: 20,
              ),
              SizedBox(width: Sizes.paddingAll_8),
              Text(
                'خطأ في البيانات',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: theme.colorScheme.error,
                ),
              ),
            ],
          ),
          SizedBox(height: Sizes.paddingAll_8),
          Text(
            errorMessages,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.error,
            ),
          ),
        ],
      ),
    );
  }

  /// Builds contact info card
  static Widget buildContactInfoCard(
    ContactModel contact,
    BuildContext context,
  ) {
    final theme = Theme.of(context);

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: EdgeInsets.all(Sizes.paddingAll_12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              contact.name,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: Sizes.height_4),
            if (contact.phone.isNotEmpty)
              Text('رقم الهاتف: ${contact.phone}',
                  style: theme.textTheme.bodyMedium),
            if (contact.cityName != null && contact.cityName!.isNotEmpty)
              Text('المدينة: ${contact.cityName}',
                  style: theme.textTheme.bodyMedium),
            if (contact.address != null && contact.address!.isNotEmpty)
              Text('العنوان: ${contact.address}',
                  style: theme.textTheme.bodyMedium),
          ],
        ),
      ),
    );
  }

  /// Common method to build a payment direction option button
  static Widget _buildDirectionOption(
    ThemeData theme, {
    required String title,
    required IconData icon,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(Sizes.radius_10),
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: Sizes.paddingAll_12,
          vertical: Sizes.paddingAll_16,
        ),
        decoration: BoxDecoration(
          color: isSelected
              ? theme.colorScheme.secondary.withOpacity(0.2)
              : theme.cardColor,
          borderRadius: BorderRadius.circular(Sizes.radius_10),
          border: Border.all(
            color:
                isSelected ? theme.colorScheme.secondary : theme.dividerColor,
            width: 2,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              color: isSelected
                  ? theme.colorScheme.secondary
                  : theme.primaryColorDark.withOpacity(0.6),
              size: 24,
            ),
            SizedBox(height: Sizes.paddingAll_8),
            Text(
              title,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: isSelected
                    ? theme.colorScheme.secondary
                    : theme.primaryColorDark,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
