import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:mahaly/screens/base_screen.dart';
import 'package:provider/provider.dart';
import '../../providers/reservation_provider.dart';
import '../../models/reservation/reservation_detail.dart';
import '../../models/reservation/reservation_status.dart';
import '../../utils/date_formatter.dart';
import '../../widgets/error_box.dart';
import '../../utils/responsive_utils.dart';
import './mobile_reservation_detail_layout.dart';
import './desktop_reservation_detail_layout.dart';

class ReservationDetailScreen extends StatefulWidget {
  final String reservationId;

  const ReservationDetailScreen({super.key, required this.reservationId});

  @override
  State<ReservationDetailScreen> createState() =>
      _ReservationDetailScreenState();
}

class _ReservationDetailScreenState extends State<ReservationDetailScreen> {
  late Future<void> _fetchDetailsFuture;

  @override
  void initState() {
    super.initState();
    _fetchDetailsFuture = _fetchDetails();
  }

  Future<void> _fetchDetails() async {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        final provider =
            Provider.of<ReservationProvider>(context, listen: false);
        try {
          final id = int.parse(widget.reservationId);
          provider.fetchReservationDetails(reservationId: id);
        } catch (e) {
          if (context.canPop()) {
            context.pop();
          }
        }
      }
    });
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'active':
        return Colors.green;
      case 'completed':
        return Colors.blue;
      case 'cancelled':
        return Colors.red;
      case 'with_customer':
        return Colors.orange;
      default:
        return Colors.grey;
    }
  }

  void _confirmCancellation(
      BuildContext context, ReservationDetail reservation) {
    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('تأكيد الإلغاء'),
          content: const Text('هل أنت متأكد أنك تريد إلغاء هذا الحجز؟'),
          actions: <Widget>[
            TextButton(
              child: const Text('لا'),
              onPressed: () {
                Navigator.of(dialogContext).pop();
              },
            ),
            TextButton(
              child: const Text('نعم، إلغاء'),
              onPressed: () async {
                Navigator.of(dialogContext).pop();
                final provider =
                    Provider.of<ReservationProvider>(context, listen: false);
                final success = await provider.removeReservation(
                    reservationId: reservation.id);
                if (success && mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('تم إلغاء الحجز بنجاح.'),
                      backgroundColor: Colors.green,
                    ),
                  );
                  context.pop();
                } else if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        'فشل إلغاء الحجز: ${provider.submissionError ?? 'خطأ غير معروف'}',
                      ),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
              },
            ),
          ],
        );
      },
    );
  }

  void _showStatusChangeDialog(
      BuildContext context, ReservationDetail reservation) {
    // Different available status changes based on current status
    List<ReservationStatus> availableStatuses = [];
    String dialogTitle = 'تغيير حالة الحجز';

    switch (reservation.status) {
      case ReservationStatus.active:
        availableStatuses = [
          ReservationStatus.cancelled,
          ReservationStatus.withCustomer
        ];
        break;
      case ReservationStatus.withCustomer:
        availableStatuses = [ReservationStatus.completed];
        break;
      default:
        // No status changes available for completed or cancelled reservations
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('لا يمكن تغيير الحالة للحجوزات المكتملة أو الملغاة.'),
            backgroundColor: Colors.orange,
          ),
        );
        return;
    }

    String? changeReason;
    ReservationStatus? selectedStatus;

    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return StatefulBuilder(builder: (context, setState) {
          return AlertDialog(
            title: Text(dialogTitle),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('اختر الحالة الجديدة:'),
                  const SizedBox(height: 10),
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
                    );
                  }).toList(),
                  const SizedBox(height: 10),
                  TextField(
                    decoration: const InputDecoration(
                      labelText: 'سبب التغيير (اختياري)',
                      border: OutlineInputBorder(),
                    ),
                    maxLines: 2,
                    onChanged: (value) {
                      changeReason = value;
                    },
                  ),
                ],
              ),
            ),
            actions: <Widget>[
              TextButton(
                child: const Text('إلغاء'),
                onPressed: () {
                  Navigator.of(dialogContext).pop();
                },
              ),
              TextButton(
                child: const Text('تأكيد'),
                onPressed: selectedStatus == null
                    ? null
                    : () async {
                        Navigator.of(dialogContext).pop();
                        await _changeReservationStatus(
                            reservation.id, selectedStatus!, changeReason);
                      },
              ),
            ],
          );
        });
      },
    );
  }

  Future<void> _changeReservationStatus(int reservationId,
      ReservationStatus newStatus, String? changeReason) async {
    final provider = Provider.of<ReservationProvider>(context, listen: false);
    final success = await provider.changeReservationStatus(
      reservationId: reservationId,
      status: newStatus,
      changeReason: changeReason,
    );

    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
              'تم تغيير حالة الحجز إلى ${newStatus.toDisplayString()} بنجاح.'),
          backgroundColor: Colors.green,
        ),
      );
      // Refresh the details to show updated information
      setState(() {
        _fetchDetailsFuture = _fetchDetails();
      });
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'فشل تغيير حالة الحجز: ${provider.submissionError ?? 'خطأ غير معروف'}',
          ),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final reservationProvider = context.watch<ReservationProvider>();
    final reservation = reservationProvider.selectedReservation;

    return BaseScreen(
      title: 'تفاصيل الحجز',
      actions: [],
      body: FutureBuilder(
        future: _fetchDetailsFuture,
        builder: (context, snapshot) {
          if (reservationProvider.isLoadingDetails) {
            return const Center(child: CircularProgressIndicator());
          } else if (reservationProvider.detailError != null) {
            return Center(
              child: ErrorBox(
                message: reservationProvider.detailError!,
                onClose: () {
                  setState(() {
                    _fetchDetailsFuture = _fetchDetails();
                  });
                },
              ),
            );
          }

          return ResponsiveBuilder(
            mobileBuilder: (context) => MobileReservationDetailLayout(
              reservation: reservation,
              confirmCancellation: _confirmCancellation,
              getStatusColor: _getStatusColor,
              detailError: reservationProvider.detailError,
              refreshDetails: _fetchDetails,
              isLoading: reservationProvider.isLoadingDetails,
              showStatusChangeDialog: _showStatusChangeDialog,
            ),
            desktopBuilder: (context) => DesktopReservationDetailLayout(
              reservation: reservation,
              confirmCancellation: _confirmCancellation,
              getStatusColor: _getStatusColor,
              detailError: reservationProvider.detailError,
              refreshDetails: _fetchDetails,
              isLoading: reservationProvider.isLoadingDetails,
              showStatusChangeDialog: _showStatusChangeDialog,
            ),
          );
        },
      ),
    );
  }
}
