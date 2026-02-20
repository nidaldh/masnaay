import 'package:flutter/material.dart';

class CustomizedInputField extends StatelessWidget {
  final TextEditingController? controller;
  final String? labelText;
  final bool isPassword;

  // final TextInputType keyboardType;
  final bool isNumber;
  final IconData? icon;
  final bool isRequired;
  final String? Function(String?)? validator;
  final void Function(dynamic value)? onChanged;
  final InputDecoration? decoration;
  final Future<Null> Function()? onTap;
  final String? errorText;
  final FocusNode? focusNode;
  final String? initialValue;
  final TextInputType keyboardType;

  const CustomizedInputField({
    super.key,
    this.controller,
    this.labelText,
    this.isPassword = false,
    this.keyboardType = TextInputType.text,
    this.isNumber = false,
    this.icon,
    this.isRequired = false,
    this.validator,
    this.onChanged,
    this.decoration,
    this.onTap,
    this.errorText,
    this.focusNode,
    this.initialValue,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      initialValue: initialValue,
      controller: controller,
      obscureText: isPassword,
      keyboardType: isNumber
          ? const TextInputType.numberWithOptions(decimal: true)
          : keyboardType,
      decoration: decoration ??
          InputDecoration(
            labelText: labelText,
            prefixIcon: icon != null ? Icon(icon) : null,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
            ),
            filled: true,
            fillColor: Colors.white,
            errorText: errorText,
          ),
      validator: (isRequired || validator != null) ? validator : null,
      onChanged: onChanged,
      textInputAction: TextInputAction.done,
      onTap: onTap,
      focusNode: focusNode,
    );
  }
}
