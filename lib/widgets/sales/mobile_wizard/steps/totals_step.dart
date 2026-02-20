import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:mahaly/providers/sales_provider.dart';
import 'package:mahaly/utils/number_formatter.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/widgets/common/date_dropdowns.dart';
import 'package:mahaly/widgets/customized_input_field.dart';

class TotalsStep extends StatefulWidget {
  final SalesProvider provider;

  const TotalsStep({
    super.key,
    required this.provider,
  });

  @override
  State<TotalsStep> createState() => _TotalsStepState();
}

class _TotalsStepState extends State<TotalsStep> {
  @override
  Widget build(BuildContext context) {
    final provider = widget.provider;

    return SingleChildScrollView(
      padding: EdgeInsets.all(Sizes.paddingAll_16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _NotesField(provider: provider),
          SizedBox(height: Sizes.height_12),
          CustomizedInputField(
            labelText: 'discount'.tr(),
            keyboardType: TextInputType.numberWithOptions(decimal: true),
            controller: provider.discountAmountController,
            icon: Icons.discount,
            onChanged: (_) => setState(() {}),
          ),
          SizedBox(height: Sizes.height_12),
          DateDropdowns(
            selectedDate: provider.selectedDate,
            onDateChanged: (date) {
              provider.setSelectedDate(date);
            },
            title: null,
            yearsInPast: 2,
            yearsInFuture: 0,
          ),
          SizedBox(height: Sizes.height_16),
          _buildSummary(context),
        ],
      ),
    );
  }

  Widget _buildSummary(BuildContext context) {
    final provider = widget.provider;
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    Widget row(String label, num value, {Color? color, FontWeight? weight}) {
      final formattedValue = numberFormatter.format(value.abs());
      final prefix = (value < 0) ? '-' : '';
      return Padding(
        padding: EdgeInsets.symmetric(vertical: Sizes.paddingAll_6),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label,
                style: textTheme.bodyMedium?.copyWith(fontWeight: weight)),
            Text('$prefix$formattedValue',
                style: textTheme.bodyMedium?.copyWith(
                  color: color ?? colorScheme.onSurface,
                  fontWeight: weight,
                )),
          ],
        ),
      );
    }

    return Container(
      padding: EdgeInsets.all(Sizes.paddingAll_12),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(Sizes.radius_12),
      ),
      child: Column(
        children: [
          row('subtotal'.tr(), provider.getTotalPrice,
              color: colorScheme.onSurfaceVariant),
          if (provider.discountAmount > 0)
            row('discount'.tr(), -provider.discountAmount,
                color: colorScheme.error),
          if (provider.netTotalPrice != provider.getTotalPrice)
            row('netTotal'.tr(), provider.netTotalPrice,
                weight: FontWeight.bold),
          if (provider.contactCredit > 0) ...[
            row('usedCredit'.tr(), -provider.contactCredit,
                color: colorScheme.error),
            row('requiredAmount'.tr(), provider.requiredAmount,
                color: colorScheme.primary, weight: FontWeight.bold),
          ],
        ],
      ),
    );
  }
}

class _NotesField extends StatelessWidget {
  final SalesProvider provider;
  const _NotesField({required this.provider});

  @override
  Widget build(BuildContext context) {
    return CustomizedInputField(
      labelText: 'notes'.tr(),
      controller: provider.noteController,
      keyboardType: TextInputType.multiline,
      maxLines: 3,
      icon: Icons.note_alt_outlined,
    );
  }
}
