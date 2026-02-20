import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mahaly/controllers/customer_controller.dart';
import 'package:mahaly/screens/base_screen.dart';
import 'package:mahaly/screens/customer/customer_form_screen.dart';
import 'package:mahaly/screens/customer/customer_detail_screen.dart';

class CustomerListScreen extends StatelessWidget {
  final CustomerController customerController = Get.put(CustomerController());
  final TextEditingController searchController = TextEditingController();

  CustomerListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ColorScheme colorScheme = Theme.of(context).colorScheme;

    return BaseScreen(
      title: 'الزبائن',
      body: Column(
        children: [
          _buildSearchField(colorScheme),
          _buildLoadingIndicator(colorScheme),
          Expanded(child: _buildCustomerList(colorScheme)),
        ],
      ),
      floatingActionButtons: [_buildFloatingActionButton(colorScheme)],
    );
  }

  Widget _buildSearchField(ColorScheme colorScheme) {
    return Padding(
      padding: const EdgeInsets.all(2.0),
      child: TextField(
        controller: searchController,
        decoration: InputDecoration(
          labelText: 'بحث',
          prefixIcon: const Icon(Icons.search),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10.0),
          ),
          filled: true,
          fillColor: Colors.white,
          suffixIcon: IconButton(
            icon: const Icon(Icons.clear),
            onPressed: () {
              searchController.clear();
              customerController.filterCustomers('');
            },
          ),
        ),
        onChanged: (value) {
          customerController.filterCustomers(value);
        },
      ),
    );
  }

  Widget _buildLoadingIndicator(ColorScheme colorScheme) {
    return GetBuilder<CustomerController>(
      id: 'loading',
      builder: (controller) {
        if (controller.isLoading) {
          return LinearProgressIndicator(
            color: colorScheme.primary,
            backgroundColor: colorScheme.onPrimary.withOpacity(0.3),
          );
        }
        return const SizedBox.shrink();
      },
    );
  }

  Widget _buildCustomerList(ColorScheme colorScheme) {
    return GetBuilder<CustomerController>(
      id: 'customers_list',
      builder: (controller) {
        if (controller.filteredCustomers.isEmpty) {
          return _buildEmptyState(colorScheme);
        }
        return ListView.builder(
          itemCount: controller.filteredCustomers.length,
          itemBuilder: (context, index) {
            final customer = controller.filteredCustomers[index];
            return _buildCustomerCard(customer, colorScheme);
          },
        );
      },
    );
  }

  Widget _buildEmptyState(ColorScheme colorScheme) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.person_outline, color: colorScheme.primary, size: 50.0),
          const SizedBox(height: 16.0),
          Text(
            'لم يتم العثور على زبائن.',
            style: TextStyle(
              fontSize: 18.0,
              color: colorScheme.onSurface.withOpacity(0.7),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCustomerCard(customer, ColorScheme colorScheme) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 16.0),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12.0),
      ),
      elevation: 4.0,
      shadowColor: colorScheme.shadow.withOpacity(0.2),
      child: InkWell(
        borderRadius: BorderRadius.circular(12.0),
        onTap: () {
          Get.to(() => CustomerDetailScreen(customer: customer));
        },
        child: ListTile(
          contentPadding: const EdgeInsets.all(16.0),
          title: Text(
            customer.name,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 18.0,
              color: colorScheme.onSurface,
            ),
          ),
          trailing: Text(
            customer.phoneNumber,
            style: TextStyle(
              color: colorScheme.onSurface.withOpacity(0.7),
              fontSize: 16.0,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFloatingActionButton(ColorScheme colorScheme) {
    return FloatingActionButton(
      onPressed: () {
        Get.to(() => CustomerFormScreen());
      },
      backgroundColor: colorScheme.secondary,
      child: Icon(Icons.add, color: colorScheme.onSecondary),
    );
  }
}