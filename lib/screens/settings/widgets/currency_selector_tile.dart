import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:mahaly/utils/number_formatter.dart';
import 'package:mahaly/utils/sizes.dart';

class CurrencySelectorTile extends StatefulWidget {
  const CurrencySelectorTile({super.key});

  @override
  State<CurrencySelectorTile> createState() => _CurrencySelectorTileState();
}

class _CurrencySelectorTileState extends State<CurrencySelectorTile> {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final items = <AppCurrency>[
      AppCurrency.nis,
      AppCurrency.usd,
      AppCurrency.jod,
    ];

    String labelFor(AppCurrency c) {
      switch (c) {
        case AppCurrency.nis:
          return 'currencyNIS'.tr();
        case AppCurrency.usd:
          return 'currencyUSD'.tr();
        case AppCurrency.jod:
          return 'currencyJOD'.tr();
      }
    }

    return Card(
      elevation: Sizes.elevation_2,
      margin: EdgeInsets.symmetric(vertical: Sizes.paddingAll_8.h),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Sizes.radius_8.r),
      ),
      child: ListTile(
        leading: Icon(
          Icons.payments_outlined,
          color: theme.colorScheme.primary,
          size: Sizes.iconSize_24.sp,
        ),
        title: Text(
          'currency'.tr(),
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w500,
          ),
        ),
        subtitle: Text(
          'selectYourPreferredCurrency'.tr(),
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        trailing: DropdownButton<AppCurrency>(
          value: CurrencyManager.activeCurrency,
          items: items
              .map((c) => DropdownMenuItem<AppCurrency>(
                    value: c,
                    child: Text(
                      labelFor(c),
                      style: theme.textTheme.bodyMedium,
                    ),
                  ))
              .toList(),
          onChanged: (c) async {
            if (c == null) return;
            await CurrencyManager.setCurrency(c);
            if (mounted) setState(() {});
          },
          underline: const SizedBox.shrink(),
        ),
      ),
    );
  }
}
