import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

final dateFormatter = DateFormat('yyyy-MM-dd', 'en_US');

Future<DateTime?> showAppDatePicker(
  BuildContext context, {
  initDate,
  canBeFuture,
}) async {
  return showDatePicker(
    context: context,
    initialDate: initDate ?? DateTime.now(),
    firstDate: DateTime(2024),
    lastDate: canBeFuture == true
        ? DateTime.now().add(Duration(days: 365 * 8))
        : DateTime.now(),
    locale: const Locale('en', 'US'),
  );
}
