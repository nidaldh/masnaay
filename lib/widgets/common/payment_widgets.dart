import 'package:flutter/material.dart';
import 'package:mahaly/const/payment_type_enum.dart';

// Hide conflicting import
import 'package:mahaly/models/vendor/vendor_payment_model.dart';

import 'package:mahaly/providers/base_payment_provider.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/utils/user_manager.dart';
import 'package:mahaly/widgets/customized_input_field.dart';
import 'package:provider/provider.dart';
import '../../utils/number_formatter.dart';
import '../../widgets/payment/payment_components.dart';

class PaymentMethodOption {
  final PaymentEnum type;
  final IconData icon;
  final String label;
  final bool enabled;

  const PaymentMethodOption({
    required this.type,
    required this.icon,
    required this.label,
    this.enabled = true,
  });
}

List<PaymentMethodOption> getDefaultPaymentMethods() {
  return [
    PaymentMethodOption(
      type: PaymentEnum.cash,
      icon: Icons.money,
      label: 'نقداً',
      enabled: true,
    ),
    if (UserManager.store?.enableChecks ?? false)
      PaymentMethodOption(
        type: PaymentEnum.checks,
        icon: Icons.check,
        label: 'شيكات',
        enabled: UserManager.store?.enableChecks ?? false,
      ),
  ];
}

Widget buildPaymentMethodSelector(
  ThemeData theme,
  BasePaymentProvider paymentProvider,
  Function setState,
) {
  if (paymentProvider.paymentMethods.length == 1 &&
      paymentProvider.selectedPaymentMethods.isNotEmpty) {
    return SizedBox();
  }

  return Card(
    shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Sizes.radius_10)),
    margin: EdgeInsets.zero,
    child: Padding(
      padding: EdgeInsets.all(Sizes.paddingAll_16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            'وسائل الدفع',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: theme.primaryColorDark,
            ),
          ),
          SizedBox(height: Sizes.paddingAll_8),
          Wrap(
            spacing: Sizes.paddingAll_12,
            runSpacing: Sizes.paddingAll_8,
            children: paymentProvider.paymentMethods
                .where((method) => method.enabled)
                .map((method) => ChoiceChip(
                      avatar: Icon(method.icon),
                      label: Text(method.label),
                      labelStyle: TextStyle(
                        color: paymentProvider.selectedPaymentMethods
                                .contains(method.type)
                            ? Colors.white
                            : theme.primaryColorDark,
                      ),
                      selectedColor: theme.primaryColor,
                      backgroundColor: Colors.white,
                      selected: paymentProvider.selectedPaymentMethods
                          .contains(method.type),
                      onSelected: (bool selected) {
                        if (selected) {
                          paymentProvider.togglePaymentMethod(method.type);
                        } else {
                          paymentProvider.togglePaymentMethod(method.type);
                        }
                        setState();
                      },
                    ))
                .toList(),
          ),
        ],
      ),
    ),
  );
}

Widget buildCashSection(
  ThemeData theme,
  BasePaymentProvider paymentProvider,
  Function setState,
) {
  return Card(
    shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Sizes.radius_10)),
    margin: EdgeInsets.zero,
    child: Padding(
      padding: EdgeInsets.all(Sizes.paddingAll_16),
      child: Row(
        children: [
          Text(
            'المبلغ النقدي',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: theme.primaryColorDark,
            ),
          ),
          SizedBox(width: Sizes.paddingAll_8),
          Expanded(
            child: CustomizedInputField(
              controller: paymentProvider.cashAmountController,
              labelText: 'أدخل المبلغ النقدي',
              keyboardType: TextInputType.numberWithOptions(decimal: true),
              onChanged: (value) {
                setState();
              },
            ),
          ),
        ],
      ),
    ),
  );
}

class PaymentBottomSheet extends StatefulWidget {
  final String title;
  final VoidCallback onConfirm;
  final num totalAmount;
  final BasePaymentProvider provider;

  const PaymentBottomSheet({
    super.key,
    required this.title,
    required this.onConfirm,
    required this.totalAmount,
    required this.provider,
  });

  @override
  State<PaymentBottomSheet> createState() => _PaymentBottomSheetState();
}

class _PaymentBottomSheetState extends State<PaymentBottomSheet> {
  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return ChangeNotifierProvider.value(
      value: widget.provider,
      child: Consumer<BasePaymentProvider>(
        builder: (context, provider, _) {
          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Header with close button
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      widget.title,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ],
                ),
              ),

              const Divider(),

              // Body - scrollable content
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Total amount section
                      Card(
                        elevation: 2,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'ملخص المبلغ',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                              const SizedBox(height: 12),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  const Text('المبلغ الإجمالي:'),
                                  Text(
                                    numberFormatter.format(widget.totalAmount),
                                    style: const TextStyle(
                                        fontWeight: FontWeight.bold),
                                  ),
                                ],
                              ),
                              if (provider.remainingAmount <
                                  widget.totalAmount) ...[
                                const SizedBox(height: 8),
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    const Text('المبلغ المدفوع:'),
                                    Text(
                                      numberFormatter
                                          .format(provider.paymentTotal),
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        color: colorScheme.primary,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    const Text('المبلغ المتبقي:'),
                                    Text(
                                      numberFormatter
                                          .format(provider.remainingAmount),
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        color: provider.remainingAmount > 0
                                            ? Colors.red
                                            : Colors.green,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),

                      const SizedBox(height: 16),

                      // Payment method selection
                      PaymentTypeSelector(provider: provider),

                      const SizedBox(height: 16),

                      // Cash payment section
                      if (provider.selectedPaymentMethods
                          .contains(PaymentEnum.cash))
                        CashPaymentSection(
                          provider: provider,
                          mode: PaymentDirection
                              .receive, // Corrected typo: received -> receive
                        ),

                      // // Check payment section
                      // if (provider.selectedPaymentMethods
                      //     .contains(PaymentEnum.checks))
                      //   CheckPaymentSection(
                      //     provider: provider,
                      //     mode: PaymentDirection.receive,
                      //   ),

                      // Error messages
                      if (provider.errorMessages != null) ...[
                        const SizedBox(height: 16),
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.red.shade50,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: Colors.red.shade200),
                          ),
                          child: Row(
                            children: [
                              Icon(Icons.error_outline, color: Colors.red),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  provider.errorMessages!,
                                  style: TextStyle(color: Colors.red.shade800),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),

              // Action buttons at the bottom
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: colorScheme.surface,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 4,
                      offset: const Offset(0, -2),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.of(context).pop(),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                        child: const Text('إلغاء'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: provider.isLoading
                            ? null
                            : () {
                                widget.onConfirm();
                                Navigator.of(context).pop();
                              },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: colorScheme.primary,
                          foregroundColor: colorScheme.onPrimary,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                        child: provider.isLoading
                            ? const SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 3,
                                  color: Colors.white,
                                ),
                              )
                            : const Text('تأكيد'),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
