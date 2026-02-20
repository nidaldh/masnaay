import 'package:flutter/material.dart';
import 'package:mahaly/models/contact_model.dart';
import 'package:provider/provider.dart';
import 'package:mahaly/const/router.dart';
import 'package:mahaly/controllers/contact_provider.dart';
import 'package:mahaly/screens/base_screen.dart';
import 'package:mahaly/screens/contact/list/layouts/unified_contact_desktop_layout.dart';
import 'package:mahaly/screens/contact/list/layouts/unified_contact_mobile_layout.dart';
import 'package:mahaly/utils/responsive/responsive_utils.dart';
import 'package:mahaly/utils/user_manager.dart';
import 'package:easy_localization/easy_localization.dart';

class UnifiedContactListScreen extends StatefulWidget {
  final ContactType? initialContactType;

  const UnifiedContactListScreen({
    super.key,
    this.initialContactType,
  });

  @override
  _UnifiedContactListScreenState createState() =>
      _UnifiedContactListScreenState();
}

class _UnifiedContactListScreenState extends State<UnifiedContactListScreen>
    with SingleTickerProviderStateMixin {
  final TextEditingController _searchController = TextEditingController();
  late TabController _tabController;
  bool _sortAscending = true;
  int _sortColumnIndex = 0;
  String _currentFilter = 'all';
  ContactType _selectedContactType = ContactType.customer;

  @override
  void initState() {
    super.initState();

    // Set initial contact type from widget or default to customer
    _selectedContactType = widget.initialContactType ?? ContactType.customer;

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
          _filterContacts();
        });
      }
    });

    // Fetch contacts as soon as the screen is loaded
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

  void _filterContacts() {
    final String searchText = _searchController.text;
    context.read<ContactProvider>().filterContactsByType(
          _selectedContactType,
          searchText,
          _currentFilter,
        );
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
        return contact.phone as Comparable<T>;
      case 2:
        return contact.balance as Comparable<T>;
      default:
        return contact.name as Comparable<T>;
    }
  }

  void _onContactTypeChanged(ContactType newType) {
    setState(() {
      _selectedContactType = newType;
    });
    _filterContacts();
  }

  String _getScreenTitle() {
    return _selectedContactType == ContactType.customer
        ? 'customers'.tr()
        : 'vendors'.tr();
  }

  String _getAddButtonText() {
    return _selectedContactType == ContactType.customer
        ? 'addContact'.tr()
        : 'addVendor'.tr();
  }

  String _getFormRoute() {
    return _selectedContactType == ContactType.customer
        ? '/contact-form'
        : '/vendor-form';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final contactProvider = Provider.of<ContactProvider>(context);
    final store = UserManager.store;

    // Check if store features are enabled
    final bool customersEnabled = store?.enableCustomers ?? false;
    final bool vendorsEnabled = store?.enableVendors ?? false;

    // If neither customers nor vendors are enabled, show a message
    if (!customersEnabled && !vendorsEnabled) {
      return BaseScreen(
        title: 'contacts'.tr(),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.people_outline,
                size: 64,
                color: colors.onSurface.withOpacity(0.5),
              ),
              const SizedBox(height: 16),
              Text(
                'noContactFeaturesEnabled'.tr(),
                style: theme.textTheme.headlineSmall?.copyWith(
                  color: colors.onSurface.withOpacity(0.7),
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                'contactFeaturesDisabledMessage'.tr(),
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colors.onSurface.withOpacity(0.5),
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );
    }

    // If only one feature is enabled, set the contact type accordingly
    if (customersEnabled && !vendorsEnabled) {
      _selectedContactType = ContactType.customer;
    } else if (vendorsEnabled && !customersEnabled) {
      _selectedContactType = ContactType.vendor;
    }

    return BaseScreen(
      title: _getScreenTitle(),
      body: RefreshIndicator(
        onRefresh: () => contactProvider.fetchContacts(),
        child: ResponsiveBuilder(
          mobileBuilder: (context) => UnifiedContactMobileLayout(
            tabController: _tabController,
            searchController: _searchController,
            onFilterChanged: _filterContacts,
            sortAscending: _sortAscending,
            sortColumnIndex: _sortColumnIndex,
            onSort: _sort,
            selectedContactType: _selectedContactType,
            onContactTypeChanged: _onContactTypeChanged,
            customersEnabled: customersEnabled,
            vendorsEnabled: vendorsEnabled,
          ),
          desktopBuilder: (context) => UnifiedContactDesktopLayout(
            tabController: _tabController,
            searchController: _searchController,
            onFilterChanged: _filterContacts,
            sortAscending: _sortAscending,
            sortColumnIndex: _sortColumnIndex,
            onSort: _sort,
            selectedContactType: _selectedContactType,
            onContactTypeChanged: _onContactTypeChanged,
            customersEnabled: customersEnabled,
            vendorsEnabled: vendorsEnabled,
          ),
        ),
      ),
      floatingActionButtons: [
        FloatingActionButton.extended(
          onPressed: () async {
            final added = await navigateTo(_getFormRoute());
            if (added == true) {
              context.read<ContactProvider>().fetchContacts();
            }
          },
          backgroundColor: theme.primaryColor,
          label: Text(
            _getAddButtonText(),
            style:
                theme.textTheme.labelLarge?.copyWith(color: colors.onPrimary),
          ),
          icon: Icon(Icons.person_add, color: colors.onPrimary),
        ),
      ],
    );
  }
}
