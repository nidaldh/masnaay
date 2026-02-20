import 'package:flutter/material.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/screens/store/widgets/status_header_card.dart';
import 'package:mahaly/screens/store/widgets/status_info_card.dart';

class StoreStatusDesktopLayout extends StatelessWidget {
  const StoreStatusDesktopLayout({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.all(Sizes.paddingAll_24),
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
