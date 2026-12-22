import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/theme/app_colors.dart';

/// Label + 54 high rounded input from the Figma auth screens.
///
/// Supports a prefix icon, an inline prefix (for example the `+234` country
/// code), a suffix icon, an error line and the password show/hide toggle.
class AppTextField extends StatefulWidget {
  const AppTextField({
    super.key,
    this.label,
    this.hintText,
    this.controller,
    this.focusNode,
    this.keyboardType,
    this.textInputAction,
    this.isPassword = false,
    this.prefixIcon,
    this.prefix,
    this.suffixIcon,
    this.onTap,
    this.onChanged,
    this.onSubmitted,
    this.errorText,
    this.enabled = true,
    this.readOnly = false,
    this.autofillHints,
    this.inputFormatters,
    this.textCapitalization = TextCapitalization.none,
  });

  final String? label;
  final String? hintText;
  final TextEditingController? controller;
  final FocusNode? focusNode;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;

  /// Hides the text and shows an eye button to toggle it.
  final bool isPassword;
  final IconData? prefixIcon;

  /// Inline widget before the text, for example the phone country code.
  final Widget? prefix;
  final Widget? suffixIcon;
  final VoidCallback? onTap;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final String? errorText;
  final bool enabled;
  final bool readOnly;
  final Iterable<String>? autofillHints;
  final List<TextInputFormatter>? inputFormatters;
  final TextCapitalization textCapitalization;

  @override
  State<AppTextField> createState() => _AppTextFieldState();
}

class _AppTextFieldState extends State<AppTextField> {
  late bool _obscured = widget.isPassword;

  OutlineInputBorder _border(Color color) => OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: color, width: 1.5),
      );

  Widget _eyeButton() {
    return Semantics(
      button: true,
      label: _obscured ? 'Show password' : 'Hide password',
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => setState(() => _obscured = !_obscured),
        child: SizedBox(
          width: 30,
          height: 24,
          child: Align(
            alignment: Alignment.centerRight,
            child: Icon(
              _obscured ? Icons.visibility_outlined : Icons.visibility_off_outlined,
              size: 18,
              color: AppColors.body,
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final hasError = widget.errorText != null && widget.errorText!.isNotEmpty;
    final hasPrefix = widget.prefixIcon != null || widget.prefix != null;
    final suffix =
        widget.suffixIcon ?? (widget.isPassword ? _eyeButton() : null);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (widget.label != null) ...[
          Text(
            widget.label!,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppColors.body,
              height: 1.2,
            ),
          ),
          const SizedBox(height: 5),
        ],
        SizedBox(
          height: 54,
          child: TextField(
            controller: widget.controller,
            focusNode: widget.focusNode,
            enabled: widget.enabled,
            readOnly: widget.readOnly,
            onTap: widget.onTap,
            obscureText: widget.isPassword && _obscured,
            enableSuggestions: !widget.isPassword,
            autocorrect: !widget.isPassword,
            keyboardType: widget.keyboardType,
            textInputAction: widget.textInputAction,
            textCapitalization: widget.textCapitalization,
            autofillHints: widget.autofillHints,
            inputFormatters: widget.inputFormatters,
            cursorColor: AppColors.blue,
            textAlignVertical: TextAlignVertical.center,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w400,
              color: AppColors.ink,
              height: 1.2,
            ),
            onChanged: widget.onChanged,
            onSubmitted: widget.onSubmitted,
            decoration: InputDecoration(
              isDense: true,
              filled: true,
              fillColor: AppColors.white,
              hintText: widget.hintText,
              hintStyle: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w400,
                color: AppColors.hint,
                height: 1.2,
              ),
              contentPadding: EdgeInsets.only(
                left: hasPrefix ? 0 : 16,
                right: suffix != null ? 0 : 16,
              ),
              prefix: widget.prefix == null
                  ? null
                  : Padding(
                      padding: const EdgeInsets.only(left: 16, right: 10),
                      child: widget.prefix,
                    ),
              prefixIcon: widget.prefixIcon == null
                  ? null
                  : Padding(
                      padding: const EdgeInsets.only(left: 16, right: 10),
                      child: Icon(
                        widget.prefixIcon,
                        size: 18,
                        color: AppColors.body,
                      ),
                    ),
              prefixIconConstraints:
                  const BoxConstraints(minWidth: 0, minHeight: 0),
              suffixIcon: suffix == null
                  ? null
                  : Padding(
                      padding: const EdgeInsets.only(left: 10, right: 16),
                      child: suffix,
                    ),
              suffixIconConstraints:
                  const BoxConstraints(minWidth: 0, minHeight: 0),
              enabledBorder:
                  _border(hasError ? AppColors.danger : AppColors.border),
              disabledBorder: _border(AppColors.border),
              focusedBorder:
                  _border(hasError ? AppColors.danger : AppColors.blue),
              errorBorder: _border(AppColors.danger),
              focusedErrorBorder: _border(AppColors.danger),
            ),
          ),
        ),
        if (hasError)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(
              widget.errorText!,
              style: const TextStyle(fontSize: 11, color: AppColors.danger),
            ),
          ),
      ],
    );
  }
}
