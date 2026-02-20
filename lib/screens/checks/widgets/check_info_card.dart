import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:mahaly/models/check_model.dart';
import 'package:mahaly/screens/checks/widgets/check_detail_row.dart';
import 'package:mahaly/utils/sizes.dart';

class CheckInfoCard extends StatelessWidget {
  final CheckModel check;
  final Widget? dueDateEditor;
  final Widget? actionButtons;
  final String? customerLabel;
  final String? vendorLabel;

  const CheckInfoCard({
    super.key,
    required this.check,
    this.dueDateEditor,
    this.actionButtons,
    this.customerLabel,
    this.vendorLabel,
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
          CheckDetailRow(label: 'checkNumber'.tr(), value: check.checkNumber),
          CheckDetailRow(label: 'checkSource'.tr(), value: check.issuerName),
          CheckDetailRow(label: 'bank'.tr(), value: check.bank?.nameAr),
          CheckDetailRow(label: 'paidToLabel'.tr(), value: check.paidTo?.name),
          CheckDetailRow(
              label: 'receivedFromLabel'.tr(), value: check.receivedFrom?.name),
          if (dueDateEditor != null) dueDateEditor!,
          if (actionButtons != null) actionButtons!,
        ],
      ),
    );
  }
}
