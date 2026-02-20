import 'package:flutter/material.dart';
import 'package:mahaly/models/permission_model.dart';
import 'package:mahaly/models/user_list_item_model.dart';
import 'package:mahaly/screens/base_screen.dart';
import 'package:mahaly/services/permission_service.dart';
import 'package:mahaly/utils/snack_bar.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:mahaly/widgets/misc/error_display_widget.dart';
import 'package:mahaly/widgets/misc/empty_state_widget.dart';
import 'package:mahaly/utils/permission_utils.dart';
import 'package:mahaly/models/store_model.dart';
import 'package:mahaly/utils/user_manager.dart';

class EditUserPermissionsScreen extends StatefulWidget {
  final UserListItemModel user;

  const EditUserPermissionsScreen({super.key, required this.user});

  @override
  State<EditUserPermissionsScreen> createState() =>
      _EditUserPermissionsScreenState();
}

class _EditUserPermissionsScreenState extends State<EditUserPermissionsScreen> {
  Future<List<dynamic>>? _permissionsDataFuture;
  Set<int> _selectedPermissionIds = {};
  bool _isSaving = false;

  Map<String, List<PermissionModel>> _groupedPermissions = {};
  Map<String, bool> _groupExpansionState = {};
  Map<String, bool?> _groupSelectAllState = {};
  StoreModel? _currentStore;

  final GlobalKey<ScaffoldMessengerState> _scaffoldMessengerKey =
      GlobalKey<ScaffoldMessengerState>();

  @override
  void initState() {
    super.initState();
    _currentStore = UserManager.store;
    _loadPermissionsData();
  }

  void _loadPermissionsData() {
    setState(() {
      _groupedPermissions = {};
      _groupExpansionState = {};
      _groupSelectAllState = {};
      _permissionsDataFuture = Future.wait([
        PermissionService.getAllAvailablePermissions(),
        PermissionService.getUserAssignedPermissions(widget.user.id.toString()),
      ]);
    });
  }

  String _extractGroupKey(String permissionKey) {
    final parts = permissionKey.split('.');
    if (parts.length > 1) {
      String potentialGroup = parts[1];
      if (potentialGroup.contains('_')) {
        return potentialGroup;
      }
      return potentialGroup;
    }
    return 'other';
  }

  String _getGroupDisplayTitle(String groupKey) {
    if (groupKey == 'other') return 'other_permissions'.tr();
    String title = groupKey.replaceAll('_', ' ');
    title = title[0].toUpperCase() + title.substring(1);
    return 'permission_group_title'.tr(namedArgs: {'feature': title});
  }

  void _processPermissionsData(
      List<PermissionModel> allPermissions, List<int> userPermissionIds) {
    final grouped = <String, List<PermissionModel>>{};
    for (var p in allPermissions) {
      if (PermissionUtils.isPermissionKeyAllowedByStoreFeatures(
          p.value, _currentStore)) {
        final groupKey = _extractGroupKey(p.value);
        grouped.putIfAbsent(groupKey, () => []).add(p);
      }
    }

    final sortedGroupKeys = grouped.keys.toList()..sort();
    final sortedGroupedPermissions = <String, List<PermissionModel>>{};
    for (var key in sortedGroupKeys) {
      sortedGroupedPermissions[key] = grouped[key]!;
      sortedGroupedPermissions[key]!.sort((a, b) => (a.name).compareTo(b.name));
      _groupExpansionState.putIfAbsent(key, () => false);
    }

    _groupedPermissions = sortedGroupedPermissions;
    _selectedPermissionIds = Set<int>.from(userPermissionIds);
    _updateGroupSelectAllStates();
  }

  void _updateGroupSelectAllStates() {
    _groupedPermissions.forEach((groupKey, permissionsInGroup) {
      if (permissionsInGroup.isEmpty) {
        _groupSelectAllState[groupKey] = false;
        return;
      }
      bool allSelected = true;
      bool noneSelected = true;
      for (var p in permissionsInGroup) {
        if (_selectedPermissionIds.contains(p.id)) {
          noneSelected = false;
        } else {
          allSelected = false;
        }
      }
      if (allSelected) {
        _groupSelectAllState[groupKey] = true;
      } else if (noneSelected) {
        _groupSelectAllState[groupKey] = false;
      } else {
        _groupSelectAllState[groupKey] = null;
      }
    });
  }

  void _onGroupSelectAllToggled(String groupKey, bool? newValue) {
    if (newValue == null) return;
    setState(() {
      final permissionsInGroup = _groupedPermissions[groupKey] ?? [];
      for (var p in permissionsInGroup) {
        if (newValue) {
          _selectedPermissionIds.add(p.id);
        } else {
          _selectedPermissionIds.remove(p.id);
        }
      }
      _updateGroupSelectAllStates();
    });
  }

  void _onPermissionSelected(int permissionId, bool isSelected) {
    setState(() {
      if (isSelected) {
        _selectedPermissionIds.add(permissionId);
      } else {
        _selectedPermissionIds.remove(permissionId);
      }
      _updateGroupSelectAllStates();
    });
  }

