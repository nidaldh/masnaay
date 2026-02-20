import 'package:flutter/material.dart';
import 'package:mahaly/models/check_model.dart';
import 'package:mahaly/utils/sizes.dart';
import 'check_detail_row.dart';

class CheckInfoCard extends StatelessWidget {
  final CheckModel check;
  final Widget? dueDateEditor;
  final Widget? actionButtons;
  final String customerLabel;
  final String vendorLabel;

  const CheckInfoCard({
    super.key,
    required this.check,
    this.dueDateEditor,
    this.actionButtons,
    required this.customerLabel,
    required this.vendorLabel,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(
        horizontal: Sizes.paddingAll_16,
        vertical: Sizes.paddingAll_12,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(Sizes.radius_10),
          bottomRight: Radius.circular(Sizes.radius_10),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CheckDetailRow(label: 'رقم الشيك', value: check.checkNumber),
          CheckDetailRow(label: 'المصدر', value: check.issuerName),
          CheckDetailRow(label: 'البنك', value: check.bank?.nameAr),
          CheckDetailRow(label: customerLabel, value: check.customer),
          CheckDetailRow(label: vendorLabel, value: check.vendor),
          if (dueDateEditor != null) dueDateEditor!,
          if (actionButtons != null) actionButtons!,
        ],
      ),
    );
  }
}
