import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:mahaly/const/router.dart';
import 'package:mahaly/providers/vendor_provider.dart';
import 'package:mahaly/screens/base_screen.dart';
import 'package:mahaly/utils/sizes.dart';

class VendorListScreen extends StatefulWidget {
  const VendorListScreen({super.key});

  @override
  _VendorListScreenState createState() => _VendorListScreenState();
}

class _VendorListScreenState extends State<VendorListScreen> {
  final TextEditingController searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      Provider.of<VendorProvider>(context, listen: false).fetchVendors();
    });
  }

  void filterVendors(String query) {
    final vendorProvider = Provider.of<VendorProvider>(context, listen: false);
    vendorProvider.filterVendors(query);
  }

  @override
  Widget build(BuildContext context) {
    final vendorProvider = Provider.of<VendorProvider>(context);
    final theme = Theme.of(context);

    return BaseScreen(
      title: 'قائمة الموردين',
      body: Column(
        children: [
          Padding(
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
                    filterVendors('');
                  },
                ),
              ),
              onChanged: (value) {
                filterVendors(value);
              },
            ),
          ),
          vendorProvider.isLoading
              ? Center(child: CircularProgressIndicator())
              : vendorProvider.filteredVendors.isEmpty
                  ? Center(child: Text('لا يوجد موردين حاليًا'))
                  : Expanded(
                      child: ListView.builder(
                        padding: EdgeInsets.all(Sizes.paddingAll_16),
                        itemCount: vendorProvider.filteredVendors.length,
                        itemBuilder: (context, index) {
                          final vendor = vendorProvider.filteredVendors[index];
                          return Card(
                            margin: EdgeInsets.symmetric(
                              vertical: Sizes.paddingAll_8,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius:
                                  BorderRadius.circular(Sizes.radius_10),
                            ),
                            child: ListTile(
                              onTap: () {
                                router
                                    .pushNamed('vendor-info', pathParameters: {
                                  'vendorId': vendor.id.toString(),
                                });
                              },
                              contentPadding:
                                  EdgeInsets.all(Sizes.paddingAll_16),
                              title: Text(
                                vendor.name,
                                style: theme.textTheme.bodyLarge?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              subtitle: Text(
                                vendor.phone,
                                style: theme.textTheme.bodyMedium,
                              ),
                              trailing: vendor.debt > 0
                                  ? Text(
                                      '₪${vendor.debt.toStringAsFixed(1)}',
                                      style:
                                          theme.textTheme.bodyMedium?.copyWith(
                                        color: Colors.red,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    )
                                  : null,
                            ),
                          );
                        },
                      ),
                    ),
        ],
      ),
      floatingActionButtons: [
        FloatingActionButton(
          onPressed: () async {
            final add = await router.push('/vendor-form');
            if (add == true) {
              vendorProvider.fetchVendors();
            }
          },
          child: Icon(Icons.add),
        ),
      ],
    );
  }
}
