import 'package:flutter/material.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/widgets/customized_input_field.dart';

var _dropdownBorderRadius = Radius.circular(Sizes.radius_10);
var _bottomSheetBorderRadius =
    BorderRadius.vertical(top: Radius.circular(Sizes.radius_20));

class GenericDropdownField<T> extends StatefulWidget {
  final String label;
  final T? selectedValue;
  final Function(T?) onValueChanged;
  final String? errorText;
  final bool isDesktop;
  final List<T> options;
  final String Function(T) getDisplayText;
  final String Function(T) getSearchText;
  final Widget Function(T)? buildLeadingIcon;
  final String? noValueText;
  final String? placeholderText;
  final String? searchHintText;
  final String? addNewHintText;
  final String? addNewButtonText;
  final String? noOptionsText;
  final Function(String)? onAddNew;
  final bool showAddNew;
  final bool showNoValueOption;

  const GenericDropdownField({
    super.key,
    required this.label,
    this.selectedValue,
    required this.onValueChanged,
    this.errorText,
    this.isDesktop = false,
    required this.options,
    required this.getDisplayText,
    required this.getSearchText,
    this.buildLeadingIcon,
    this.noValueText,
    this.placeholderText,
    this.searchHintText,
    this.addNewHintText,
    this.addNewButtonText,
    this.noOptionsText,
    this.onAddNew,
    this.showAddNew = false,
    this.showNoValueOption = false,
  });

  @override
  State<GenericDropdownField<T>> createState() =>
      _GenericDropdownFieldState<T>();
}

class _GenericDropdownFieldState<T> extends State<GenericDropdownField<T>> {
  late final TextEditingController _controller;

  bool get hasError => widget.errorText != null;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => _showOptionsBottomSheet(context),
      child: Column(
        spacing: Sizes.size_8,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            widget.label,
            style: TextStyle(fontSize: Sizes.textSize_16),
          ),
          Container(
            padding: EdgeInsets.symmetric(
              horizontal: Sizes.paddingAll_10,
              vertical: Sizes.paddingAll_10,
            ),
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border.all(
                color: hasError ? Colors.red : Colors.black,
              ),
              borderRadius: BorderRadius.circular(_dropdownBorderRadius.x),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        widget.selectedValue != null
                            ? widget.getDisplayText(widget.selectedValue as T)
                            : (widget.placeholderText ??
                                'اختر ${widget.label}'),
                        style: _dropdownTextStyle,
                      ),
                    ),
                    Icon(
                      Icons.arrow_drop_down,
                      color: Colors.grey.shade600,
                    ),
                  ],
                ),
              ],
            ),
          ),
          if (hasError)
            Padding(
              padding: EdgeInsets.only(top: Sizes.size_8),
              child: Text(
                widget.errorText!,
                style: TextStyle(
                  color: Colors.red,
                  fontSize: Sizes.textSize_12,
                ),
              ),
            ),
        ],
      ),
    );
  }

  TextStyle get _dropdownTextStyle => TextStyle(
        fontSize: Sizes.textSize_16,
        color: widget.selectedValue == null
            ? Colors.grey.shade600
            : Colors.black87,
      );

  void _showOptionsBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: RoundedRectangleBorder(
        borderRadius: _bottomSheetBorderRadius,
      ),
      builder: (context) => _OptionsBottomSheet<T>(
        selectedValue: widget.selectedValue,
        onValueChanged: widget.onValueChanged,
        options: widget.options,
        getDisplayText: widget.getDisplayText,
        getSearchText: widget.getSearchText,
        buildLeadingIcon: widget.buildLeadingIcon,
        noValueText: widget.noValueText,
        searchHintText: widget.searchHintText,
        addNewHintText: widget.addNewHintText,
        addNewButtonText: widget.addNewButtonText,
        noOptionsText: widget.noOptionsText,
        onAddNew: widget.onAddNew,
        showAddNew: widget.showAddNew,
        showNoValueOption: widget.showNoValueOption,
        controller: _controller,
      ),
    );
  }
}

class _OptionsBottomSheet<T> extends StatefulWidget {
  final T? selectedValue;
  final Function(T?) onValueChanged;
  final List<T> options;
  final String Function(T) getDisplayText;
  final String Function(T) getSearchText;
  final Widget Function(T)? buildLeadingIcon;
  final String? noValueText;
  final String? searchHintText;
  final String? addNewHintText;
  final String? addNewButtonText;
  final String? noOptionsText;
  final Function(String)? onAddNew;
  final bool showAddNew;
  final bool showNoValueOption;
  final TextEditingController controller;

