import 'package:flutter/material.dart';
import 'package:native_liquid_glass/native_liquid_glass.dart';

import '../../theme/colors.dart';

/// Translucent pill used by both the "Text Field" and secondary
/// "Wide Prominiant Button" components.
BoxDecoration _glassPill() => BoxDecoration(
  // screen(rgba(34,34,34,0.85)) == white @ 0.85*34/255
  color: Colors.white.withValues(alpha: 0.85 * 34 / 255),
  borderRadius: BorderRadius.circular(80),
  border: Border.all(color: Colors.white.withValues(alpha: 0.18)),
  boxShadow: [
    BoxShadow(color: Colors.black.withValues(alpha: 0.07), blurRadius: 10),
  ],
);

class ActionTextField extends StatelessWidget {

  late final Widget _textField;

  final String hint;
  final Color? backgroundColor;
  final bool glassEffect;
  final TextEditingController? controller;
  final bool obscureText;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final Iterable<String>? autofillHints;
  final ValueChanged<String>? onSubmit;
  final String? Function(String?)? validator;
  final int? minlines;
  final int? maxlines;
  final Color? placeholderColor;

  final FocusNode _focusNode = FocusNode();

  ActionTextField({
    super.key,
    required this.hint,
    this.controller,
    this.obscureText = false,
    this.keyboardType,
    this.textInputAction,
    this.autofillHints,
    this.validator,
    this.onSubmit,
    this.glassEffect = true,
    this.backgroundColor,
    this.minlines,
    this.maxlines = 1,
    this.placeholderColor
  }) {
    _textField = Container(
      alignment: Alignment.centerLeft,
      padding: const EdgeInsets.symmetric(horizontal: 15),
      child: TextFormField(
        controller: controller,
        obscureText: obscureText,
        keyboardType: keyboardType,
        textInputAction: textInputAction,
        autofillHints: autofillHints,
        onFieldSubmitted: onSubmit,
        validator: validator,
        cursorColor: InSyncColors.primary,
        minLines: minlines,
        maxLines: maxlines,
        style: const TextStyle(
          fontSize: 14,
          fontFamily: "Inter",
          fontWeight: FontWeight.w600,
          // color: Colors.white,
        ),
        decoration: InputDecoration(
          isCollapsed: true,
          border: InputBorder.none,
          hintText: hint,
          hintStyle: TextStyle(
            fontFamily: "Inter",
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: placeholderColor
            // color: Colors.white.withValues(alpha: 0.45),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {

    if (NativeLiquidGlassUtils.supportsLiquidGlass) {
      return glassEffect ? LiquidGlassContainer(
        // animateChanges: true,
        config: .new(shape: .capsule, interactive: true),
        height: 50,
        onTap: () {
          _focusNode.requestFocus();
        },
        child: _textField
      ) : Container(
        padding: minlines != null ? .symmetric(vertical: 10) : .symmetric(vertical: 8),
        decoration: BoxDecoration(borderRadius: .all(.circular(25)), color: backgroundColor),
        child: _textField,
      );
    }

    return InkResponse(
      containedInkWell: true,
      borderRadius: .circular(80),
      onTap: () {
        _focusNode.requestFocus();
      },
      child:
      Container(
        height: 45,
        decoration: _glassPill(),
        alignment: Alignment.centerLeft,
        padding: const EdgeInsets.symmetric(horizontal: 15),
        child: TextFormField(
          controller: controller,
          obscureText: obscureText,
          keyboardType: keyboardType,
          textInputAction: textInputAction,
          autofillHints: autofillHints,
          onFieldSubmitted: onSubmit,
          validator: validator,
          cursorColor: InSyncColors.primary,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
          decoration: InputDecoration(
            isCollapsed: true,
            border: InputBorder.none,
            hintText: hint,
            hintStyle: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: Colors.white.withValues(alpha: 0.45),
            ),
          ),
        ),
      )
    );
  }
}