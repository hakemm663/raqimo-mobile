import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/theme/app_colors.dart';

/// A fixed-length OTP entry: [length] single-character boxes with automatic
/// focus advance, backspace-to-previous, and multi-digit paste distribution.
///
/// Reports the joined value on every change via [onChanged] and fires
/// [onCompleted] once all boxes are filled. Set [hasError] to paint the
/// boxes red (pair with a ShakeWidget for a wrong-code nudge).
class OtpInputField extends StatefulWidget {
  const OtpInputField({
    required this.length,
    this.onChanged,
    this.onCompleted,
    this.enabled = true,
    this.hasError = false,
    super.key,
  });

  final int length;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onCompleted;
  final bool enabled;
  final bool hasError;

  @override
  State<OtpInputField> createState() => _OtpInputFieldState();
}

class _OtpInputFieldState extends State<OtpInputField> {
  late final List<TextEditingController> _controllers;
  late final List<FocusNode> _focusNodes;

  @override
  void initState() {
    super.initState();
    _controllers = List<TextEditingController>.generate(
      widget.length,
      (_) => TextEditingController(),
    );
    _focusNodes = List<FocusNode>.generate(widget.length, (_) => FocusNode());
  }

  @override
  void dispose() {
    for (final TextEditingController c in _controllers) {
      c.dispose();
    }
    for (final FocusNode f in _focusNodes) {
      f.dispose();
    }
    super.dispose();
  }

  String get _value => _controllers.map((TextEditingController c) => c.text).join();

  void _emit() {
    final String value = _value;
    widget.onChanged?.call(value);
    if (value.length == widget.length) {
      widget.onCompleted?.call(value);
    }
  }

  void _onChanged(int index, String raw) {
    // Handle paste / autofill of the full code into one box.
    if (raw.length > 1) {
      final String digits = raw.replaceAll(RegExp(r'\D'), '');
      for (int i = 0; i < widget.length; i++) {
        _controllers[i].text = i < digits.length ? digits[i] : '';
      }
      final int next = digits.length.clamp(0, widget.length - 1);
      _focusNodes[next].requestFocus();
      _emit();
      return;
    }

    if (raw.isNotEmpty && index < widget.length - 1) {
      _focusNodes[index + 1].requestFocus();
    }
    _emit();
  }

  KeyEventResult _onKey(int index, FocusNode node, KeyEvent event) {
    if (event is KeyDownEvent &&
        event.logicalKey == LogicalKeyboardKey.backspace &&
        _controllers[index].text.isEmpty &&
        index > 0) {
      _controllers[index - 1].clear();
      _focusNodes[index - 1].requestFocus();
      _emit();
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final Color borderColor = widget.hasError
        ? AppColors.negative
        : theme.dividerColor;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: List<Widget>.generate(widget.length, (int index) {
        return Flexible(
          child: Padding(
            padding: EdgeInsets.only(right: index == widget.length - 1 ? 0 : 6),
            child: AspectRatio(
              aspectRatio: 0.82,
              child: Focus(
                onKeyEvent: (FocusNode node, KeyEvent event) => _onKey(index, node, event),
                child: TextField(
                  controller: _controllers[index],
                  focusNode: _focusNodes[index],
                  enabled: widget.enabled,
                  keyboardType: TextInputType.number,
                  textAlign: TextAlign.center,
                  maxLength: index == 0 ? widget.length : 1,
                  style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
                  decoration: InputDecoration(
                    counterText: '',
                    contentPadding: EdgeInsets.zero,
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: borderColor),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(
                        color: widget.hasError ? AppColors.negative : AppColors.brand,
                        width: 1.6,
                      ),
                    ),
                  ),
                  onChanged: (String v) => _onChanged(index, v),
                ),
              ),
            ),
          ),
        );
      }),
    );
  }
}