  const _OptionsBottomSheet({
    required this.selectedValue,
    required this.onValueChanged,
    required this.options,
    required this.getDisplayText,
    required this.getSearchText,
    this.buildLeadingIcon,
    this.noValueText,
    this.searchHintText,
    this.addNewHintText,
    this.addNewButtonText,
    this.noOptionsText,
    this.onAddNew,
    this.showAddNew = false,
    this.showNoValueOption = false,
    required this.controller,
  });

  @override
  State<_OptionsBottomSheet<T>> createState() => _OptionsBottomSheetState<T>();
}

class _OptionsBottomSheetState<T> extends State<_OptionsBottomSheet<T>> {
  late final TextEditingController _searchController;
  late List<T> _filteredOptions;
  final FocusNode _searchFocusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController();
    _filteredOptions = List.from(widget.options);
  }

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  void _filterOptions(String query) {
    setState(() {
      _filteredOptions = widget.options
          .where((option) => widget
              .getSearchText(option)
              .toLowerCase()
              .contains(query.toLowerCase()))
          .toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Container(
        padding: EdgeInsets.all(Sizes.paddingAll_16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildHandleIndicator(),
            _buildHeader(context),
            _buildSearchField(),
            _buildOptionsList(),
            if (widget.showAddNew) _buildAddNewSection(),
          ],
        ),
      ),
    );
  }

  Widget _buildHandleIndicator() => Container(
        width: Sizes.size_40,
        height: Sizes.size_5,
        decoration: BoxDecoration(
          color: Colors.grey[300],
          borderRadius: BorderRadius.circular(Sizes.radius_8),
        ),
      );

  Widget _buildHeader(BuildContext context) => Padding(
        padding: EdgeInsets.symmetric(vertical: Sizes.paddingAll_12),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'اختر خيار',
              style: TextStyle(
                fontSize: Sizes.textSize_18,
                fontWeight: FontWeight.bold,
              ),
            ),
            IconButton(
              icon: const Icon(Icons.close),
              onPressed: () => Navigator.pop(context),
            ),
          ],
        ),
      );

  Widget _buildSearchField() => TextField(
        controller: _searchController,
        focusNode: _searchFocusNode,
        decoration: InputDecoration(
          labelText: widget.searchHintText ?? 'بحث',
          prefixIcon: const Icon(Icons.search),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(_dropdownBorderRadius.x),
          ),
        ),
        onChanged: _filterOptions,
      );

  Widget _buildOptionsList() => Expanded(
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: Sizes.paddingAll_16),
          child: _filteredOptions.isNotEmpty || widget.showNoValueOption
              ? ListView.separated(
                  physics: const BouncingScrollPhysics(),
                  itemCount: _filteredOptions.length +
                      (widget.showNoValueOption ? 1 : 0),
                  separatorBuilder: (_, __) => Divider(height: Sizes.size_1),
                  itemBuilder: (context, index) {
                    if (widget.showNoValueOption && index == 0) {
                      return ListTile(
                        title: Text(widget.noValueText ?? 'بدون قيمة'),
                        leading: Icon(
                          Icons.clear,
                          color: Colors.grey[600],
                        ),
                        onTap: () => _selectOption(null),
                      );
                    }

                    final optionIndex =
                        widget.showNoValueOption ? index - 1 : index;
                    final option = _filteredOptions[optionIndex];
                    return ListTile(
                      title: Text(widget.getDisplayText(option)),
                      leading: widget.buildLeadingIcon?.call(option),
                      onTap: () => _selectOption(option),
                    );
                  },
                )
              : Center(
                  child: Text(
                    widget.noOptionsText ?? 'لا توجد خيارات',
                    style: TextStyle(color: Colors.grey),
                  ),
                ),
        ),
      );

  Widget _buildAddNewSection() => Column(
        children: [
          const Divider(),
          Padding(
            padding: EdgeInsets.symmetric(vertical: Sizes.paddingAll_16),
            child: CustomizedInputField(
              controller: widget.controller,
              labelText: widget.addNewHintText ?? 'أضف خيار جديد',
            ),
          ),
          ElevatedButton.icon(
            onPressed: _addNewOption,
            icon: const Icon(Icons.add),
            label: Text(widget.addNewButtonText ?? 'أضف'),
            style: ElevatedButton.styleFrom(
              minimumSize: Size(double.infinity, Sizes.size_40),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(_dropdownBorderRadius.x),
              ),
            ),
          ),
        ],
      );

  void _selectOption(T? option) {
    widget.onValueChanged(option);
    Navigator.pop(context);
  }

  void _addNewOption() {
    final newOption = widget.controller.text.trim();
    if (newOption.isEmpty) return;

    widget.onAddNew?.call(newOption);
    Navigator.pop(context);
  }
}
