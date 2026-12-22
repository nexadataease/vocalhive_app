import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

/// Rounded square checkbox from the Figma auth screens.
class AppCheckbox extends StatelessWidget {
  const AppCheckbox({
    super.key,
    required this.value,
    required this.onChanged,
    this.size = 22,
  });

  final bool value;
  final ValueChanged<bool> onChanged;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      checked: value,
      button: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => onChanged(!value),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: value ? AppColors.blue : AppColors.blueSoft,
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: AppColors.blue, width: 1.4),
          ),
          child: value
              ? Center(
                  child: Icon(
                    Icons.check_rounded,
                    size: size * 0.72,
                    color: Colors.white,
                  ),
                )
              : null,
        ),
      ),
    );
  }
}
