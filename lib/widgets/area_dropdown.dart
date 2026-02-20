import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:mahaly/models/area_model.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/utils/api_client.dart';

class AreaDropdown extends StatefulWidget {
  final AreaModel? selectedArea;
  final String? errorText;
  final void Function(AreaModel?) onChanged;
  final String? label;
  final int? cityId; // Optional city ID to filter areas

  const AreaDropdown({
    super.key,
    required this.selectedArea,
    required this.onChanged,
    this.errorText,
    this.label,
    this.cityId,
  });

  @override
  State<AreaDropdown> createState() => _AreaDropdownState();
}

class _AreaDropdownState extends State<AreaDropdown> {
  List<AreaModel> _areas = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    // Don't fetch areas in initState - wait for cityId to be set
    if (widget.cityId != null) {
      _fetchAreas();
    }
  }

  @override
  void didUpdateWidget(AreaDropdown oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Refresh areas if city ID changed
    if (oldWidget.cityId != widget.cityId) {
      _fetchAreas();
    }
  }

  Future<void> _fetchAreas() async {
    setState(() {
      _isLoading = true;
    });
    try {
      String url = '/api/v1/areas';
      if (widget.cityId != null) {
        url += '?city_id=${widget.cityId}';
      }

      final response = await ApiClient.get(url);
      if (response.statusCode == 200) {
        final List<dynamic> areasData = response.data['areas'];
        setState(() {
          _areas = areasData
              .map((areaData) => AreaModel.fromJson(areaData))
              .toList();
        });
      }
    } catch (e) {
      // ignore error, just show empty dropdown
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_areas.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey),
            borderRadius: BorderRadius.circular(Sizes.radius_8),
          ),
          padding: EdgeInsets.symmetric(horizontal: Sizes.paddingHorizontal_8),
          child: _isLoading
              ? Center(
                  child: Padding(
                    padding: EdgeInsets.all(Sizes.paddingAll_10),
                    child: const CircularProgressIndicator(),
                  ),
                )
              : DropdownButtonHideUnderline(
                  child: DropdownButton<AreaModel>(
                    isExpanded: true,
                    hint: Text(widget.label ?? 'selectArea'.tr()),
                    value: widget.selectedArea != null &&
                            _areas.any((a) => a.id == widget.selectedArea!.id)
                        ? _areas
                            .firstWhere((a) => a.id == widget.selectedArea!.id)
                        : null,
                    items: _areas
                        .map((area) => DropdownMenuItem<AreaModel>(
                              value: area,
                              child: Text(area.name),
                            ))
                        .toList(),
                    onChanged: widget.onChanged,
                  ),
                ),
        ),
        if (widget.errorText != null && widget.errorText!.isNotEmpty)
          Padding(
            padding: EdgeInsets.only(
              top: Sizes.paddingTop_8,
              right: Sizes.paddingHorizontal_8,
            ),
            child: Text(
              widget.errorText!,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Colors.red,
                  ),
            ),
          ),
      ],
    );
  }
}
