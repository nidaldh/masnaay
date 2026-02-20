import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:mahaly/screens/base_screen.dart';
import 'package:provider/provider.dart';
import '../../providers/reservation_provider.dart';
import '../../utils/responsive/responsive_utils.dart';
import './mobile_reservation_list_layout.dart';
import './desktop_reservation_list_layout.dart';

class ReservationListScreen extends StatefulWidget {
  const ReservationListScreen({super.key});

  @override
  State<ReservationListScreen> createState() => _ReservationListScreenState();
}

class _ReservationListScreenState extends State<ReservationListScreen> {
  late Future<void> _fetchReservationsFuture;

  @override
  void initState() {
    super.initState();
    _fetchReservationsFuture = _fetchReservations();
  }

  Future<void> _fetchReservations() async {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        Provider.of<ReservationProvider>(context, listen: false)
            .fetchReservations();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return BaseScreen(
      title: 'الحجوزات',
      actions: [
        IconButton(
          icon: const Icon(Icons.add),
          tooltip: 'إضافة حجز جديد',
          onPressed: () => context.push('/reservations/add'),
        ),
        IconButton(
          icon: const Icon(Icons.refresh),
          tooltip: 'تحديث',
          onPressed: () =>
              Provider.of<ReservationProvider>(context, listen: false)
                  .fetchReservations(),
        ),
      ],
      body: FutureBuilder(
        future: _fetchReservationsFuture,
        builder: (context, snapshot) {
          return ResponsiveBuilder(
            mobileBuilder: (context) => MobileReservationListLayout(
              refreshReservations: () {
                setState(() {
                  _fetchReservationsFuture = _fetchReservations();
                });
              },
            ),
            desktopBuilder: (context) => DesktopReservationListLayout(
              refreshReservations: () {
                setState(() {
                  _fetchReservationsFuture = _fetchReservations();
                });
              },
            ),
          );
        },
      ),
    );
  }
}
