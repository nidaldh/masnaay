import 'package:flutter/material.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/widgets/customized_input_field.dart';

class BalanceInput extends StatelessWidget {
  final TextEditingController balanceController;
  final bool isCredit;
  final String? balanceError;
  final void Function(bool?) onCreditChanged;
  final bool showLabel;

  const BalanceInput({
    super.key,
    required this.balanceController,
    required this.isCredit,
    required this.onCreditChanged,
    this.balanceError,
    this.showLabel = true,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (showLabel)
          Text(
            'الرصيد الافتتاحي',
            style: TextStyle(
                fontWeight: FontWeight.w600, fontSize: Sizes.textSize_16),
          ),
        if (showLabel) SizedBox(height: Sizes.height_8),
        Row(
          children: [
            Expanded(
              child: CustomizedInputField(
                controller: balanceController,
                labelText: 'الرصيد الافتتاحي',
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                errorText: balanceError,
              ),
            ),
            SizedBox(width: Sizes.width_16),
            Expanded(
              child: Row(
                children: [
                  Expanded(
                    child: RadioListTile<bool>(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('لهم'),
                      value: true,
                      groupValue: isCredit,
                      onChanged: onCreditChanged,
                    ),
                  ),
                  Expanded(
                    child: RadioListTile<bool>(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('عليهم'),
                      value: false,
                      groupValue: isCredit,
                      onChanged: onCreditChanged,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }
}
