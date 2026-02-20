import 'package:flutter/material.dart';

class CustomizedInputField extends StatefulWidget {
  final TextEditingController? controller;
  final String? labelText;
  final bool isPassword;
  final IconData? icon;
  final bool isRequired;
  final String? Function(String?)? validator;
  final void Function(dynamic value)? onChanged;
  final void Function(dynamic value)? onSaved;
  final InputDecoration? decoration;
  final Future<Null> Function()? onTap;
  final String? errorText;
  final String? hintText;

  final FocusNode? focusNode;
  final String? initialValue;
  final String? value;
  final TextInputType keyboardType;
  final int? maxLines;
  final bool readOnly;
  final TextStyle? style;
  final bool enabled; // Added enabled property

  const CustomizedInputField({
    super.key,
    this.controller,
    this.labelText,
    this.isPassword = false,
    this.keyboardType = TextInputType.text,
    this.icon,
    this.isRequired = false,
    this.validator,
    this.onChanged,
    this.onSaved,
    this.decoration,
    this.onTap,
    this.errorText,
    this.hintText,
    this.focusNode,
    this.initialValue,
    this.value,
    this.maxLines,
    this.readOnly = false,
    this.style,
    this.enabled = true, // Default to true
  });

  @override
  State<CustomizedInputField> createState() => _CustomizedInputFieldState();
}

class _CustomizedInputFieldState extends State<CustomizedInputField> {
  late TextEditingController _controller;

  // Arabic to English digits conversion map
  static const Map<String, String> _arabicToEnglish = {
    '٠': '0',
    '١': '1',
    '٢': '2',
    '٣': '3',
    '٤': '4',
    '٥': '5',
    '٦': '6',
    '٧': '7',
    '٨': '8',
    '٩': '9',
    '،': '.', // Convert Arabic comma to decimal point
    ',': '.', // Convert Arabic comma to decimal point
    '٫': '.', // Convert Arabic comma to decimal point
  };

  // Convert Arabic numerals to English
// Convert Arabic numerals to English
  String _convertToEnglishDigits(String input) {
    // First, check if there's an Arabic comma (or any other mapped separator)
    bool hasDecimalSeparator = false;
    for (var separator in ['،', ',', '٫']) {
      if (input.contains(separator)) {
        hasDecimalSeparator = true;
        break;
      }
    }

    // If there's a decimal separator, handle the parts separately
    if (hasDecimalSeparator) {
      List<String> parts = [];
      for (var separator in ['،', ',', '٫']) {
        if (input.contains(separator)) {
          parts = input.split(separator);
          break;
        }
      }

      // Convert each part individually
      String wholePart = parts[0];
      String decimalPart = parts.length > 1 ? parts[1] : "";

      // Replace Arabic numerals with English numerals in each part
      String wholePartConverted = wholePart;
      String decimalPartConverted = decimalPart;

      for (var entry in _arabicToEnglish.entries) {
        if (entry.key != '،' && entry.key != ',' && entry.key != '٫') {
          wholePartConverted =
              wholePartConverted.replaceAll(entry.key, entry.value);
          decimalPartConverted =
              decimalPartConverted.replaceAll(entry.key, entry.value);
        }
      }

      // Combine the parts with a decimal point
      return "$wholePartConverted.$decimalPartConverted";
    } else {
      // Regular character-by-character replacement for non-decimal numbers
      String result = input;
      _arabicToEnglish.forEach((arabic, english) {
        result = result.replaceAll(arabic, english);
      });
      return result;
    }
  }

  @override
  void initState() {
    super.initState();
    _controller = widget.controller ??
        TextEditingController(text: widget.initialValue ?? widget.value);
  }

  @override
  void didUpdateWidget(CustomizedInputField oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (widget.value != null && widget.value != _controller.text) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          _controller.text = widget.value!;
        }
      });
    }
  }

  @override
  void dispose() {
    if (widget.controller == null) {
      _controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: _controller,
      obscureText: widget.isPassword,
      keyboardType: widget.keyboardType,
      maxLines: widget.maxLines,
      readOnly: widget.readOnly,
      enabled: widget.enabled, // Pass enabled to TextFormField
      style: widget.style ??
          Theme.of(context).textTheme.bodyLarge, // Adjust text style

      decoration: widget.decoration ??
          InputDecoration(
            labelText: widget.labelText,
            prefixIcon: widget.icon != null ? Icon(widget.icon) : null,
            hintText: widget.hintText,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
            ),
            filled: true,
            fillColor: Colors.white,
            errorText: widget.errorText,
          ),
      validator: (widget.isRequired || widget.validator != null)
          ? widget.validator
          : null,
      onChanged: (value) {
        // Convert Arabic numerals to English if keyboard type is number-related
        if (_isNumericKeyboard(widget.keyboardType)) {
          final convertedValue = _convertToEnglishDigits(value);
          // Only update if there was an actual conversion
          if (convertedValue != value) {
            // Save cursor position
            final cursorPos = _controller.selection.baseOffset;

            // Update the controller
            _controller.text = convertedValue;

            // Restore cursor position, accounting for potential length differences
            final newCursorPosition =
                cursorPos - (value.length - convertedValue.length);
            _controller.selection = TextSelection.fromPosition(
              TextPosition(
                  offset: newCursorPosition >= 0 ? newCursorPosition : 0),
            );

            // This is the converted value to pass to the user's onChanged
            value = convertedValue;
          }
        }

        // Call the original onChanged if provided
        widget.onChanged?.call(value);
      },
      textInputAction: TextInputAction.done,
      onTap: widget.onTap,
      focusNode: widget.focusNode,
      onTapOutside: (_) {
        FocusScope.of(context).unfocus();
      },
    );
  }

  // Helper method to check if keyboard type is numeric
  bool _isNumericKeyboard(TextInputType keyboardType) {
    return keyboardType == TextInputType.number ||
        keyboardType == TextInputType.phone ||
        keyboardType == TextInputType.numberWithOptions(decimal: true) ||
        keyboardType == TextInputType.numberWithOptions(decimal: false);
  }
}
