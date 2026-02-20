import 'package:flutter/material.dart';
import 'package:mahaly/const/app_paths.dart';
import 'package:mahaly/const/router.dart';
import 'package:mahaly/models/user_list_item_model.dart';
import 'package:mahaly/screens/base_screen.dart';
import 'package:mahaly/utils/api_client.dart'; // Still needed for getUsersByStore
import 'package:mahaly/providers/permission_provider.dart';
import 'package:provider/provider.dart';
import 'package:mahaly/const/app_permissions.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:mahaly/utils/user_manager.dart';
import 'package:mahaly/widgets/misc/empty_state_widget.dart';
import 'package:mahaly/widgets/misc/error_display_widget.dart';

class UserListForPermissionsScreen extends StatefulWidget {
  const UserListForPermissionsScreen({super.key});

  @override
  State<UserListForPermissionsScreen> createState() =>
      _UserListForPermissionsScreenState();
}

class _UserListForPermissionsScreenState
    extends State<UserListForPermissionsScreen> {
  late Future<List<UserListItemModel>> _usersFuture;

  @override
  void initState() {
    super.initState();
    _fetchUsers();
  }

  void _fetchUsers() {
    final storeId = UserManager.store?.id;
    if (storeId == null) {
      setState(() {
        _usersFuture = Future.error('error_store_id_not_found'.tr());
      });
      return;
    }
    _usersFuture = ApiClient.getUsersByStore(storeId);
  }

  @override
  Widget build(BuildContext context) {
    final permissionProvider = Provider.of<PermissionProvider>(context);
    final canEditPermissions = permissionProvider
        .hasPermission(AppPermissions.actionUserPermissionsEdit);
    final theme = Theme.of(context);

    return BaseScreen(
      title: 'user_list_screen_title'.tr(),
      body: FutureBuilder<List<UserListItemModel>>(
        future: _usersFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator.adaptive());
          } else if (snapshot.hasError) {
            return ErrorDisplayWidget(
              errorMessage:
                  'error_loading_users'.tr(args: [snapshot.error.toString()]),
              onRetry: _fetchUsers,
            );
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return EmptyStateWidget(
              icon: Icons.people_outline,
              message: 'no_users_found_for_permissions'.tr(),
            );
          }

          final users = snapshot.data!;
          return RefreshIndicator(
            onRefresh: () async => _fetchUsers(),
            child: ListView.builder(
              padding: const EdgeInsets.all(8.0),
              itemCount: users.length,
              itemBuilder: (context, index) {
                final user = users[index];
                return Card(
                  elevation: 2.0,
                  margin: const EdgeInsets.symmetric(
                      vertical: 6.0, horizontal: 8.0),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: theme.colorScheme.primaryContainer,
                      child: Icon(Icons.person_outline,
                          color: theme.colorScheme.onPrimaryContainer),
                    ),
                    title: Text(user.name, style: theme.textTheme.titleMedium),
                    trailing: canEditPermissions
                        ? Icon(Icons.edit_attributes_outlined,
                            color: theme.colorScheme.secondary)
                        : null,
                    onTap: canEditPermissions
                        ? () {
                            navigateTo(
                              AppPaths.adminEditUserPermissions
                                  .replaceFirst(':userId', user.id.toString()),
                              extra: user,
                            );
                          }
                        : null,
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
