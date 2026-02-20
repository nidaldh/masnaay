import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class OtpPinInput extends StatefulWidget {
  final TextEditingController controller;
  final int length;
  final bool enabled;
  final String? Function(String?)? validator;
  final Key? overallKey;

  const OtpPinInput({
    super.key,
    required this.controller,
    this.length = 6,
    this.enabled = true,
    this.validator,
    this.overallKey,
  });

  @override
  State<OtpPinInput> createState() => _OtpPinInputState();
}

class _OtpPinInputState extends State<OtpPinInput> {
  late final List<TextEditingController> _controllers;
  late final List<FocusNode> _focusNodes;

  @override
  void initState() {
    super.initState();
    _controllers = List.generate(widget.length, (_) => TextEditingController());
    _focusNodes = List.generate(widget.length, (_) => FocusNode());
    _seedFromMainController();
  }

  @override
  void didUpdateWidget(covariant OtpPinInput oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller.text != widget.controller.text) {
      _seedFromMainController();
    }
  }

  void _seedFromMainController() {
    final text = widget.controller.text;
    for (var i = 0; i < widget.length; i++) {
      final char = i < text.length ? text[i] : '';
      _controllers[i].text = char;
    }
  }

  void _updateMainController() {
    final value = _controllers.map((c) => c.text).join();
    widget.controller.value = TextEditingValue(
      text: value,
      selection: TextSelection.collapsed(offset: value.length),
    );
  }

  void _handleInput(String value, int index) {
    if (value.length > 1) {
      // Paste case: distribute across boxes
      final chars = value.replaceAll(RegExp(r'\D'), '');
      for (var i = 0; i < widget.length; i++) {
        _controllers[i].text = i < chars.length ? chars[i] : '';
      }
      _focusToNextAvailable();
      _updateMainController();
      setState(() {});
      return;
    }

    // Single char typed
    if (value.isNotEmpty && index < widget.length - 1) {
      _focusNodes[index + 1].requestFocus();
    }
    _updateMainController();
    setState(() {});
  }

  void _handleKey(RawKeyEvent event, int index) {
    if (event is RawKeyDownEvent &&
        event.logicalKey == LogicalKeyboardKey.backspace) {
      if (_controllers[index].text.isEmpty && index > 0) {
        _focusNodes[index - 1].requestFocus();
      }
    }
  }

  void _focusToNextAvailable() {
    for (var i = 0; i < widget.length; i++) {
      if (_controllers[i].text.isEmpty) {
        _focusNodes[i].requestFocus();
        return;
      }
    }
    _focusNodes.last.requestFocus();
  }

  @override
  void dispose() {
    for (final c in _controllers) {
      c.dispose();
    }
    for (final f in _focusNodes) {
      f.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final errorText = widget.validator?.call(widget.controller.text);

    return Column(
      key: widget.overallKey,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(widget.length, (index) {
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: SizedBox(
                width: 44,
                child: RawKeyboardListener(
                  focusNode: FocusNode(),
                  onKey: (e) => _handleKey(e, index),
                  child: TextField(
                    key: ValueKey('login_otp_digit_\$index'),
                    controller: _controllers[index],
                    focusNode: _focusNodes[index],
                    enabled: widget.enabled,
                    textAlign: TextAlign.center,
                    keyboardType: TextInputType.number,
                    maxLength: 1,
                    decoration: InputDecoration(
                      counterText: '',
                      border: const OutlineInputBorder(),
                      enabledBorder: OutlineInputBorder(
                        borderSide: BorderSide(color: colorScheme.outline),
                      ),
                    ),
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                    ],
                    onChanged: (v) => _handleInput(v, index),
                  ),
                ),
              ),
            );
          }),
        ),
        if (errorText != null) ...[
          const SizedBox(height: 8),
          Text(
            errorText,
            style: TextStyle(color: colorScheme.error),
          ),
        ],
      ],
    );
  }
}
