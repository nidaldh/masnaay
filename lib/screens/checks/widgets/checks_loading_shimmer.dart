import 'package:flutter/material.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/utils/responsive/responsive_utils.dart';

class ChecksLoadingShimmer extends StatelessWidget {
  final bool isDesktop;

  const ChecksLoadingShimmer({
    super.key,
    this.isDesktop = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    if (isDesktop) {
      return _buildDesktopShimmer(theme, context);
    } else {
      return _buildMobileShimmer(theme);
    }
  }

  Widget _buildDesktopShimmer(ThemeData theme, BuildContext context) {
    return SingleChildScrollView(
      padding: ResponsiveUtils.getPaddingForScreenType(context),
      child: DataTable(
        columns: [
          DataColumn(
              label: Container(
                  width: 100, height: 20, color: theme.colorScheme.surface)),
          DataColumn(
              label: Container(
                  width: 80, height: 20, color: theme.colorScheme.surface)),
          DataColumn(
              label: Container(
                  width: 100, height: 20, color: theme.colorScheme.surface)),
          DataColumn(
              label: Container(
                  width: 120, height: 20, color: theme.colorScheme.surface)),
          DataColumn(
              label: Container(
                  width: 150, height: 20, color: theme.colorScheme.surface)),
          DataColumn(
              label: Container(
                  width: 80, height: 20, color: theme.colorScheme.surface)),
          DataColumn(
              label: Container(
                  width: 100, height: 20, color: theme.colorScheme.surface)),
        ],
        rows: List.generate(
            5,
            (index) => DataRow(
                  cells: List.generate(
                      7,
                      (cellIndex) => DataCell(
                            Container(
                              width: 100,
                              height: 20,
                              decoration: BoxDecoration(
                                color: theme.colorScheme.surface,
                                borderRadius:
                                    BorderRadius.circular(Sizes.radius_4),
                              ),
                            ),
                          )),
                )),
      ),
    );
  }

  Widget _buildMobileShimmer(ThemeData theme) {
    return Builder(
      builder: (context) => ListView.builder(
        padding: ResponsiveUtils.getPaddingForScreenType(context),
        itemCount: 5,
        itemBuilder: (context, index) {
          return Card(
            margin: EdgeInsets.only(bottom: Sizes.paddingAll_16),
            child: Padding(
              padding: EdgeInsets.all(Sizes.paddingAll_16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        width: 120,
                        height: 24,
                        decoration: BoxDecoration(
                          color: theme.colorScheme.surface,
                          borderRadius: BorderRadius.circular(Sizes.radius_4),
                        ),
                      ),
                      Container(
                        width: 100,
                        height: 24,
                        decoration: BoxDecoration(
                          color: theme.colorScheme.surface,
                          borderRadius: BorderRadius.circular(Sizes.radius_4),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: Sizes.height_16),
                  Container(
                    width: double.infinity,
                    height: 60,
                    decoration: BoxDecoration(
                      color: theme.colorScheme.surface,
                      borderRadius: BorderRadius.circular(Sizes.radius_4),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
