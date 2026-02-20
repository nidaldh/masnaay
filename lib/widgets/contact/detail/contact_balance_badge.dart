import 'package:flutter/material.dart';
import 'package:mahaly/models/contact_model.dart';
import 'package:mahaly/utils/number_formatter.dart';
import 'package:mahaly/utils/sizes.dart';

class ContactBalanceBadge extends StatelessWidget {
  final ContactModel contact;

  const ContactBalanceBadge({
    super.key,
    required this.contact,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hasDebt = contact.hasDebit;
    late final MaterialColor balanceColor;
    if (contact.type == ContactType.vendor) {
      balanceColor = (!hasDebt) ? Colors.red : Colors.green;
    } else {
      balanceColor = (hasDebt) ? Colors.red : Colors.green;
    }
    final badge = !hasDebt ? 'لهم' : 'عليهم';

    return Container(
      padding: EdgeInsets.all(Sizes.paddingAll_2),
      decoration: BoxDecoration(
        color: balanceColor.withOpacity(0.05),
        borderRadius: BorderRadius.circular(Sizes.radius_10),
        border: Border.all(color: balanceColor.withOpacity(0.1)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '$badge : ${numberFormatter.format(contact.balance.abs())}',
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: balanceColor,
            ),
          ),
        ],
      ),
    );
  }
}
