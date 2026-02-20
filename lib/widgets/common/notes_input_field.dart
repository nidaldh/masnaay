import 'package:flutter/material.dart';
import 'package:mahaly/utils/sizes.dart';
import 'package:easy_localization/easy_localization.dart';

class NotesInputField extends StatelessWidget {
  final TextEditingController controller;
  final String? labelText;
  final String? hintText;
  final int? maxLines;
  final int? minLines;
  final bool enabled;
  final String? Function(String?)? validator;
  final VoidCallback? onTap;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final FocusNode? focusNode;
  final TextInputAction? textInputAction;
  final bool autofocus;
  final EdgeInsetsGeometry? contentPadding;

  const NotesInputField({
    super.key,
    required this.controller,
    this.labelText,
    this.hintText,
    this.maxLines = 3,
    this.minLines = 1,
    this.enabled = true,
    this.validator,
    this.onTap,
    this.onChanged,
    this.onSubmitted,
    this.focusNode,
    this.textInputAction,
    this.autofocus = false,
    this.contentPadding,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (labelText != null ||
            (labelText == null && 'notesOptional'.tr().isNotEmpty)) ...[
          Text(
            labelText ?? 'notesOptional'.tr(),
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w500,
              color: theme.textTheme.bodyMedium?.color,
            ),
          ),
          SizedBox(height: Sizes.height_8),
        ],
        TextFormField(
          controller: controller,
          focusNode: focusNode,
          enabled: enabled,
          validator: validator,
          onTap: onTap,
          onChanged: onChanged,
          onFieldSubmitted: onSubmitted,
          textInputAction: textInputAction ?? TextInputAction.newline,
          autofocus: autofocus,
          maxLines: maxLines,
          minLines: minLines,
          keyboardType: TextInputType.multiline,
          textAlignVertical: TextAlignVertical.top,
          style: theme.textTheme.bodyMedium,
          decoration: InputDecoration(
            hintText: hintText ?? 'notesHint'.tr(),
            filled: true,
            fillColor:
                enabled ? Colors.white : theme.disabledColor.withOpacity(0.1),
            prefixIcon: Icon(
              Icons.note_add,
              color: theme.primaryColor,
              size: Sizes.iconSize_20,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(Sizes.radius_10),
              borderSide: BorderSide(
                color: theme.dividerColor,
                width: 1.0,
              ),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(Sizes.radius_10),
              borderSide: BorderSide(
                color: theme.dividerColor,
                width: 1.0,
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(Sizes.radius_10),
              borderSide: BorderSide(
                color: theme.primaryColor,
                width: 2.0,
              ),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(Sizes.radius_10),
              borderSide: BorderSide(
                color: theme.colorScheme.error,
                width: 1.0,
              ),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(Sizes.radius_10),
              borderSide: BorderSide(
                color: theme.colorScheme.error,
                width: 2.0,
              ),
            ),
            disabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(Sizes.radius_10),
              borderSide: BorderSide(
                color: theme.disabledColor,
                width: 1.0,
              ),
            ),
            contentPadding: contentPadding ??
                EdgeInsets.symmetric(
                  horizontal: Sizes.paddingAll_16,
                  vertical: Sizes.paddingAll_12,
                ),
            alignLabelWithHint: true,
          ),
        ),
      ],
    );
  }
}

/// A compact version of NotesInputField for use in forms with limited space
class CompactNotesInputField extends StatelessWidget {
  final TextEditingController controller;
  final String? labelText;
  final String? hintText;
  final bool enabled;
  final String? Function(String?)? validator;
  final ValueChanged<String>? onChanged;
  final FocusNode? focusNode;

  const CompactNotesInputField({
    super.key,
    required this.controller,
    this.labelText,
    this.hintText,
    this.enabled = true,
    this.validator,
    this.onChanged,
    this.focusNode,
  });

  @override
  Widget build(BuildContext context) {
    return NotesInputField(
      controller: controller,
      labelText: labelText,
      hintText: hintText,
      maxLines: 2,
      minLines: 1,
      enabled: enabled,
      validator: validator,
      onChanged: onChanged,
      focusNode: focusNode,
    );
  }
}

/// A full-width version of NotesInputField for detailed forms
class FullWidthNotesInputField extends StatelessWidget {
  final TextEditingController controller;
  final String? labelText;
  final String? hintText;
  final int? maxLines;
  final bool enabled;
  final String? Function(String?)? validator;
  final ValueChanged<String>? onChanged;
  final FocusNode? focusNode;

  const FullWidthNotesInputField({
    super.key,
    required this.controller,
    this.labelText,
    this.hintText,
    this.maxLines = 5,
    this.enabled = true,
    this.validator,
    this.onChanged,
    this.focusNode,
  });

  @override
  Widget build(BuildContext context) {
    return NotesInputField(
      controller: controller,
      labelText: labelText,
      hintText: hintText,
      maxLines: maxLines,
      minLines: 3,
      enabled: enabled,
      validator: validator,
      onChanged: onChanged,
      focusNode: focusNode,
    );
  }
}
