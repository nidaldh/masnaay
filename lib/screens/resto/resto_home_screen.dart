import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mahaly/screens/base_screen.dart';
import 'package:mahaly/screens/sales_screen.dart';
import 'package:mahaly/utils/api_serice.dart';
import 'package:mahaly/utils/user_manager.dart';
import 'package:mahaly/widgets/app_navigation_drawer.dart';
import 'package:mahaly/widgets/customized_input_field.dart';

//todo: product list and form
//todo: add order
class RestaurantHomeScreen extends StatefulWidget {
  const RestaurantHomeScreen({super.key});

  @override
  _RestaurantHomeScreenState createState() => _RestaurantHomeScreenState();
}

class _RestaurantHomeScreenState extends State<RestaurantHomeScreen> {
  String totalSales = '';
  List<dynamic> soldProducts = [];
  String totalExpenses = '';
  List<dynamic> expenses = [];
  final ApiService _apiService = ApiService();

  @override
  void initState() {
    super.initState();
    fetchSalesData();
  }

  Future<void> fetchSalesData() async {
    try {
      final response =
          await _apiService.getRequest('/api/restaurant-home/sales-data');
      if (response.statusCode == 200) {
        final data = response.data;
        setState(() {
          totalSales = data['totalSales'].toString();
          soldProducts = data['soldProducts'];
          totalExpenses = data['totalExpenses'].toString();
          expenses = data['expanses'];
        });
      } else {
        throw Exception('فشل في تحميل بيانات المبيعات');
      }
    } catch (e,s) {
      _apiService.logError(e, s);
    }
  }

  @override
  Widget build(BuildContext context) {
    return BaseScreen(
      title: UserManager.store?.storeName ?? '',
      actions: [
        IconButton(
          icon: const Icon(Icons.refresh),
          onPressed: () {
            fetchSalesData();
          },
        ),
      ],
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSummaryCard(
              title: 'إجمالي المبيعات',
              value: totalSales,
              icon: Icons.attach_money,
              color: Colors.green,
            ),
            _buildSummaryCard(
              title: 'إجمالي المصاريف',
              value: totalExpenses,
              icon: Icons.money_off,
              color: Colors.red,
            ),
            _buildSoldProductsList(),
            _buildExpenseList(),
          ],
        ),
      ),
      drawer: const AppNavigationDrawer(),
      floatingActionButtons: [
        FloatingActionButton(
          onPressed: () => Get.to(() => const SalesScreen()),
          backgroundColor: Colors.orange,
          heroTag: null,
          child: const Icon(Icons.shopping_cart),
        ),
      ],
    );
  }

  Widget _buildSummaryCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          children: [
            Icon(icon, color: color, size: 40),
            const SizedBox(width: 16),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                Text(
                  value,
                  style: TextStyle(fontSize: 16, color: color),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSoldProductsList() {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'المنتجات المباعة',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            ListView.builder(
              shrinkWrap: true,
              itemCount: soldProducts.length,
              itemBuilder: (context, index) {
                final product = soldProducts[index];
                return ListTile(
                  title: Text(product['name']),
                  subtitle: Text('الكمية: ${product['quantity']}'),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildExpenseList() {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'المصاريف',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            ListView.builder(
              shrinkWrap: true,
              itemCount: expenses.length,
              itemBuilder: (context, index) {
                final expense = expenses[index];
                return ListTile(
                  title: Text(expense['name']),
                  subtitle: Text(
                      'الإجمالي: ${expense['total']}, المدفوع: ${expense['paid_amount']}'),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFloatingActionButtons() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        FloatingActionButton(
          heroTag: 'addExpense',
          onPressed: () {
            _showAddExpenseDialog(context);
          },
          backgroundColor: Colors.red,
          child: const Icon(Icons.money_off),
        ),
        const SizedBox(height: 10),
        FloatingActionButton(
          heroTag: 'addSale',
          onPressed: () {
            _showAddSaleDialog(context);
          },
          backgroundColor: Colors.green,
          child: const Icon(Icons.attach_money),
        ),
      ],
    );
  }

  void _showAddExpenseDialog(BuildContext context) {
    final TextEditingController amountController = TextEditingController();
    final TextEditingController descriptionController = TextEditingController();

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          title: const Text('إضافة مصروف'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: amountController,
                decoration: const InputDecoration(labelText: 'المبلغ'),
              ),
              TextField(
                controller: descriptionController,
                decoration: const InputDecoration(labelText: 'الوصف'),
              ),
            ],
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: const Text('إلغاء'),
            ),
            ElevatedButton(
              onPressed: () {
                // Add expense logic
                Navigator.of(context).pop();
              },
              child: const Text('إضافة'),
            ),
          ],
        );
      },
    );
  }

  void _showAddSaleDialog(BuildContext context) {
    final TextEditingController amountController = TextEditingController();
    final TextEditingController descriptionController = TextEditingController();

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          title: const Text('إضافة بيع'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CustomizedInputField(
                controller: amountController,
                isNumber: true,
                decoration: const InputDecoration(
                  labelText: 'المبلغ',
                  prefixIcon: Icon(Icons.attach_money),
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: descriptionController,
                decoration: const InputDecoration(
                  labelText: 'الوصف',
                  prefixIcon: Icon(Icons.description),
                ),
              ),
            ],
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: const Text('إلغاء'),
            ),
            ElevatedButton(
              onPressed: () {
                // Add sale logic
                Navigator.of(context).pop();
              },
              child: const Text('إضافة'),
            ),
          ],
        );
      },
    );
  }
}
