import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:mahaly/const/router.dart';
import 'package:mahaly/models/return/return_info_response_model.dart';
import 'package:mahaly/providers/return_provider.dart';
import 'package:mahaly/screens/base_screen.dart';
import 'package:mahaly/screens/return/layouts/desktop_return_details_layout.dart';
import 'package:mahaly/screens/return/layouts/mobile_return_details_layout.dart';
import 'package:mahaly/utils/responsive/responsive_layout.dart';
import 'package:mahaly/utils/snack_bar.dart';
import 'package:provider/provider.dart';

class ReturnDetailsScreen extends StatefulWidget {
  final String returnId;

  const ReturnDetailsScreen({
    super.key,
    required this.returnId,
  });

  @override
  _ReturnDetailsScreenState createState() => _ReturnDetailsScreenState();
}

class _ReturnDetailsScreenState extends State<ReturnDetailsScreen> {
  bool isLoading = true;
  ReturnInfoResponseModel? returnData;

  @override
  void initState() {
    super.initState();
    _fetchReturnInfo();
  }

  Future<void> _fetchReturnInfo() async {
    setState(() => isLoading = true);
    try {
      returnData =
          await context.read<ReturnProvider>().getReturnById(widget.returnId);
      setState(() => isLoading = false);
    } catch (e) {
      debugPrint('Error fetching return info: $e');
      setState(() => isLoading = false);
    }
  }

  Future<void> _deleteReturn() async {
    try {
      setState(() => isLoading = true);

      final success = await context.read<ReturnProvider>().deleteReturn(
            widget.returnId,
            context,
          );

      if (success) {
        // Show success message and navigate back
        successSnackBar(context, 'returnDeletedSuccessfully'.tr());
        await navigateTo('/returns', forceGo: true);
      } else {
        // Error handling is done in the provider
        setState(() => isLoading = false);
      }
    } catch (e) {
      debugPrint('Error deleting return: $e');
      setState(() => isLoading = false);
      errorSnackBar(context, 'failedToDeleteReturn'.tr());
    }
  }

  Future<void> _showDeleteConfirmation() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('confirmDeleteReturn'.tr()),
        content: Text('deleteReturnConfirmation'.tr()),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text('cancel'.tr()),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(
              foregroundColor: Colors.red,
            ),
            child: Text('deleteReturn'.tr()),
          ),
        ],
      ),
    );

    if (confirmed ?? false) {
      await _deleteReturn();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return BaseScreen(
      title: 'returnDetails'.tr(),
      actions: [
        if (!isLoading && returnData != null)
          IconButton(
            icon: const Icon(Icons.delete),
            onPressed: _showDeleteConfirmation,
            color: Colors.red,
          ),
      ],
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : returnData == null
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.error_outline,
                        size: 64,
                        color: theme.colorScheme.error,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'failedToLoadReturnDetails'.tr(),
                        style: theme.textTheme.bodyLarge,
                      ),
                    ],
                  ),
                )
              : ResponsiveLayout(
                  mobileBody:
                      MobileReturnDetailsLayout(returnData: returnData!),
                  desktopBody:
                      DesktopReturnDetailsLayout(returnData: returnData!),
                ),
    );
  }
}
