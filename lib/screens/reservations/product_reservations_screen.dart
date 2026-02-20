import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:mahaly/models/product/product_model.dart';
import 'package:mahaly/models/reservation/reservation_status.dart';
import 'package:mahaly/providers/product_provider.dart';
import 'package:mahaly/screens/base_screen.dart';
import 'package:mahaly/widgets/barcode_scanner_dialog.dart';
import 'package:mahaly/widgets/sales/date_dropdowns.dart';
import 'package:mahaly/widgets/sales/product_autocomplete_field.dart';
import 'package:provider/provider.dart';
import '../../providers/reservation_provider.dart';
import '../../utils/responsive_utils.dart';
import '../../utils/sizes.dart';
import 'desktop_product_reservations_layout.dart';
import 'mobile_product_reservations_layout.dart';

class ProductReservationsScreen extends StatefulWidget {
  final String? productId;
  final String? productName;

  const ProductReservationsScreen({
    super.key,
    this.productId,
    this.productName,
  });

  @override
  State<ProductReservationsScreen> createState() =>
      _ProductReservationsScreenState();
}

class _ProductReservationsScreenState extends State<ProductReservationsScreen> {
  late Future<void> _fetchReservationsFuture;
  ReservationStatus? _selectedStatus;
  DateTime? _fromDate;
  DateTime? _toDate;
  ProductModel? _selectedProduct;
  final TextEditingController _searchController = TextEditingController();
  String? _currentProductId;
  String? _currentProductName;

  // Date filter variables
  int? _startDay;
  int? _startMonth;
  int? _startYear;
  int? _endDay;
  int? _endMonth;
  int? _endYear;

  @override
  void initState() {
    super.initState();
    _currentProductId = widget.productId;
    _currentProductName = widget.productName;
    _fetchProductsFuture().then((_) {
      _fetchReservationsFuture = _fetchReservations();
    });
  }

