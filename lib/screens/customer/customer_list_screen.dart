import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mahaly/const/router.dart';
import 'package:mahaly/controllers/customer_controller.dart';
import 'package:mahaly/models/customer_model.dart';
import 'package:mahaly/screens/base_screen.dart';
import 'package:mahaly/utils/sizes.dart';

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
      padding: EdgeInsets.all(Sizes.paddingAll_8),
      child: TextField(
        controller: searchController,
        decoration: InputDecoration(
          labelText: 'بحث عن الزبائن',
          prefixIcon: const Icon(Icons.search),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(Sizes.radius_20),
          ),
          filled: true,
          fillColor: colorScheme.surfaceVariant,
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
          return Padding(
            padding: EdgeInsets.symmetric(horizontal: Sizes.horizontal_16),
            child: LinearProgressIndicator(
              color: colorScheme.primary,
              backgroundColor: colorScheme.surfaceVariant.withOpacity(0.3),
            ),
          );
        }
        return const SizedBox.shrink();
      },
    );
  }

  Widget _buildCustomerList(ColorScheme colorScheme) {
    return GetBuilder<CustomerController>(
      initState: (_) {
        Future.microtask(() {
          customerController.fetchCustomers();
        });
      },
      id: 'customers_list',
      builder: (controller) {
        if (controller.filteredCustomers.isEmpty) {
          return _buildEmptyState(colorScheme);
        }
        return ListView.separated(
          padding: EdgeInsets.all(Sizes.paddingAll_8),
          itemCount: controller.filteredCustomers.length,
          separatorBuilder: (context, index) => Divider(
            thickness: Sizes.size_1,
            color: colorScheme.onSurface.withOpacity(0.2),
          ),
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
          Icon(Icons.person_off_outlined,
              color: colorScheme.primary, size: Sizes.iconSize_90),
          SizedBox(height: Sizes.size_16),
          Text(
            'لم يتم العثور على زبائن',
            style: TextStyle(
              fontSize: Sizes.textSize_20,
              fontWeight: FontWeight.w500,
              color: colorScheme.onSurface.withOpacity(0.7),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCustomerCard(CustomerModel customer, ColorScheme colorScheme) {
    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Sizes.radius_16),
      ),
      elevation: Sizes.elevation_3,
      shadowColor: colorScheme.shadow.withOpacity(0.1),
      child: ListTile(
        title: Text(
          customer.name,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: Sizes.textSize_14,
            color: colorScheme.onSurface,
          ),
        ),
        subtitle: Text(
          customer.phoneNumber,
          style: TextStyle(
            color: colorScheme.onSurface.withOpacity(0.6),
            fontSize: Sizes.textSize_12,
          ),
        ),
        trailing: (customer.debt > 0)
            ? Text(
                'دين: ${customer.debt}',
                style: TextStyle(
                  color: colorScheme.error,
                  fontWeight: FontWeight.bold,
                  fontSize: Sizes.textSize_12,
                ),
              )
            : null,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new, color: colorScheme.primary),
          onPressed: () {
            router.push('/customer', extra: customer);
          },
        ),
        onTap: () {
          router.push('/customer', extra: customer);
        },
      ),
    );
  }

  Widget _buildFloatingActionButton(ColorScheme colorScheme) {
    return FloatingActionButton.extended(
      onPressed: () {
        router.push('/customer-form');
      },
      backgroundColor: colorScheme.secondary,
      icon: Icon(Icons.add, color: colorScheme.onSecondary),
      label: Text(
        'إضافة زبون',
        style: TextStyle(color: colorScheme.onSecondary),
      ),
    );
  }
}
