import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart'; // Added for GoRouter.of(context)
import 'package:mahaly/models/expense_model.dart';
import 'package:mahaly/models/vendor/payment_model.dart';
import 'package:mahaly/screens/base_screen.dart';
import 'package:mahaly/screens/expenses/components/expense_detail_components.dart';
import 'package:mahaly/screens/expenses/desktop_expense_detail_layout.dart';
import 'package:mahaly/screens/expenses/mobile_expense_detail_layout.dart';
import 'package:mahaly/screens/responsive_layout.dart';
import 'package:mahaly/utils/api_client.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/utils/snack_bar.dart';
import 'package:easy_localization/easy_localization.dart';

class ExpenseDetailScreen extends StatefulWidget {
  final dynamic expenseId;

  const ExpenseDetailScreen({super.key, required this.expenseId});

  @override
  State<ExpenseDetailScreen> createState() => _ExpenseDetailScreenState();
}

class _ExpenseDetailScreenState extends State<ExpenseDetailScreen> {
  bool isLoading = false;
  ExpenseModel? expenseDetails;

  @override
  void initState() {
    super.initState();
    fetchExpenseDetailsFromApi(widget.expenseId);
  }

  Future<void> deleteExpense() async {
    try {
      final response =
          await ApiClient.delete('/api/v1/expenses/${widget.expenseId}');
      if (response.statusCode == 200) {
        GoRouter.of(context).pop();
      } else {
        errorSnackBar(context, 'error_delete_expense'.tr());
      }
    } catch (e) {
      errorSnackBar(context, 'error_delete_expense'.tr());
    }
  }

  void _confirmDelete() {
    final theme = Theme.of(context);

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(
            'confirm_delete_title'.tr(),
            style: theme.textTheme.titleLarge,
          ),
          content: Text(
            'confirm_delete_expense_message'.tr(),
            style: theme.textTheme.bodyMedium,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(
                'cancel_button'.tr(),
                style: theme.textTheme.titleMedium,
              ),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop();
                deleteExpense();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: theme.colorScheme.error,
                foregroundColor: theme.colorScheme.onError,
              ),
              child: Text(
                'delete_button'.tr(),
                style: theme.textTheme.titleMedium?.copyWith(
                  color: theme.colorScheme.onError,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Future<void> fetchExpenseDetailsFromApi(dynamic expenseId) async {
    setState(() {
      isLoading = true;
    });
    try {
      final response = await ApiClient.get('/api/v1/expenses/$expenseId');
      if (response.statusCode == 200) {
        setState(() {
          expenseDetails = ExpenseModel.fromJson(response.data);
        });
      } else {
        setState(() {
          expenseDetails = null;
        });
        errorSnackBar(context, 'error_load_expense_details'.tr());
      }
    } catch (e, s) {
      ApiClient.logError(e, s);
      setState(() {
        expenseDetails = null;
      });
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return BaseScreen(
      title: 'expense_detail_title'.tr(),
      actions: [
        IconButton(
          icon: Icon(
            Icons.delete,
            size: Sizes.iconSize_24,
          ),
          onPressed: _confirmDelete,
        ),
      ],
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: Sizes.paddingAll_10),
        child: _buildContent(),
      ),
    );
  }

  Widget _buildContent() {
    if (isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (expenseDetails == null) {
      return const ExpenseNotFoundMessage();
    }

    return ResponsiveLayout(
      mobileBody: MobileExpenseDetailLayout(
        expenseDetails: expenseDetails!,
        deletePayment: deletePayment,
      ),
      desktopBody: DesktopExpenseDetailLayout(
        expenseDetails: expenseDetails!,
        deletePayment: deletePayment,
      ),
    );
  }

  Future<void> deletePayment(PaymentModel payment) async {
    try {
      final response = await ApiClient.delete(
        '/api/v1/expenses/${widget.expenseId}/payment/${payment.id}',
        data: {'type': payment.type.code},
      );
      if (response.statusCode == 200) {
        fetchExpenseDetailsFromApi(widget.expenseId);
      }
    } catch (e, s) {
      ApiClient.logError(e, s);
    }
  }
}
