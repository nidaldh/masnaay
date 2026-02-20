import 'package:flutter/material.dart';
import 'package:mahaly/const/app_paths.dart';
import 'package:mahaly/const/app_permissions.dart';
import 'package:mahaly/const/router.dart';
import 'package:mahaly/providers/return_provider.dart';
import 'package:mahaly/screens/base_screen.dart';
import 'package:mahaly/utils/responsive/responsive_layout.dart';
import 'package:mahaly/screens/return/layouts/desktop_return_list_layout.dart';
import 'package:mahaly/screens/return/layouts/mobile_return_list_layout.dart';
import 'package:mahaly/widgets/misc/error_display_widget.dart';
import 'package:mahaly/widgets/misc/empty_state_widget.dart';
import 'package:mahaly/widgets/common/protected_widget.dart';
import 'package:provider/provider.dart';

class ReturnListScreen extends StatefulWidget {
  const ReturnListScreen({super.key});

  @override
  State<ReturnListScreen> createState() => _ReturnListScreenState();
}

class _ReturnListScreenState extends State<ReturnListScreen> {
  late ReturnProvider returnProvider;

  @override
  void initState() {
    super.initState();
    returnProvider = Provider.of<ReturnProvider>(context, listen: false);
    // Fetch returns when screen loads
    Future.microtask(() => returnProvider.fetchReturns());
  }

  @override
  Widget build(BuildContext context) {
    return BaseScreen(
      title: 'المرتجعات',
      actions: [
        ProtectedWidget(
          permissionKey: AppPermissions.actionReturnCreate,
          child: IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => navigateTo(AppPaths.returnForm),
            tooltip: 'إضافة مرتجع جديد',
          ),
        ),
      ],
      body: Consumer<ReturnProvider>(
        builder: (context, provider, child) {
          if (provider.isLoadingReturns) {
            return const Center(child: CircularProgressIndicator());
          }

          if (provider.returnsError != null) {
            return ErrorDisplayWidget(
              errorMessage: provider.returnsError!,
              onRetry: () => provider.fetchReturns(),
            );
          }

          if (provider.returns.isEmpty) {
            return EmptyStateWidget(
              icon: Icons.assignment_return_outlined,
              message: 'لا توجد مرتجعات',
              details: 'لم يتم إنشاء أي مرتجعات بعد',
              actionButton: ElevatedButton.icon(
                onPressed: () => navigateTo(AppPaths.returnForm),
                icon: const Icon(Icons.add),
                label: const Text('إضافة مرتجع جديد'),
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: () => provider.fetchReturns(),
            child: ResponsiveLayout(
              mobileBody: MobileReturnListLayout(returns: provider.returns),
              desktopBody: DesktopReturnListLayout(returns: provider.returns),
            ),
          );
        },
      ),
    );
  }
}
