import 'package:flutter/material.dart';
import 'package:mahaly/const/router.dart';
import 'package:mahaly/screens/base_screen.dart';
import 'package:mahaly/utils/api_client.dart';

import 'package:mahaly/utils/user_manager.dart';
import 'package:mahaly/widgets/navigation/app_navigation_drawer.dart';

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

  @override
  void initState() {
    super.initState();
    fetchSalesData();
  }

  Future<void> fetchSalesData() async {
    try {
      final response = await ApiClient.get('/api/restaurant-home/sales-data');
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
    } catch (e, s) {
      ApiClient.logError(e, s);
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
              title: 'مجموع المبيعات',
              value: totalSales,
              icon: Icons.attach_money,
              color: Colors.green,
            ),
            _buildSummaryCard(
              title: 'مجموع المصاريف',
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
          onPressed: () => navigateTo('/sales'),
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
                  style: const TextStyle(
                      fontSize: 18, fontWeight: FontWeight.bold),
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
                      'المجموع: ${expense['total']}, المدفوع: ${expense['paid_amount']}'),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
