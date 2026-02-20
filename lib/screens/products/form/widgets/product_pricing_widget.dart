import 'package:flutter/material.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/utils/user_manager.dart';
import 'package:mahaly/widgets/customized_input_field.dart';
import 'package:mahaly/screens/products/form/widgets/product_form_common.dart';
import 'package:easy_localization/easy_localization.dart';

class ProductPricingWidget extends StatelessWidget {
  final TextEditingController salePriceController;
  final TextEditingController costPriceController;
  final TextEditingController? reservationPriceController;
  final Map<String, dynamic> errors;
  final Function(Function) setState;
  final bool isDesktop;
  final bool canViewPrice;
  final bool canViewCost;

  const ProductPricingWidget({
    super.key,
    required this.salePriceController,
    required this.costPriceController,
    this.reservationPriceController,
    required this.errors,
    required this.setState,
    this.isDesktop = false,
    required this.canViewPrice,
    required this.canViewCost,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final store = UserManager.store;
    final showReservationField = store?.enableReservation == true;

    return ProductFormCommon.buildCard(
      colorScheme: colorScheme,
      isDesktop: isDesktop,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ProductFormCommon.buildSectionHeader(
            context: context,
            title: 'pricing'.tr(),
            colorScheme: colorScheme,
            icon: Icons.attach_money,
            isDesktop: isDesktop,
          ),
          SizedBox(height: Sizes.height_16),
          _buildPriceFields(context, colorScheme),
          if (showReservationField) ...[
            SizedBox(height: Sizes.height_16),
            CustomizedInputField(
              labelText: 'reservationPrice'.tr(),
              errorText: errors['reservationPrice'],
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              controller: reservationPriceController,
              hintText: '0.00',
              onChanged: (value) => setState(() {}),
            ),
          ],
          if (canViewPrice && canViewCost) ...[
            SizedBox(height: Sizes.height_10),
            _buildProfitMarginIndicator(context, theme, colorScheme),
          ],
        ],
      ),
    );
  }

  Widget _buildPriceFields(BuildContext context, ColorScheme colorScheme) {
    final priceFields = <Widget>[];

    if (canViewPrice) {
      priceFields.add(
        isDesktop
            ? Expanded(
                child: CustomizedInputField(
                  labelText: 'salePrice'.tr(),
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  controller: salePriceController,
                  errorText: errors['salePrice'],
                  hintText: '0.00',
                  onChanged: (value) => setState(() {}),
                ),
              )
            : CustomizedInputField(
                labelText: 'salePrice'.tr(),
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                controller: salePriceController,
                errorText: errors['salePrice'],
                hintText: '0.00',
                onChanged: (value) => setState(() {}),
              ),
      );
    }

    if (canViewCost) {
      if (priceFields.isNotEmpty) {
        priceFields.add(SizedBox(width: Sizes.width_16));
      }
      priceFields.add(
        isDesktop
            ? Expanded(
                child: CustomizedInputField(
                  labelText: 'costPrice'.tr(),
                  errorText: errors['costPrice'],
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  controller: costPriceController,
                  hintText: '0.00',
                  onChanged: (value) => setState(() {}),
                ),
              )
            : CustomizedInputField(
                labelText: 'costPrice'.tr(),
                errorText: errors['costPrice'],
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                controller: costPriceController,
                hintText: '0.00',
                onChanged: (value) => setState(() {}),
              ),
      );
    }

    if (priceFields.isEmpty) {
      return const SizedBox.shrink();
    }

    if (isDesktop) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: priceFields,
      );
    } else {
      return Column(
        children: priceFields.map((field) {
          if (field is SizedBox) return field;
          return Padding(
            padding: EdgeInsets.only(bottom: Sizes.paddingAll_12),
            child: field,
          );
        }).toList(),
      );
    }
  }

  Widget _buildProfitMarginIndicator(
      BuildContext context, ThemeData theme, ColorScheme colorScheme) {
    final salePrice = double.tryParse(salePriceController.text) ?? 0;
    final costPrice = double.tryParse(costPriceController.text) ?? 0;

    if (salePrice <= 0 || costPrice <= 0) {
      return const SizedBox.shrink();
    }

    final profit = salePrice - costPrice;
    final margin = costPrice > 0 ? (profit / salePrice) * 100 : 0;
    Color marginColor = Colors.green.shade400;
    if (margin < 10) {
      marginColor = Colors.red.shade400;
    } else if (margin < 20) {
      marginColor = Colors.orange.shade400;
    }

    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      margin: EdgeInsets.only(top: Sizes.paddingAll_10),
      padding: EdgeInsets.symmetric(
        horizontal: Sizes.paddingAll_12,
        vertical: Sizes.paddingAll_8,
      ),
      decoration: BoxDecoration(
        color: marginColor.withAlpha(10),
        borderRadius: BorderRadius.circular(Sizes.radius_8),
        border: Border.all(color: marginColor.withAlpha(50)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            margin < 10 ? Icons.warning : Icons.check_circle,
            size: Sizes.iconSize_16,
            color: marginColor,
          ),
          SizedBox(width: Sizes.width_8),
          Text(
            '${'profitMargin'.tr()}: ${margin.toStringAsFixed(1)}%',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w500,
                  color: marginColor,
                ),
          ),
        ],
      ),
    );
  }
}
