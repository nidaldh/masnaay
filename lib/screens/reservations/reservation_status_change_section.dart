import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:mahaly/const/app_permissions.dart';
import 'package:mahaly/providers/permission_provider.dart';
import 'package:provider/provider.dart';
import '../../models/reservation/reservation_detail.dart';
import '../../models/reservation/reservation_status.dart';
import '../../providers/reservation_provider.dart';
import '../../utils/sizes.dart';
import '../../utils/snack_bar.dart';

class ReservationStatusChangeSection extends StatefulWidget {
  final ReservationDetail reservation;
  final Function onStatusChanged;

  const ReservationStatusChangeSection({
    super.key,
    required this.reservation,
    required this.onStatusChanged,
  });

  @override
  State<ReservationStatusChangeSection> createState() =>
      _ReservationStatusChangeSectionState();
}

class _ReservationStatusChangeSectionState
    extends State<ReservationStatusChangeSection> {
  ReservationStatus? selectedStatus;
  String? changeReason;
  bool isSubmitting = false;

  // Added controller to keep track of the notes text
  final TextEditingController _notesController = TextEditingController();

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  List<ReservationStatus> getAvailableStatuses() {
    switch (widget.reservation.status) {
      case ReservationStatus.active:
        if (!context
            .read<PermissionProvider>()
            .hasPermission(AppPermissions.actionProductReservationCancel)) {
          return [ReservationStatus.withCustomer];
        }
        return [ReservationStatus.withCustomer, ReservationStatus.cancelled];
      case ReservationStatus.withCustomer:
        return [ReservationStatus.completed];
      default:
        return [];
    }
  }

  bool get canChangeStatus {
    return widget.reservation.status == ReservationStatus.active ||
        widget.reservation.status == ReservationStatus.withCustomer;
  }

  Future<void> _changeReservationStatus() async {
    if (selectedStatus == null) return;

    // Show confirmation dialog if status is being changed to cancelled
    if (selectedStatus == ReservationStatus.cancelled) {
      final shouldProceed = await _showCancellationConfirmationDialog();
      if (!shouldProceed) return;
    }

    setState(() {
      isSubmitting = true;
    });

    final provider = Provider.of<ReservationProvider>(context, listen: false);
    final success = await provider.changeReservationStatus(
      reservationId: widget.reservation.id,
      status: selectedStatus!,
      changeReason: changeReason,
    );

    if (mounted) {
      setState(() {
        isSubmitting = false;
      });

      if (success) {
        successSnackBar(
            context,
            'statusChangeSuccess'
                .tr()
                .replaceAll('{}', selectedStatus!.toDisplayString()));
        widget.onStatusChanged();
      } else {
        errorSnackBar(
            context,
            'statusChangeFailed'.tr().replaceAll(
                '{}', provider.submissionError ?? 'unknownError'.tr()));
      }
    }
  }

  // New method to update notes without changing status
  Future<void> _updateNotesOnly() async {
    if (changeReason == null || changeReason!.trim().isEmpty) {
      errorSnackBar(context, 'pleaseEnterNotes'.tr());
      return;
    }

    setState(() {
      isSubmitting = true;
    });

    final provider = Provider.of<ReservationProvider>(context, listen: false);
    final success = await provider.changeReservationStatus(
      reservationId: widget.reservation.id,
      status: widget.reservation.status, // Use current status
      changeReason: changeReason,
    );

    if (mounted) {
      setState(() {
        isSubmitting = false;
      });

      if (success) {
        successSnackBar(context, 'notesUpdateSuccess'.tr());
        widget.onStatusChanged();

        // Clear the notes field after successful update
        setState(() {
          changeReason = null;
          _notesController.clear();
        });
      } else {
        errorSnackBar(
            context,
            'notesUpdateFailed'.tr().replaceAll(
                '{}', provider.submissionError ?? 'unknownError'.tr()));
      }
    }
  }

  Future<bool> _showCancellationConfirmationDialog() async {
    return await showDialog<bool>(
          context: context,
          builder: (BuildContext dialogContext) {
            return AlertDialog(
              title: Text('confirmCancellation'.tr()),
              content: Text('confirmCancellationMessage'.tr()),
              actions: <Widget>[
                TextButton(
                  child: Text('cancel'.tr()),
                  onPressed: () {
                    Navigator.of(dialogContext).pop(false);
                  },
                ),
                TextButton(
                  child: Text('confirm'.tr()),
                  onPressed: () {
                    Navigator.of(dialogContext).pop(true);
                  },
                ),
              ],
            );
          },
        ) ??
        false; // Default to false if dialog is dismissed
  }

  @override
  Widget build(BuildContext context) {
    final availableStatuses = getAvailableStatuses();

    if (!canChangeStatus || availableStatuses.isEmpty) {
      return Card(
        elevation: 2,
        child: Padding(
          padding: EdgeInsets.all(Sizes.paddingAll_16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'changeReservationStatus'.tr(),
                style: TextStyle(
                  fontSize: Sizes.textSize_20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: Sizes.height_12),
              Text(
                'cantChangeStatusMessage'.tr(),
                style: TextStyle(
                  fontSize: Sizes.textSize_16,
                  color: Colors.grey[600],
                ),
              ),
              SizedBox(height: Sizes.height_16),
              Divider(),
              SizedBox(height: Sizes.height_12),
              // Even when status can't be changed, allow adding notes
              Text(
                'addNotesToReservation'.tr(),
                style: TextStyle(
                  fontSize: Sizes.textSize_16,
                ),
              ),
              SizedBox(height: Sizes.height_12),
              TextField(
                controller: _notesController,
                decoration: InputDecoration(
                  labelText: 'notesOptional'.tr(),
                  border: OutlineInputBorder(),
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: Sizes.horizontal_16,
                    vertical: Sizes.vertical_12,
                  ),
                ),
                maxLines: 2,
                onChanged: (value) {
                  setState(() {
                    changeReason = value;
                  });
                },
              ),
              SizedBox(height: Sizes.height_16),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  OutlinedButton(
                    onPressed: isSubmitting ||
                            changeReason == null ||
                            changeReason!.trim().isEmpty
                        ? null
                        : _updateNotesOnly,
                    style: OutlinedButton.styleFrom(
                      padding: EdgeInsets.symmetric(
                        horizontal: Sizes.horizontal_16,
                        vertical: Sizes.vertical_12,
                      ),
                    ),
                    child: isSubmitting
                        ? SizedBox(
                            width: Sizes.width_20,
                            height: Sizes.height_20,
                            child: CircularProgressIndicator(
                              color: Colors.blue,
                              strokeWidth: 2,
                            ),
                          )
                        : Text('addNotesOnly'.tr()),
                  ),
                ],
              ),
            ],
          ),
        ),
      );
    }

    return Card(
      elevation: 2,
      child: Padding(
        padding: EdgeInsets.all(Sizes.paddingAll_16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'changeReservationStatus'.tr(),
              style: TextStyle(
                fontSize: Sizes.textSize_20,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: Sizes.height_12),
            Text(
              'selectNewStatus'.tr(),
              style: TextStyle(
                fontSize: Sizes.textSize_16,
              ),
            ),
            SizedBox(height: Sizes.height_8),
            ...availableStatuses.map((status) {
              return RadioListTile<ReservationStatus>(
                title: Text(status.toDisplayString()),
                value: status,
                groupValue: selectedStatus,
                onChanged: (ReservationStatus? value) {
                  setState(() {
                    selectedStatus = value;
                  });
                },
                dense: true,
                contentPadding:
                    EdgeInsets.symmetric(horizontal: Sizes.horizontal_8),
              );
            }).toList(),
            SizedBox(height: Sizes.height_12),
            TextField(
              controller: _notesController,
              decoration: InputDecoration(
                labelText: 'changeReasonOptional'.tr(),
                border: OutlineInputBorder(),
                contentPadding: EdgeInsets.symmetric(
                  horizontal: Sizes.horizontal_16,
                  vertical: Sizes.vertical_12,
                ),
              ),
              maxLines: 2,
              onChanged: (value) {
                setState(() {
                  changeReason = value;
                });
              },
            ),
            SizedBox(height: Sizes.height_16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Button to update notes only without changing status
                OutlinedButton(
                  onPressed: isSubmitting ||
                          changeReason == null ||
                          changeReason!.trim().isEmpty
                      ? null
                      : _updateNotesOnly,
                  style: OutlinedButton.styleFrom(
                    padding: EdgeInsets.symmetric(
                      horizontal: Sizes.horizontal_16,
                      vertical: Sizes.vertical_12,
                    ),
                  ),
                  child: isSubmitting
                      ? SizedBox(
                          width: Sizes.width_20,
                          height: Sizes.height_20,
                          child: CircularProgressIndicator(
                            color: Colors.blue,
                            strokeWidth: 2,
                          ),
                        )
                      : Text('addNotesOnly'.tr()),
                ),
                // Button to change status
                ElevatedButton(
                  onPressed: isSubmitting || selectedStatus == null
                      ? null
                      : _changeReservationStatus,
                  style: ElevatedButton.styleFrom(
                    padding: EdgeInsets.symmetric(
                      horizontal: Sizes.horizontal_16,
                      vertical: Sizes.vertical_12,
                    ),
                    backgroundColor: Colors.blue,
                  ),
                  child: isSubmitting
                      ? SizedBox(
                          width: Sizes.width_20,
                          height: Sizes.height_20,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                      : Text('confirm'.tr()),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
