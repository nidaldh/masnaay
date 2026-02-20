import 'package:flutter/material.dart';
import 'package:mahaly/providers/visit_provider.dart';
import 'package:provider/provider.dart';
import 'package:mahaly/screens/base_screen.dart';
import 'package:mahaly/screens/visit/list/layouts/visit_list_mobile_layout.dart';
import 'package:mahaly/screens/visit/list/layouts/visit_list_desktop_layout.dart';
import 'package:mahaly/models/contact_model.dart';
import 'package:mahaly/utils/responsive/responsive_utils.dart';
import 'package:easy_localization/easy_localization.dart';

class VisitListScreen extends StatefulWidget {
  const VisitListScreen({super.key});

  @override
  _VisitListScreenState createState() => _VisitListScreenState();
}

class _VisitListScreenState extends State<VisitListScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  String _filterBy = 'all';
  DateTimeRange? _selectedDateRange;
  ContactModel? _selectedContact;
  bool? _hasNotesFilter;

  @override
  void initState() {
    super.initState();
    // Fetch visits as soon as the screen is loaded
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<VisitProvider>().fetchVisits();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged(String query) {
    setState(() {
      _searchQuery = query;
    });
    // Apply search filter in provider
    context.read<VisitProvider>().searchVisits(query);
  }

  void _onFilterChanged(String filterBy) {
    setState(() {
      _filterBy = filterBy;
    });
    context.read<VisitProvider>().filterVisits(filterBy);
  }

  void _clearFilters() {
    setState(() {
      _searchQuery = '';
      _filterBy = 'all';
      _selectedDateRange = null;
      _selectedContact = null;
      _hasNotesFilter = null;
    });
    _searchController.clear();
    context.read<VisitProvider>().clearFilters();
  }

  @override
  Widget build(BuildContext context) {
    return ResponsiveBuilder(
      mobileBuilder: (context) => VisitListMobileLayout(
        searchController: _searchController,
        onSearchChanged: _onSearchChanged,
        onFilterChanged: _onFilterChanged,
        onClearFilters: _clearFilters,
        searchQuery: _searchQuery,
        filterBy: _filterBy,
      ),
      desktopBuilder: (context) => VisitListDesktopLayout(
        searchController: _searchController,
        onSearchChanged: _onSearchChanged,
        onFilterChanged: _onFilterChanged,
        onClearFilters: _clearFilters,
        searchQuery: _searchQuery,
        filterBy: _filterBy,
      ),
    );
  }
}