  Future<void> _fetchProductsFuture() async {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        final productProvider =
            Provider.of<ProductProvider>(context, listen: false);
        return productProvider.fetchProducts();
      }
    });
  }

  // Gets start date based on dropdown selections
  DateTime? get _startDateFilter {
    if (_startYear != null && _startMonth != null && _startDay != null) {
      return DateTime(_startYear!, _startMonth!, _startDay!);
    }
    return null;
  }

  // Gets end date based on dropdown selections
  DateTime? get _endDateFilter {
    if (_endYear != null && _endMonth != null && _endDay != null) {
      return DateTime(_endYear!, _endMonth!, _endDay!);
    }
    return null;
  }

  Future<void> _fetchReservations() async {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _currentProductId != null) {
        final provider =
            Provider.of<ReservationProvider>(context, listen: false);
        provider.fetchProductReservations(
          productId: _currentProductId,
          status: _selectedStatus?.name,
          fromDate: _startDateFilter,
          toDate: _endDateFilter,
        );
      }
    });
  }

  void _resetFilters() {
    setState(() {
      _selectedStatus = null;
      _startDay = null;
      _startMonth = null;
      _startYear = null;
      _endDay = null;
      _endMonth = null;
      _endYear = null;
    });
    _fetchReservationsFuture = _fetchReservations();
  }

  void _handleProductSelected(ProductModel product) {
    setState(() {
      _selectedProduct = product;
      _currentProductId = product.id;
      _currentProductName = product.name;
      _fetchReservationsFuture = _fetchReservations();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BaseScreen(
      title: _currentProductName != null
          ? 'حجوزات $_currentProductName'
          : 'حجوزات المنتج',
      actions: [
        IconButton(
          icon: const Icon(Icons.refresh),
          tooltip: 'تحديث',
          onPressed: () {
            setState(() {
              _fetchReservationsFuture = _fetchReservations();
            });
          },
        ),
      ],
      body: Column(
        children: [
          if (_currentProductId == null) _buildProductSearch(context),
          if (_currentProductId != null)
            Expanded(
              child: FutureBuilder(
                future: _fetchReservationsFuture,
                builder: (context, snapshot) {
                  return ResponsiveBuilder(
                    mobileBuilder: (context) => MobileProductReservationsLayout(
                      refreshReservations: () {
                        setState(() {
                          _fetchReservationsFuture = _fetchReservations();
                        });
                      },
                      selectedStatus: _selectedStatus,
                      onStatusChanged: (status) {
                        setState(() {
                          _selectedStatus = status;
                          _fetchReservationsFuture = _fetchReservations();
                        });
                      },
                      startDay: _startDay,
                      startMonth: _startMonth,
                      startYear: _startYear,
                      endDay: _endDay,
                      endMonth: _endMonth,
                      endYear: _endYear,
                      onStartDayChanged: (day) {
                        setState(() {
                          _startDay = day;
                        });
                      },
                      onStartMonthChanged: (month) {
                        setState(() {
                          _startMonth = month;
                          // Adjust day if it exceeds days in the selected month
                          if (_startDay != null && _startYear != null) {
                            final daysInMonth =
                                DateDropdowns.daysInMonth(_startYear, month);
                            if (_startDay! > daysInMonth) {
                              _startDay = daysInMonth;
                            }
                          }
                        });
                      },
                      onStartYearChanged: (year) {
                        setState(() {
                          _startYear = year;
                          // Adjust day for leap years
                          if (_startDay != null &&
                              _startMonth == 2 &&
                              _startDay! > 28) {
                            final daysInMonth =
                                DateDropdowns.daysInMonth(year, _startMonth);
                            if (_startDay! > daysInMonth) {
                              _startDay = daysInMonth;
                            }
                          }
                        });
                      },
                      onEndDayChanged: (day) {
                        setState(() {
                          _endDay = day;
                        });
                      },
                      onEndMonthChanged: (month) {
                        setState(() {
                          _endMonth = month;
                          // Adjust day if it exceeds days in the selected month
                          if (_endDay != null && _endYear != null) {
                            final daysInMonth =
                                DateDropdowns.daysInMonth(_endYear, month);
                            if (_endDay! > daysInMonth) {
                              _endDay = daysInMonth;
                            }
                          }
                        });
                      },
                      onEndYearChanged: (year) {
                        setState(() {
                          _endYear = year;
                          // Adjust day for leap years
                          if (_endDay != null &&
                              _endMonth == 2 &&
                              _endDay! > 28) {
                            final daysInMonth =
                                DateDropdowns.daysInMonth(year, _endMonth);
                            if (_endDay! > daysInMonth) {
                              _endDay = daysInMonth;
                            }
                          }
                        });
                      },
                      onApplyFilters: () {
                        setState(() {
                          _fetchReservationsFuture = _fetchReservations();
                        });
                      },
                      onResetFilters: _resetFilters,
                      onClearProduct: () {
                        setState(() {
                          _selectedProduct = null;
                          _currentProductId = null;
                          _currentProductName = null;
                        });
                      },
                    ),
                    desktopBuilder: (context) =>
                        DesktopProductReservationsLayout(
                      refreshReservations: () {
                        setState(() {
                          _fetchReservationsFuture = _fetchReservations();
                        });
                      },
                      selectedStatus: _selectedStatus,
                      onStatusChanged: (status) {
                        setState(() {
                          _selectedStatus = status;
                          _fetchReservationsFuture = _fetchReservations();
                        });
                      },
                      startDay: _startDay,
                      startMonth: _startMonth,
                      startYear: _startYear,
                      endDay: _endDay,
                      endMonth: _endMonth,
                      endYear: _endYear,
                      onStartDayChanged: (day) {
                        setState(() {
                          _startDay = day;
                        });
                      },
                      onStartMonthChanged: (month) {
                        setState(() {
                          _startMonth = month;
                          // Adjust day if it exceeds days in the selected month
                          if (_startDay != null && _startYear != null) {
                            final daysInMonth =
                                DateDropdowns.daysInMonth(_startYear, month);
                            if (_startDay! > daysInMonth) {
                              _startDay = daysInMonth;
                            }
                          }
                        });
                      },
                      onStartYearChanged: (year) {
                        setState(() {
                          _startYear = year;
                          // Adjust day for leap years
                          if (_startDay != null &&
                              _startMonth == 2 &&
                              _startDay! > 28) {
                            final daysInMonth =
                                DateDropdowns.daysInMonth(year, _startMonth);
                            if (_startDay! > daysInMonth) {
                              _startDay = daysInMonth;
                            }
                          }
                        });
                      },
                      onEndDayChanged: (day) {
                        setState(() {
                          _endDay = day;
                        });
                      },
                      onEndMonthChanged: (month) {
                        setState(() {
                          _endMonth = month;
                          // Adjust day if it exceeds days in the selected month
                          if (_endDay != null && _endYear != null) {
                            final daysInMonth =
                                DateDropdowns.daysInMonth(_endYear, month);
                            if (_endDay! > daysInMonth) {
                              _endDay = daysInMonth;
                            }
                          }
                        });
                      },
                      onEndYearChanged: (year) {
                        setState(() {
                          _endYear = year;
                          // Adjust day for leap years
                          if (_endDay != null &&
                              _endMonth == 2 &&
                              _endDay! > 28) {
                            final daysInMonth =
                                DateDropdowns.daysInMonth(year, _endMonth);
                            if (_endDay! > daysInMonth) {
                              _endDay = daysInMonth;
                            }
                          }
                        });
                      },
                      onApplyFilters: () {
                        setState(() {
                          _fetchReservationsFuture = _fetchReservations();
                        });
                      },
                      onResetFilters: _resetFilters,
                      onClearProduct: () {
                        setState(() {
                          _selectedProduct = null;
                          _currentProductId = null;
                          _currentProductName = null;
                        });
                      },
                    ),
                  );
                },
              ),
            ),
          if (_currentProductId == null)
            Expanded(
              child: Center(
                child: Text(
                  'الرجاء اختيار منتج للبحث عن حجوزاته',
                  style: TextStyle(
                    fontSize: Sizes.textSize_18,
                    color: Colors.grey[600],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildProductSearch(BuildContext context) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: EdgeInsets.all(Sizes.paddingAll_5),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Expanded(
                  child: ProductAutocompleteField(
                    searchController: _searchController,
                    selectedProduct: _selectedProduct,
                    onSelected: _handleProductSelected,
                    displayStringForOption: (product) => product.name,
                    filterOption: (product, query) {
                      final lowerQuery = query.toLowerCase();
                      return product.name
                              .toLowerCase()
                              .contains(lowerQuery) ||
                          ((product.barcodes ?? []).any((barcode) =>
                              barcode.toLowerCase().contains(lowerQuery)));
                    },
                  ),
                ),
                SizedBox(width: Sizes.width_8),
                Padding(
                  padding: EdgeInsets.only(top: Sizes.paddingTop_8),
                  // Align with text field
                  child: BarcodeScannerIconButton(
                    onBarcodeDetected: (barcode) {
                      final product =
                          context.read<ProductProvider>().products.firstWhere(
                                (product) =>
                                    product.barcodes!.contains(barcode),
                              );
                      _handleProductSelected(product);
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
