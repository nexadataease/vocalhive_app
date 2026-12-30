// Shared widget: VhTextField (label, hint, leading icon, error, obscure toggle).
// Figma: 03 · Sign Up (2:132) field frames 2:141, 04 · Login (2:190) fields 2:204, 2:210.
import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_tokens.dart';
import '../theme/app_typography.dart';

class VhTextField extends StatefulWidget {
  const VhTextField({
    super.key,
    this.controller,
    this.label,
    this.hint,
    this.leadingIcon,
    this.trailing,
    this.errorText,
    this.obscure = false,
    this.keyboardType,
    this.textInputAction,
    this.onChanged,
    this.onSubmitted,
    this.maxLines = 1,
    this.enabled = true,
    this.autofillHints,
    this.maxLength,
    this.prefixText,
    this.suffixText,
  });

  final TextEditingController? controller;
  final String? label;
  final String? hint;
  final IconData? leadingIcon;
  final Widget? trailing;
  final String? errorText;
  final bool obscure;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final int maxLines;
  final bool enabled;
  final Iterable<String>? autofillHints;
  final int? maxLength;
  final String? prefixText;
  final String? suffixText;

  @override
  State<VhTextField> createState() => _VhTextFieldState();
}

class _VhTextFieldState extends State<VhTextField> {
  late bool _hide = widget.obscure;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    final field = TextField(
      controller: widget.controller,
      obscureText: _hide,
      enabled: widget.enabled,
      keyboardType: widget.keyboardType,
      textInputAction: widget.textInputAction,
      onChanged: widget.onChanged,
      onSubmitted: widget.onSubmitted,
      maxLines: widget.obscure ? 1 : widget.maxLines,
      autofillHints: widget.autofillHints,
      maxLength: widget.maxLength,
      style: VhTypography.body(vh.textPrimary),
      decoration: InputDecoration(
        hintText: widget.hint,
        counterText: '',
        prefixText: widget.prefixText,
        suffixText: widget.suffixText,
        prefixIcon: widget.leadingIcon == null
            ? null
            : Icon(widget.leadingIcon, size: VhSizes.iconMd, color: vh.textMuted),
        suffixIcon: widget.obscure
            ? IconButton(
                tooltip: _hide ? 'Show password' : 'Hide password',
                onPressed: () => setState(() => _hide = !_hide),
                icon: Icon(
                  _hide ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                  size: VhSizes.iconMd,
                  color: vh.textMuted,
                ),
              )
            : widget.trailing,
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (widget.label != null) ...[
          Text(widget.label!, style: VhTypography.label(vh.textSecondary)),
          const SizedBox(height: 6),
        ],
        field,
        if (widget.errorText != null) ...[
          const SizedBox(height: 6),
          Text(widget.errorText!, style: VhTypography.caption(vh.liveRed)),
        ],
      ],
    );
  }
}
