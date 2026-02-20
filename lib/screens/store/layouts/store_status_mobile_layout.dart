import 'package:flutter/material.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/screens/store/widgets/status_header_card.dart';
import 'package:mahaly/screens/store/widgets/status_info_card.dart';

class StoreStatusMobileLayout extends StatelessWidget {
  const StoreStatusMobileLayout({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: EdgeInsets.all(Sizes.paddingAll_16),
      child: Column(
        children: [
          const StatusHeaderCard(),
          SizedBox(height: Sizes.height_16),
          const StatusInfoCard(),
        ],
      ),
    );
  }
}
