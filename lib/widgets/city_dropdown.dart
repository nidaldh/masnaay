import 'package:flutter/material.dart';
import 'package:mahaly/models/city_model.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:mahaly/utils/api_client.dart';

class CityDropdown extends StatefulWidget {
  final CityModel? selectedCity;
  final String? errorText;
  final void Function(CityModel?) onChanged;
  final String label;

  const CityDropdown({
    super.key,
    required this.selectedCity,
    required this.onChanged,
    this.errorText,
    this.label = 'اختر المدينة',
  });

  @override
  State<CityDropdown> createState() => _CityDropdownState();
}

class _CityDropdownState extends State<CityDropdown> {
  List<CityModel> _cities = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _fetchCities();
  }

  Future<void> _fetchCities() async {
    setState(() {
      _isLoading = true;
    });
    try {
      final response = await ApiClient.get('/api/v1/cities');
      if (response.statusCode == 200) {
        final List<dynamic> citiesData = response.data['cities'];
        setState(() {
          _cities = citiesData
              .map((cityData) => CityModel.fromJson(cityData))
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
                  child: DropdownButton<CityModel>(
                    isExpanded: true,
                    hint: Text(widget.label),
                    value: widget.selectedCity != null &&
                            _cities.any((c) => c.id == widget.selectedCity!.id)
                        ? _cities
                            .firstWhere((c) => c.id == widget.selectedCity!.id)
                        : null,
                    items: _cities
                        .map((city) => DropdownMenuItem<CityModel>(
                              value: city,
                              child: Text(city.name),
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
              style: TextStyle(
                color: Colors.red,
                fontSize: Sizes.textSize_12,
              ),
            ),
          ),
      ],
    );
  }
}
