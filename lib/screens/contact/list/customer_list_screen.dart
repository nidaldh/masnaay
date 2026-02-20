import 'package:flutter/material.dart';
import 'package:mahaly/const/router.dart';
import 'package:mahaly/controllers/contact_provider.dart';
import 'package:mahaly/models/contact_model.dart';
import 'package:mahaly/screens/base_screen.dart';
import 'package:mahaly/screens/contact/list/customer_list_desktop_layout.dart';
import 'package:mahaly/screens/contact/list/customer_list_mobile_layout.dart';
import 'package:mahaly/utils/responsive/responsive_utils.dart';
import 'package:provider/provider.dart';

class CustomerListScreen extends StatefulWidget {
  const CustomerListScreen({super.key});

  @override
  State<CustomerListScreen> createState() => _CustomerListScreenState();
}

class _CustomerListScreenState extends State<CustomerListScreen>
    with SingleTickerProviderStateMixin {
  late final ContactProvider contactProvider;
  final TextEditingController searchController = TextEditingController();

  late TabController _tabController;
  bool _sortAscending = true;
  int _sortColumnIndex = 0;
  String _currentFilter = 'all';

  @override
  void initState() {
    super.initState();
    contactProvider =
        Provider.of<ContactProvider>(context, listen: false); // Initialize here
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
          _filterContacts();
        });
      }
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      contactProvider.fetchContacts(); // Now uses the initialized provider
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    searchController.dispose();
    super.dispose();
  }

  void _filterContacts() {
    final String searchText = searchController.text;
    contactProvider.filterContacts(searchText, _currentFilter);
  }

  void _sort<T>(int columnIndex, bool ascending, List<ContactModel> contacts) {
    contacts.sort((a, b) {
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

  Comparable<T> _getValue<T>(ContactModel contact, int columnIndex) {
    switch (columnIndex) {
      case 0:
        return contact.name as Comparable<T>;
      case 1:
        return contact.balance as Comparable<T>;
      default:
        return contact.name as Comparable<T>;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return BaseScreen(
      title: 'الزبائن',
      actions: [],
      body: ResponsiveBuilder(
        mobileBuilder: (context) => CustomerListMobileLayout(
          tabController: _tabController,
          searchController: searchController,
          onFilterChanged: _filterContacts,
          sortAscending: _sortAscending,
          sortColumnIndex: _sortColumnIndex,
          onSort: _sort,
        ),
        desktopBuilder: (context) => CustomerListDesktopLayout(
          tabController: _tabController,
          searchController: searchController,
          onFilterChanged: _filterContacts,
          sortAscending: _sortAscending,
          sortColumnIndex: _sortColumnIndex,
          onSort: _sort,
        ),
      ),
      floatingActionButtons: [
        FloatingActionButton.extended(
          onPressed: () async {
            final added = await navigateTo('/contact-form');
            if (added == true) {
              contactProvider.fetchContacts();
            }
          },
          backgroundColor: colorScheme.primary,
          label: Text(
            'إضافة زبون',
            style: TextStyle(color: colorScheme.onPrimary),
          ),
          icon: Icon(Icons.person_add, color: colorScheme.onPrimary),
        ),
      ],
    );
  }
}
