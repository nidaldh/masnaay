import 'package:flutter/material.dart';
import 'package:mahaly/utils/number_formatter.dart';
import 'package:mahaly/utils/sizes.dart';

class ChecksGroupCard extends StatelessWidget {
  final String groupTitle;
  final num totalAmount;
  final Widget expansionList;
  final String totalForGroupLabel;

  const ChecksGroupCard({
    super.key,
    required this.groupTitle,
    required this.totalAmount,
    required this.expansionList,
    required this.totalForGroupLabel,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.only(bottom: Sizes.paddingAll_16),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Sizes.radius_10),
      ),
      child: Padding(
        padding: EdgeInsets.all(Sizes.paddingAll_12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  groupTitle,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: Theme.of(context).primaryColorDark,
                      ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.green.shade50,
                    borderRadius: BorderRadius.circular(Sizes.radius_10),
                  ),
                  child: Text(
                    '$totalForGroupLabel: ${numberFormatter.format(totalAmount)}',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: Colors.green[700],
                        ),
                  ),
                ),
              ],
            ),
            SizedBox(height: Sizes.height_10),
            expansionList,
          ],
        ),
      ),
    );
  }
}