  Future<void> _savePermissions(BuildContext context) async {
    setState(() {
      _isSaving = true;
    });
    try {
      await PermissionService.updateUserPermissions(
          widget.user.id.toString(), _selectedPermissionIds.toList());
      successSnackBar(
        _scaffoldMessengerKey.currentContext ?? context,
        'permissions_updated_success'.tr(),
      );
    } catch (e) {
      errorSnackBar(
        _scaffoldMessengerKey.currentContext ?? context,
        'error_updating_permissions'.tr(args: [e.toString()]),
      );
    } finally {
      setState(() {
        _isSaving = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return BaseScreen(
      scaffoldMessengerKey: _scaffoldMessengerKey,
      title: 'edit_permissions_for_user_title'
          .tr(namedArgs: {'userName': widget.user.name}),
      body: FutureBuilder<List<dynamic>>(
        future: _permissionsDataFuture,
        builder: (context, AsyncSnapshot<List<dynamic>> snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator.adaptive());
          } else if (snapshot.hasError) {
            return ErrorDisplayWidget(
              errorMessage: 'error_loading_permissions_data'
                  .tr(args: [snapshot.error.toString()]),
              onRetry: _loadPermissionsData,
            );
          } else if (!snapshot.hasData || snapshot.data!.length < 2) {
            return EmptyStateWidget(
              icon: Icons.security_update_warning_rounded,
              message: 'no_permissions_data_found'.tr(),
              details: 'no_permissions_data_found_details'.tr(),
              actionButton: ElevatedButton.icon(
                icon: const Icon(Icons.refresh),
                label: Text('retry_button'.tr()),
                onPressed: _loadPermissionsData,
              ),
            );
          }

          if (_groupedPermissions.isEmpty &&
              (snapshot.data![0] as List<PermissionModel>).isNotEmpty) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted) {
                setState(() {
                  _processPermissionsData(
                    snapshot.data![0] as List<PermissionModel>,
                    snapshot.data![1] as List<int>,
                  );
                });
              }
            });
            return const Center(child: CircularProgressIndicator.adaptive());
          }

          if (_groupedPermissions.isEmpty) {
            return EmptyStateWidget(
              icon: Icons.no_accounts_outlined,
              message: 'no_available_permissions_defined'.tr(),
              details: 'no_available_permissions_defined_details'.tr(),
            );
          }

          final groupKeys = _groupedPermissions.keys.toList();

          return Column(
            children: [
              Expanded(
                child: ListView.builder(
                  itemCount: groupKeys.length,
                  itemBuilder: (context, index) {
                    final groupKey = groupKeys[index];
                    final permissionsInGroup = _groupedPermissions[groupKey]!;
                    final groupTitle = _getGroupDisplayTitle(groupKey);

                    if (permissionsInGroup.isEmpty) {
                      return const SizedBox.shrink();
                    }

                    return Card(
                      margin: const EdgeInsets.symmetric(
                          vertical: 4.0, horizontal: 8.0),
                      child: ExpansionTile(
                        key: PageStorageKey<String>(groupKey),
                        title: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(groupTitle,
                                  style: theme.textTheme.titleLarge
                                      ?.copyWith(fontSize: 18)),
                            ),
                            if (permissionsInGroup.isNotEmpty)
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text('all'.tr(),
                                      style: theme.textTheme.labelSmall),
                                  Checkbox(
                                    value: _groupSelectAllState[groupKey],
                                    tristate: true,
                                    onChanged: (bool? value) {
                                      _onGroupSelectAllToggled(
                                          groupKey, value ?? false);
                                    },
                                    activeColor: theme.colorScheme.primary,
                                  ),
                                ],
                              )
                          ],
                        ),
                        initiallyExpanded:
                            _groupExpansionState[groupKey] ?? false,
                        onExpansionChanged: (isExpanded) {
                          setState(() {
                            _groupExpansionState[groupKey] = isExpanded;
                          });
                        },
                        children: permissionsInGroup.map((permission) {
                          final isSelected =
                              _selectedPermissionIds.contains(permission.id);
                          return CheckboxListTile(
                            title: Text(permission.name,
                                style: theme.textTheme.titleMedium),
                            subtitle: Text(permission.description,
                                style: theme.textTheme.bodySmall?.copyWith(
                                    color: theme.colorScheme.onSurfaceVariant)),
                            value: isSelected,
                            onChanged: (bool? value) {
                              if (value != null) {
                                _onPermissionSelected(permission.id, value);
                              }
                            },
                            activeColor: theme.colorScheme.primary,
                            controlAffinity: ListTileControlAffinity.trailing,
                            dense: true,
                          );
                        }).toList(),
                      ),
                    );
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: _isSaving
                    ? const Center(child: CircularProgressIndicator.adaptive())
                    : ElevatedButton.icon(
                        icon: const Icon(Icons.save_alt_outlined),
                        label: Text('save_button'.tr()),
                        onPressed: () => _savePermissions(context),
                        style: ElevatedButton.styleFrom(
                          minimumSize: const Size(double.infinity, 50),
                          backgroundColor: theme.colorScheme.primary,
                          foregroundColor: theme.colorScheme.onPrimary,
                        ).copyWith(
                          elevation: MaterialStateProperty.all(4.0),
                          shape: MaterialStateProperty.all(
                            RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12.0),
                            ),
                          ),
                        ),
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}
