import 'package:flutter/material.dart';
import 'package:mahaly/models/contact_model.dart';
import 'package:provider/provider.dart';
import 'package:mahaly/const/router.dart';
import 'package:mahaly/controllers/contact_provider.dart';
import 'package:mahaly/screens/base_screen.dart';
import 'package:mahaly/screens/vendor/list/vendor_list_desktop_layout.dart';
import 'package:mahaly/screens/vendor/list/vendor_list_mobile_layout.dart';
import 'package:mahaly/utils/responsive/responsive_utils.dart';
import 'package:easy_localization/easy_localization.dart';

class VendorListScreen extends StatefulWidget {
  const VendorListScreen({super.key});

  @override
  _VendorListScreenState createState() => _VendorListScreenState();
}

class _VendorListScreenState extends State<VendorListScreen>
    with SingleTickerProviderStateMixin {
  final TextEditingController _searchController = TextEditingController();
  late TabController _tabController;
  bool _sortAscending = true;
  int _sortColumnIndex = 0;
  String _currentFilter = 'all';

  @override
  void initState() {
    super.initState();

    // Initialize TabController for filtering tabs
    _tabController = TabController(length: 3, vsync: this);
    _tabController.addListener(() {
      if (!_tabController.indexIsChanging) {
        setState(() {
          switch (_tabController.index) {
            case 0:
              _currentFilter = 'all';
              break;
            case 1:
              _currentFilter = 'debt';
              break;
            case 2:
              _currentFilter = 'no_debt';
              break;
          }
          _filterVendors();
        });
      }
    });

    // Fetch vendors as soon as the screen is loaded
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ContactProvider>().fetchContacts();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _filterVendors() {
    final String searchText = _searchController.text;
    context.read<ContactProvider>().filterVendors(searchText, _currentFilter);
  }

  void _sort<T>(int columnIndex, bool ascending, List<ContactModel> vendors) {
    vendors.sort((a, b) {
      final Comparable<T> aValue = _getValue<T>(a, columnIndex);
      final Comparable<T> bValue = _getValue<T>(b, columnIndex);
      return ascending
          ? aValue.compareTo(bValue as T)
          : bValue.compareTo(aValue as T);
    });
    setState(() {
      _sortColumnIndex = columnIndex;
      _sortAscending = ascending;
    });
  }

  Comparable<T> _getValue<T>(ContactModel vendor, int columnIndex) {
    switch (columnIndex) {
      case 0:
        return vendor.name as Comparable<T>;
      case 1:
        return vendor.balance as Comparable<T>;
      default:
        return vendor.name as Comparable<T>;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final vendorProvider = Provider.of<ContactProvider>(context);

    return BaseScreen(
      title: 'vendorListTitle'.tr(),
      body: RefreshIndicator(
        onRefresh: () => vendorProvider.fetchContacts(),
        child: ResponsiveBuilder(
          mobileBuilder: (context) => VendorMobileLayout(
            tabController: _tabController,
            searchController: _searchController,
            onFilterChanged: _filterVendors,
            sortAscending: _sortAscending,
            sortColumnIndex: _sortColumnIndex,
            onSort: _sort,
          ),
          desktopBuilder: (context) => VendorListDesktopLayout(
            tabController: _tabController,
            searchController: _searchController,
            onFilterChanged: _filterVendors,
            sortAscending: _sortAscending,
            sortColumnIndex: _sortColumnIndex,
            onSort: _sort,
          ),
        ),
      ),
      floatingActionButtons: [
        FloatingActionButton.extended(
          onPressed: () async {
            final added = await navigateTo('/vendor-form');
            if (added == true) context.read<ContactProvider>().fetchContacts();
          },
          backgroundColor: theme.primaryColor,
          label: Text(
            'addVendor'.tr(),
            style:
                theme.textTheme.labelLarge?.copyWith(color: colors.onPrimary),
          ),
          icon: Icon(Icons.person_add, color: colors.onPrimary),
        ),
      ],
    );
  }
}
