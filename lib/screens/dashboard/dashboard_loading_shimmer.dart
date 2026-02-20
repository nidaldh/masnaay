import 'package:flutter/material.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:shimmer/shimmer.dart';

class DashboardLoadingShimmer extends StatelessWidget {
  final bool isDesktop;

  const DashboardLoadingShimmer({
    Key? key,
    this.isDesktop = false,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    if (isDesktop) {
      return _buildDesktopShimmer(context);
    } else {
      return _buildMobileShimmer(context);
    }
  }

  Widget _buildMobileShimmer(BuildContext context) {
    return ListView.separated(
      padding: EdgeInsets.all(Sizes.paddingAll_16),
      itemCount: 5,
      physics: const NeverScrollableScrollPhysics(),
      separatorBuilder: (_, __) => SizedBox(height: Sizes.height_16),
      itemBuilder: (_, index) => _buildShimmerCard(context, index),
    );
  }

  Widget _buildDesktopShimmer(BuildContext context) {
    return Padding(
      padding: EdgeInsets.all(Sizes.paddingAll_20),
      child: GridView.builder(
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
          crossAxisSpacing: Sizes.width_16,
          mainAxisSpacing: Sizes.height_16,
          childAspectRatio: 1.5,
        ),
        itemCount: 6,
        itemBuilder: (_, index) => _buildShimmerCard(context, index),
      ),
    );
  }

  Widget _buildShimmerCard(BuildContext context, int index) {
    final colors = [
      Colors.blue.shade200,
      Colors.orange.shade200,
      Colors.red.shade200,
      Colors.green.shade200,
      Colors.purple.shade200,
      Colors.brown.shade200,
    ];

    final baseColor = colors[index % colors.length].withOpacity(0.3);
    final highlightColor = Colors.white.withOpacity(0.6);

    return Shimmer.fromColors(
      baseColor: baseColor,
      highlightColor: highlightColor,
      period: Duration(milliseconds: 1500 + (index * 200)),
      child: Card(
        elevation: Sizes.elevation_3,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(Sizes.radius_15),
        ),
        child: Padding(
          padding: EdgeInsets.all(Sizes.paddingAll_16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    width: isDesktop ? Sizes.size_50 : Sizes.size_40,
                    height: isDesktop ? Sizes.size_50 : Sizes.size_40,
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                    ),
                  ),
                  SizedBox(width: Sizes.width_12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: Sizes.width_120,
                          height: isDesktop ? Sizes.height_20 : Sizes.height_16,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(Sizes.radius_8),
                          ),
                        ),
                        SizedBox(height: Sizes.height_8),
                        Container(
                          width: Sizes.width_90,
                          height: isDesktop ? Sizes.height_12 : Sizes.height_10,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(Sizes.radius_8),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              Container(
                width: isDesktop ? Sizes.width_140 : Sizes.width_120,
                height: isDesktop ? Sizes.height_30 : Sizes.height_24,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(Sizes.radius_8),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
