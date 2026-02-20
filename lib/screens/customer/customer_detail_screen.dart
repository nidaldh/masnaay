import 'package:flutter/material.dart';
import 'package:mahaly/const/router.dart';
import 'package:mahaly/controllers/customer_provider.dart';
import 'package:mahaly/models/customer_model.dart';
import 'package:mahaly/screens/base_screen.dart';
import 'package:mahaly/utils/customer_statement_service.dart';
import 'package:mahaly/utils/date_formatter.dart';
import 'package:mahaly/utils/number_formatter.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher_string.dart';

class CustomerDetailScreen extends StatefulWidget {
  final dynamic customerId;

  const CustomerDetailScreen({super.key, required this.customerId});

  @override
  State<CustomerDetailScreen> createState() => _CustomerDetailScreenState();
}

class _CustomerDetailScreenState extends State<CustomerDetailScreen> {
  late CustomerProvider customerProvider;
  CustomerModel? customer;
  bool isLoading = true;
  bool isGeneratingStatement = false;

  @override
  void initState() {
    super.initState();
    // Fetch data when initialized
    WidgetsBinding.instance.addPostFrameCallback((_) {
      customerProvider = Provider.of<CustomerProvider>(context, listen: false);
      _fetchCustomerData();
    });
  }

  Future<void> _fetchCustomerData() async {
    setState(() => isLoading = true);

    final fetchedCustomer =
        await customerProvider.fetchCustomerDetails(widget.customerId);
    if (fetchedCustomer != null) {
      setState(() {
        customer = fetchedCustomer;
      });
    }

    await customerProvider.getCustomerOrders(widget.customerId);
    setState(() => isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme colorScheme = Theme.of(context).colorScheme;
    customerProvider = Provider.of<CustomerProvider>(context);

    if (isLoading || customer == null) {
      return BaseScreen(
        title: 'تفاصيل الزبون',
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Stack(
      children: [
        BaseScreen(
          title: 'تفاصيل الزبون',
          actions: [
            _buildActionsDropDown(colorScheme),
          ],
          body: RefreshIndicator(
            onRefresh: _fetchCustomerData,
            child: ListView(
              children: [
                Padding(
                  padding:
                      EdgeInsets.symmetric(horizontal: Sizes.paddingAll_16),
                  child: _buildCustomerDetailCard(context, colorScheme),
                ),
                SizedBox(height: Sizes.height_16),
                Padding(
                  padding:
                      EdgeInsets.symmetric(horizontal: Sizes.paddingAll_16),
                  child: _buildActionButtonsRow(context, colorScheme),
                ),
                SizedBox(height: Sizes.height_16),
                _buildOrdersSection(context, colorScheme),
              ],
            ),
          ),
        ),

        // Overlay loading indicator when generating statement
        if (isGeneratingStatement)
          Container(
            color: Colors.black.withOpacity(0.5),
            child: Center(
              child: Card(
                elevation: 8,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(Sizes.radius_16),
                ),
                child: Padding(
                  padding: EdgeInsets.all(Sizes.paddingAll_20),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CircularProgressIndicator(),
                      SizedBox(height: Sizes.height_16),
                      Text(
                        'جاري إنشاء كشف الحساب...',
                        style: TextStyle(
                          fontSize: Sizes.textSize_16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildOrdersSection(BuildContext context, ColorScheme colorScheme) {
    return _buildDecoratedCard(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Icon(Icons.shopping_cart, color: colorScheme.primary),
                SizedBox(width: Sizes.width_8),
                Text(
                  'الطلبات',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: Sizes.textSize_18,
                    color: colorScheme.primary,
                  ),
                ),
              ],
            ),
          ],
        ),
        _buildOrderList(colorScheme),
      ],
    );
  }

  Widget _buildActionButtonsRow(BuildContext context, ColorScheme colorScheme) {
    return Row(
      children: [
        Expanded(
          child: ElevatedButton.icon(
            onPressed: () {
              router.push(
                '/add-payment',
                extra: {
                  'customer': customer!,
                  'unpaidAmount': customer!.debt,
                },
              );
            },
            icon: const Icon(Icons.add),
            label: const Text('إضافة دفعة'),
            style: ElevatedButton.styleFrom(
              backgroundColor: colorScheme.primary,
              foregroundColor: colorScheme.onPrimary,
              padding: EdgeInsets.symmetric(vertical: Sizes.paddingAll_12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(Sizes.radius_8),
              ),
            ),
          ),
        ),
        SizedBox(width: Sizes.width_12),
        Expanded(
          child: OutlinedButton.icon(
            onPressed: () {
              router.pushNamed(
                'customer-payments',
                pathParameters: {
                  'customerId': customer!.id.toString(),
                },
              );
            },
            icon: const Icon(Icons.list),
            label: const Text('الدفعات'),
            style: OutlinedButton.styleFrom(
              padding: EdgeInsets.symmetric(vertical: Sizes.paddingAll_12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(Sizes.radius_8),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCustomerDetailCard(
      BuildContext context, ColorScheme colorScheme) {
    return _buildDecoratedCard(
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    customer!.name,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: Sizes.textSize_20,
                      color: colorScheme.onSurface,
                    ),
                  ),
                  SizedBox(height: Sizes.height_5),
                  Row(
                    children: [
                      Icon(Icons.phone,
                          size: Sizes.iconSize_20, color: colorScheme.primary),
                      SizedBox(width: Sizes.width_5),
                      GestureDetector(
                        onTap: () {
                          launchUrlString('tel:${customer!.phoneNumber}');
                        },
                        child: Text(
                          customer!.phoneNumber,
                          style: TextStyle(
                            fontSize: Sizes.textSize_14,
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
        Consumer<CustomerProvider>(
          builder: (context, provider, _) => Column(
            children: [
              _buildSummaryRow(
                'المشتريات',
                numberFormatter.format(provider.getTotalSales()),
                colorScheme.onSurface,
              ),
              if (customer!.debt > 0)
                _buildSummaryRow(
                  'المديونية',
                  numberFormatter.format(customer!.debt),
                  colorScheme.error,
                  isBold: true,
                ),
              if (customer!.debt < 0)
                _buildSummaryRow(
                  'الرصيد',
                  numberFormatter.format(customer!.debt),
                  colorScheme.primary,
                  isBold: true,
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildDecoratedCard({required List<Widget> children}) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(Sizes.radius_15),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: Sizes.radius_10,
            offset: Offset(0, Sizes.offset_2),
          ),
        ],
      ),
      padding: EdgeInsets.all(Sizes.paddingAll_16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: children,
      ),
    );
  }

  Widget _buildSummaryRow(
    String label,
    String value,
    Color valueColor, {
    bool isBold = false,
  }) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: Sizes.paddingAll_5),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: Sizes.textSize_14,
              fontWeight: FontWeight.w500,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: Sizes.textSize_14,
              fontWeight: isBold ? FontWeight.bold : FontWeight.w500,
              color: valueColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAddPaymentButton(BuildContext context, ColorScheme colorScheme) {
    return ElevatedButton.icon(
      onPressed: () {
        router.push(
          '/add-payment',
          extra: {
            'customer': customer!,
            'unpaidAmount': customer!.debt,
          },
        );
      },
      icon: const Icon(Icons.add),
      label: const Text('إضافة دفعة'),
      style: ElevatedButton.styleFrom(
        minimumSize: Size(double.infinity, Sizes.height_50),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(Sizes.radius_10),
        ),
      ),
    );
  }

  Widget _buildPaymenstButton(BuildContext context, ColorScheme colorScheme) {
    return ElevatedButton.icon(
      onPressed: () {
        router.pushNamed(
          'customer-payments',
          pathParameters: {
            'customerId': customer!.id.toString(),
          },
        );
      },
      icon: const Icon(Icons.list),
      label: const Text(' الدفعات'),
      style: ElevatedButton.styleFrom(
        minimumSize: Size(double.infinity, Sizes.height_50),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(Sizes.radius_10),
        ),
      ),
    );
  }

  Widget _buildOrderList(ColorScheme colorScheme) {
    return Consumer<CustomerProvider>(
      builder: (context, provider, child) {
        if (provider.isLoadingCustomer) {
          return const Center(child: CircularProgressIndicator());
        }

        if (provider.orders.isEmpty) {
          return _buildNoOrdersView(colorScheme);
        }

        return SingleChildScrollView(
          scrollDirection: Axis.vertical,
          child: DataTable(
            headingRowColor: WidgetStateColor.resolveWith(
              (states) => colorScheme.primary.withOpacity(0.1),
            ),
            columns: const [
              DataColumn(label: Text('التاريخ')),
              DataColumn(label: Text('المجموع')),
              DataColumn(label: Text('الإجراءات')),
            ],
            rows: List<DataRow>.generate(
              provider.orders.length,
              (index) {
                final order = provider.orders[index];
                final formattedDate = dateFormatter.format(order.date);
                return DataRow(
                  color: WidgetStateColor.resolveWith(
                    (states) => index.isEven
                        ? colorScheme.surface.withAlpha(10)
                        : Colors.grey.withAlpha(30),
                  ),
                  cells: [
                    DataCell(Text(formattedDate)),
                    DataCell(Text(numberFormatter.format(order.totalPrice))),
                    DataCell(
                      IconButton(
                        icon: Icon(Icons.info_outline_rounded,
                            color: colorScheme.primary),
                        onPressed: () {
                          router.pushNamed(
                            'order',
                            pathParameters: {
                              'id': order.id.toString(),
                            },
                          );
                        },
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        );
      },
    );
  }

  Widget _buildNoOrdersView(ColorScheme colorScheme) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        spacing: Sizes.height_10,
        children: [
          Icon(
            Icons.info_outline,
            color: colorScheme.primary,
            size: Sizes.iconSize_43,
          ),
          Text(
            'لم يتم العثور على طلبات.',
            style: TextStyle(
              fontSize: Sizes.textSize_18,
              color: colorScheme.onSurface.withValues(alpha: 0.7),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionsDropDown(colorScheme) {
    return PopupMenuButton<String>(
      icon: const Icon(Icons.more_vert, color: Colors.white),
      onSelected: (value) async {
        switch (value) {
          case 'edit':
            final result = await router.push(
              '/customer-form',
              extra: customer,
            );
            if (result == 'updated') {
              final newCustomer =
                  await customerProvider.fetchCustomerDetails(customer!.id);
              if (newCustomer != null) {
                setState(() {
                  customer = newCustomer;
                });
              }
            }
            break;
          case 'statement':
            // Show loading indicator and handle statement generation
            _generateCustomerStatement();
            return;
        }
      },
      itemBuilder: (BuildContext context) => [
        PopupMenuItem<String>(
          value: 'edit',
          child: Row(
            children: [
              Icon(Icons.edit, color: colorScheme.primary),
              SizedBox(width: Sizes.width_8),
              const Text('تعديل'),
            ],
          ),
        ),
        PopupMenuItem<String>(
          value: 'statement',
          child: Row(
            children: [
              Icon(Icons.description, color: colorScheme.primary),
              SizedBox(width: Sizes.width_8),
              const Text('كشف حساب'),
            ],
          ),
        ),
      ],
    );
  }

  // Add this new method to handle statement generation with loading state
  Future<void> _generateCustomerStatement() async {
    if (isGeneratingStatement) return;

    setState(() {
      isGeneratingStatement = true;
    });

    try {
      await CustomerStatementService.generateAndShareStatement(customer!.id);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('فشل في إنشاء كشف الحساب: ${e.toString()}'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          isGeneratingStatement = false;
        });
      }
    }
  }
}
