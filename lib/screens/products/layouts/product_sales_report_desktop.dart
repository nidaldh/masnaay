import 'package:flutter/material.dart';
import 'package:mahaly/models/product/product_sales_model.dart';
import 'package:mahaly/utils/date_formatter.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';

class ProductSalesReportDesktopLayout extends StatelessWidget {
  final bool isLoading;
  final ProductSales? productSales;
  final DateTime startDate;
  final DateTime endDate;
  final String? productName;
  final Function(DateTime) onStartDateChanged;
  final Function(DateTime) onEndDateChanged;
  final Function(num) formatCurrency;

  const ProductSalesReportDesktopLayout({
    super.key,
    required this.isLoading,
    required this.productSales,
    required this.startDate,
    required this.endDate,
    required this.productName,
    required this.onStartDateChanged,
    required this.onEndDateChanged,
    required this.formatCurrency,
  });

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (productSales == null) {
      return Center(
        child: Text(
          'لا توجد بيانات مبيعات متاحة',
          style: TextStyle(
            fontSize: Sizes.textSize_16,
            color: Colors.grey[600],
          ),
          textAlign: TextAlign.center,
        ),
      );
    }

    final theme = Theme.of(context);

    return SingleChildScrollView(
      padding: EdgeInsets.all(Sizes.paddingAll_24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Product name and date range header
          _buildHeader(context),
          SizedBox(height: Sizes.height_24),
          // Dashboard with charts and summary
          _buildDashboard(context, theme),
          SizedBox(height: Sizes.height_24),
          // Data table
          _buildDataTable(context),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        // Product name with icon
        Expanded(
          flex: 3,
          child: Row(
            children: [
              Container(
                padding: EdgeInsets.all(Sizes.paddingAll_12),
                decoration: BoxDecoration(
                  color: Colors.blue.withAlpha(10),
                  borderRadius: BorderRadius.circular(Sizes.radius_12),
                ),
                child: Icon(
                  Icons.inventory,
                  color: Colors.blue[700],
                  size: Sizes.iconSize_24,
                ),
              ),
              SizedBox(width: Sizes.width_16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'تقرير مبيعات المنتج',
                      style: TextStyle(
                        fontSize: Sizes.textSize_14,
                        color: Colors.grey[600],
                      ),
                    ),
                    Text(
                      productName ?? 'المنتج',
                      style: TextStyle(
                        fontSize: Sizes.textSize_24,
                        fontWeight: FontWeight.bold,
                        color: Colors.blueGrey[800],
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        // Date range selectors
        Expanded(
          flex: 3,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              _buildDateSelector(
                  context, 'تاريخ البداية', startDate, onStartDateChanged),
              SizedBox(width: Sizes.width_16),
              _buildDateSelector(
                  context, 'تاريخ النهاية', endDate, onEndDateChanged),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildDateSelector(BuildContext context, String label,
      DateTime selectedDate, Function(DateTime) onDateChanged) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: Sizes.textSize_14,
            color: Colors.grey[600],
          ),
        ),
        SizedBox(height: Sizes.height_8),
        InkWell(
          onTap: () async {
            final picked = await showDatePicker(
              context: context,
              initialDate: selectedDate,
              firstDate: DateTime(2020),
              lastDate: DateTime.now().add(const Duration(days: 365)),
            );
            if (picked != null) {
              onDateChanged(picked);
            }
          },
          child: Container(
            padding: EdgeInsets.symmetric(
              horizontal: Sizes.horizontal_16,
              vertical: Sizes.vertical_12,
            ),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(Sizes.radius_8),
              border: Border.all(color: Colors.grey[300]!),
            ),
            child: Row(
              children: [
                Icon(Icons.calendar_today,
                    color: Colors.blue[600], size: Sizes.iconSize_16),
                SizedBox(width: Sizes.width_12),
                Text(
                  dateFormatter.format(selectedDate),
                  style: TextStyle(
                    fontSize: Sizes.textSize_14,
                    color: Colors.blueGrey[800],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDashboard(BuildContext context, ThemeData theme) {
    final averagePrice = productSales!.totalQuantity > 0
        ? productSales!.totalSales / productSales!.totalQuantity
        : 0.0;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Key stats cards
        Expanded(
          flex: 1,
          child: Column(
            children: [
              _buildStatCard(
                title: 'إجمالي المبيعات',
                value: formatCurrency(productSales!.totalSales),
                icon: Icons.attach_money,
                color: Colors.green,
                description: 'مجموع المبيعات خلال الفترة',
              ),
              SizedBox(height: Sizes.height_16),
              _buildStatCard(
                title: 'إجمالي الكمية',
                value: productSales!.totalQuantity.toString(),
                icon: Icons.shopping_cart,
                color: Colors.blue,
                description: 'مجموع الكميات المباعة',
              ),
              SizedBox(height: Sizes.height_16),
              _buildStatCard(
                title: 'متوسط السعر',
                value: formatCurrency(averagePrice),
                icon: Icons.price_change,
                color: Colors.purple,
                description: 'متوسط سعر البيع للوحدة',
              ),
            ],
          ),
        ),
        SizedBox(width: Sizes.width_24),
        // Chart
        Expanded(
          flex: 2,
          child: Card(
            elevation: 2,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(Sizes.radius_12),
            ),
            child: Padding(
              padding: EdgeInsets.all(Sizes.paddingAll_16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'مبيعات المنتج عبر الزمن',
                    style: TextStyle(
                      fontSize: Sizes.textSize_18,
                      fontWeight: FontWeight.bold,
                      color: Colors.blueGrey[800],
                    ),
                  ),
                  SizedBox(height: Sizes.height_8),
                  Text(
                    'مخطط المبيعات والكميات للفترة المحددة',
                    style: TextStyle(
                      fontSize: Sizes.textSize_14,
                      color: Colors.grey[600],
                    ),
                  ),
                  SizedBox(height: Sizes.height_24),
                  Container(
                    height: 300,
                    padding: EdgeInsets.all(Sizes.paddingAll_8),
                    child: _buildChart(context, theme),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildStatCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
    required String description,
  }) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Sizes.radius_12),
      ),
      child: Padding(
        padding: EdgeInsets.all(Sizes.paddingAll_16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: Sizes.textSize_16,
                    color: Colors.grey[700],
                  ),
                ),
                Container(
                  padding: EdgeInsets.all(Sizes.paddingAll_8),
                  decoration: BoxDecoration(
                    color: color.withAlpha(10),
                    borderRadius: BorderRadius.circular(Sizes.radius_8),
                  ),
                  child: Icon(icon, size: Sizes.iconSize_20, color: color),
                ),
              ],
            ),
            SizedBox(height: Sizes.height_12),
            Text(
              value,
              style: TextStyle(
                fontSize: Sizes.textSize_24,
                fontWeight: FontWeight.bold,
                color: Colors.blueGrey[800],
              ),
            ),
            SizedBox(height: Sizes.height_8),
            Text(
              description,
              style: TextStyle(
                fontSize: Sizes.textSize_12,
                color: Colors.grey[600],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildChart(BuildContext context, ThemeData theme) {
    // Process and merge data points by date
    final Map<String, _MergedSalesData> mergedSalesMap = {};

    // First pass: combine all sales with the same date
    for (var sale in productSales!.sales) {
      if (mergedSalesMap.containsKey(sale.date)) {
        // Update existing entry by adding quantities and sales amounts
        mergedSalesMap[sale.date]!.quantity += sale.quantity;
        mergedSalesMap[sale.date]!.totalSales += sale.totalSales;
      } else {
        // Create a new entry
        mergedSalesMap[sale.date] = _MergedSalesData(
          date: sale.date,
          quantity: sale.quantity,
          totalSales: sale.totalSales,
        );
      }
    }

    // Convert the map to a sorted list (oldest date first)
    final List<_MergedSalesData> mergedSalesList = mergedSalesMap.values
        .toList()
      ..sort((a, b) => a.date.compareTo(b.date));

    // We'll show the most relevant data points based on date range span
    final salesData = _getSalesDataWithAppropriateGrouping(mergedSalesList);

    // Create spots for the line chart
    final List<FlSpot> salesSpots = [];
    final List<FlSpot> quantitySpots = [];

    // Find the max values for scaling
    num maxSales = 0;
    double maxQuantity = 0;

    for (var i = 0; i < salesData.length; i++) {
      final sale = salesData[i];
      maxSales = maxSales < sale.totalSales ? sale.totalSales : maxSales;
      maxQuantity =
          maxQuantity < sale.quantity ? sale.quantity.toDouble() : maxQuantity;

      salesSpots.add(FlSpot(i.toDouble(), sale.totalSales.toDouble()));
      quantitySpots.add(FlSpot(i.toDouble(), sale.quantity.toDouble()));
    }

    // Scale factors to keep both lines visible
    final salesScaleFactor = maxSales > 0 ? 100 / maxSales : 1;
    final quantityScaleFactor = maxQuantity > 0 ? 100 / maxQuantity : 1;

    // Normalized spots
    final List<FlSpot> normalizedSalesSpots = salesSpots
        .map((spot) => FlSpot(spot.x, spot.y * salesScaleFactor))
        .toList();
    final List<FlSpot> normalizedQuantitySpots = quantitySpots
        .map((spot) => FlSpot(spot.x, spot.y * quantityScaleFactor))
        .toList();

    // Determine x-axis label format based on data range
    final dateLabelFormat = _getDateLabelFormat(salesData);

    return salesData.isEmpty
        ? Center(
            child: Text(
              'لا توجد بيانات كافية للعرض',
              style: TextStyle(
                fontSize: Sizes.textSize_16,
                color: Colors.grey[600],
              ),
            ),
          )
        : LineChart(
            LineChartData(
              gridData: FlGridData(
                show: true,
                drawVerticalLine: true,
                getDrawingHorizontalLine: (value) {
                  return FlLine(
                    color: Colors.grey[300],
                    strokeWidth: 1,
                  );
                },
                getDrawingVerticalLine: (value) {
                  return FlLine(
                    color: Colors.grey[300],
                    strokeWidth: 1,
                  );
                },
              ),
              titlesData: FlTitlesData(
                show: true,
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 30,
                    getTitlesWidget: (double value, TitleMeta meta) {
                      // Show appropriate date labels for x-axis based on data range
                      if (value.toInt() >= 0 &&
                          value.toInt() < salesData.length) {
                        final dateStr = salesData[value.toInt()].date;

                        try {
                          final date = DateFormat('yyyy-MM-dd').parse(dateStr);
                          final formattedDate = dateLabelFormat.format(date);

                          // Only show some labels to avoid overcrowding
                          final shouldShow =
                              _shouldShowLabel(value.toInt(), salesData.length);
                          if (shouldShow) {
                            return Text(
                              formattedDate,
                              style: TextStyle(
                                color: Colors.grey[600],
                                fontSize: Sizes.textSize_12,
                              ),
                            );
                          }
                        } catch (e) {
                          // Fallback to raw date string if parsing fails
                          return Text(
                            dateStr,
                            style: TextStyle(
                              color: Colors.grey[600],
                              fontSize: Sizes.textSize_12,
                            ),
                          );
                        }
                      }
                      return const SizedBox();
                    },
                  ),
                ),
                leftTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    getTitlesWidget: (double value, TitleMeta meta) {
                      return Text(
                        value % 20 == 0 ? '${value.toInt()}' : '',
                        style: TextStyle(
                          color: Colors.grey[600],
                          fontSize: Sizes.textSize_12,
                        ),
                      );
                    },
                    reservedSize: 40,
                  ),
                ),
                rightTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    getTitlesWidget: (double value, TitleMeta meta) {
                      // Right axis for quantities
                      if (maxQuantity > 0) {
                        final scaledValue =
                            (value / quantityScaleFactor).round();
                        return Text(
                          value % 20 == 0 ? '$scaledValue' : '',
                          style: TextStyle(
                            color: Colors.blue[600],
                            fontSize: Sizes.textSize_12,
                          ),
                        );
                      }
                      return const SizedBox();
                    },
                    reservedSize: 40,
                  ),
                ),
                topTitles: AxisTitles(
                  sideTitles: SideTitles(showTitles: false),
                ),
              ),
              borderData: FlBorderData(
                show: true,
                border: Border.all(color: Colors.grey[300]!),
              ),
              minX: 0,
              maxX: salesData.length - 1.0,
              minY: 0,
              maxY: 100, // Normalized to 100
              lineBarsData: [
                // Sales line
                LineChartBarData(
                  spots: normalizedSalesSpots,
                  isCurved: true,
                  color: Colors.green,
                  barWidth: 3,
                  isStrokeCapRound: true,
                  dotData: FlDotData(show: true),
                  belowBarData: BarAreaData(
                    show: true,
                    color: Colors.green.withAlpha(10),
                  ),
                ),
                // Quantity line
                LineChartBarData(
                  spots: normalizedQuantitySpots,
                  isCurved: true,
                  color: Colors.blue,
                  barWidth: 3,
                  isStrokeCapRound: true,
                  dotData: FlDotData(show: true),
                  belowBarData: BarAreaData(
                    show: true,
                    color: Colors.blue.withAlpha(10),
                  ),
                ),
              ],
              lineTouchData: LineTouchData(
                touchTooltipData: LineTouchTooltipData(
                  getTooltipItems: (List<LineBarSpot> touchedBarSpots) {
                    return touchedBarSpots.map((barSpot) {
                      final index = barSpot.x.toInt();
                      if (index >= 0 && index < salesData.length) {
                        final sale = salesData[index];

                        // Determine if this is sales or quantity spot
                        final bool isSalesSpot = barSpot.barIndex == 0;

                        final value = isSalesSpot
                            ? formatCurrency(sale.totalSales)
                            : sale.quantity.toString();

                        final label = isSalesSpot ? 'المبيعات' : 'الكمية';

                        return LineTooltipItem(
                          '$label: $value\n${sale.date}',
                          TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        );
                      }
                      return null;
                    }).toList();
                  },
                  // tooltipBgColor: Colors.blueGrey.shade700.withAlpha(8),
                ),
              ),
            ),
          );
  }

  // Determine whether to show a label at this position to avoid overcrowding
  bool _shouldShowLabel(int index, int totalCount) {
    if (totalCount <= 7) {
      // Show all labels if we have 7 or fewer data points
      return true;
    } else if (totalCount <= 15) {
      // Show every other label for medium-sized datasets
      return index % 2 == 0;
    } else if (totalCount <= 30) {
      // Show every 3rd label for larger datasets
      return index % 3 == 0;
    } else {
      // Show every 5th label for very large datasets
      return index % 5 == 0;
    }
  }

  // Get appropriate date format based on data range span
  DateFormat _getDateLabelFormat(List<_MergedSalesData> salesData) {
    if (salesData.isEmpty || salesData.length == 1) {
      return DateFormat('MM/dd'); // Default format
    }

    try {
      // Parse first and last dates to determine the range
      final firstDate = DateFormat('yyyy-MM-dd').parse(salesData.first.date);
      final lastDate = DateFormat('yyyy-MM-dd').parse(salesData.last.date);
      final difference = lastDate.difference(firstDate).inDays;

      if (difference <= 7) {
        // For a week or less, show day and month
        return DateFormat('dd/MM');
      } else if (difference <= 60) {
        // For 1-2 months, show day and month
        return DateFormat('dd/MM');
      } else if (difference <= 365) {
        // For less than a year, show month only
        return DateFormat('MMM');
      } else {
        // For multi-year data, show month and year
        return DateFormat('MMM yy');
      }
    } catch (e) {
      // Fallback format if parsing fails
      return DateFormat('MM/dd');
    }
  }

  // Get appropriate data grouping based on date range
  List<_MergedSalesData> _getSalesDataWithAppropriateGrouping(
      List<_MergedSalesData> originalData) {
    if (originalData.isEmpty || originalData.length == 1) {
      return originalData; // Not enough data to group
    }

    try {
      // Parse first and last dates to determine the range
      final firstDate = DateFormat('yyyy-MM-dd').parse(originalData.first.date);
      final lastDate = DateFormat('yyyy-MM-dd').parse(originalData.last.date);
      final differenceInDays = lastDate.difference(firstDate).inDays;

      // For small date ranges, use the original daily data
      if (differenceInDays <= 30 || originalData.length <= 15) {
        return originalData;
      }
      // For medium ranges (1-6 months), maybe group by week
      else if (differenceInDays <= 180) {
        // If we already have a reasonable number of data points, don't group
        if (originalData.length <= 20) {
          return originalData;
        }
        return _groupDataByWeek(originalData);
      }
      // For large ranges (6 months - 2 years), group by month
      else if (differenceInDays <= 730) {
        return _groupDataByMonth(originalData);
      }
      // For very large ranges (multi-year), group by year or quarter
      else {
        return _groupDataByYear(originalData);
      }
    } catch (e) {
      // Fallback to original data if parsing fails
      return originalData;
    }
  }

  // Group data by week (Sunday to Saturday)
  List<_MergedSalesData> _groupDataByWeek(List<_MergedSalesData> data) {
    final Map<String, _MergedSalesData> weeklyData = {};

    for (var sale in data) {
      try {
        final date = DateFormat('yyyy-MM-dd').parse(sale.date);

        // Find the start of the week (first day of the week that contains this date)
        final startOfWeek = date.subtract(Duration(days: date.weekday % 7));
        final weekKey = DateFormat('yyyy-MM-dd').format(startOfWeek);

        if (weeklyData.containsKey(weekKey)) {
          weeklyData[weekKey]!.quantity += sale.quantity;
          weeklyData[weekKey]!.totalSales += sale.totalSales;
        } else {
          weeklyData[weekKey] = _MergedSalesData(
            date: weekKey,
            quantity: sale.quantity,
            totalSales: sale.totalSales,
          );
        }
      } catch (e) {
        // Skip this data point if date parsing fails
        continue;
      }
    }

    // Sort the weekly data chronologically
    final result = weeklyData.values.toList()
      ..sort((a, b) => a.date.compareTo(b.date));

    return result;
  }

  // Group data by month
  List<_MergedSalesData> _groupDataByMonth(List<_MergedSalesData> data) {
    final Map<String, _MergedSalesData> monthlyData = {};

    for (var sale in data) {
      try {
        final date = DateFormat('yyyy-MM-dd').parse(sale.date);
        final monthKey =
            '${DateFormat('yyyy-MM').format(date)}-01'; // First day of month

        if (monthlyData.containsKey(monthKey)) {
          monthlyData[monthKey]!.quantity += sale.quantity;
          monthlyData[monthKey]!.totalSales += sale.totalSales;
        } else {
          monthlyData[monthKey] = _MergedSalesData(
            date: monthKey,
            quantity: sale.quantity,
            totalSales: sale.totalSales,
          );
        }
      } catch (e) {
        // Skip this data point if date parsing fails
        continue;
      }
    }

    // Sort the monthly data chronologically
    final result = monthlyData.values.toList()
      ..sort((a, b) => a.date.compareTo(b.date));

    return result;
  }

  // Group data by year
  List<_MergedSalesData> _groupDataByYear(List<_MergedSalesData> data) {
    final Map<String, _MergedSalesData> yearlyData = {};

    for (var sale in data) {
      try {
        final date = DateFormat('yyyy-MM-dd').parse(sale.date);
        final yearKey =
            '${DateFormat('yyyy').format(date)}-01-01'; // First day of year

        if (yearlyData.containsKey(yearKey)) {
          yearlyData[yearKey]!.quantity += sale.quantity;
          yearlyData[yearKey]!.totalSales += sale.totalSales;
        } else {
          yearlyData[yearKey] = _MergedSalesData(
            date: yearKey,
            quantity: sale.quantity,
            totalSales: sale.totalSales,
          );
        }
      } catch (e) {
        // Skip this data point if date parsing fails
        continue;
      }
    }

    // Sort the yearly data chronologically
    final result = yearlyData.values.toList()
      ..sort((a, b) => a.date.compareTo(b.date));

    return result;
  }

  Widget _buildDataTable(BuildContext context) {
    // Merge data by date for the table as well
    final Map<String, _MergedSalesData> mergedSalesMap = {};

    for (var sale in productSales!.sales) {
      if (mergedSalesMap.containsKey(sale.date)) {
        // Update existing entry by adding quantities and sales amounts
        mergedSalesMap[sale.date]!.quantity += sale.quantity;
        mergedSalesMap[sale.date]!.totalSales += sale.totalSales;
      } else {
        // Create a new entry
        mergedSalesMap[sale.date] = _MergedSalesData(
          date: sale.date,
          quantity: sale.quantity,
          totalSales: sale.totalSales,
        );
      }
    }

    // Convert the map to a sorted list (newest date first for table display)
    final List<_MergedSalesData> mergedSalesList = mergedSalesMap.values
        .toList()
      ..sort((a, b) => b.date.compareTo(a.date)); // Newest first

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Sizes.radius_12),
      ),
      child: Padding(
        padding: EdgeInsets.all(Sizes.paddingAll_16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'تفاصيل المبيعات',
              style: TextStyle(
                fontSize: Sizes.textSize_18,
                fontWeight: FontWeight.bold,
                color: Colors.blueGrey[800],
              ),
            ),
            SizedBox(height: Sizes.height_16),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: DataTable(
                columnSpacing: 20,
                headingRowColor: WidgetStateColor.resolveWith(
                    (states) => Colors.blueGrey.withAlpha(10)),
                headingRowHeight: 50,
                dataRowMinHeight: 56,
                dataRowMaxHeight: 56,
                border: TableBorder.all(color: Colors.grey.shade200),
                columns: const [
                  DataColumn(
                    label: Text(
                      'التاريخ',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                  DataColumn(
                    label: Text(
                      'الكمية',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    numeric: true,
                  ),
                  DataColumn(
                    label: Text(
                      'متوسط السعر',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    numeric: true,
                  ),
                  DataColumn(
                    label: Text(
                      'المجموع',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    numeric: true,
                  ),
                ],
                rows: mergedSalesList.asMap().entries.map((entry) {
                  final index = entry.key;
                  final sale = entry.value;
                  final avgPrice =
                      sale.quantity > 0 ? sale.totalSales / sale.quantity : 0.0;

                  return DataRow(
                    color: WidgetStateProperty.resolveWith<Color?>(
                      (Set<WidgetState> states) {
                        if (index.isEven) {
                          return Colors.grey.withAlpha(15);
                        }
                        return null;
                      },
                    ),
                    cells: [
                      DataCell(Text(sale.date)),
                      DataCell(Text(
                        sale.quantity.toString(),
                        textAlign: TextAlign.right,
                      )),
                      DataCell(Text(
                        formatCurrency(avgPrice),
                        style: TextStyle(color: Colors.blue[700]),
                      )),
                      DataCell(Text(
                        formatCurrency(sale.totalSales),
                        style: TextStyle(fontWeight: FontWeight.bold),
                      )),
                    ],
                  );
                }).toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Helper class to store merged sales data by date
class _MergedSalesData {
  final String date;
  int quantity;
  num totalSales;

  _MergedSalesData({
    required this.date,
    required this.quantity,
    required this.totalSales,
  });
}
