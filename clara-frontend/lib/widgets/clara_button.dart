import 'package:flutter/material.dart';
import '../core/theme/app_theme.dart';

class ClaraButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final bool loading;
  final IconData? icon;
  final bool outlined;

  const ClaraButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.loading = false,
    this.icon,
    this.outlined = false,
  });

  @override
  Widget build(BuildContext context) {
    if (outlined) {
      return OutlinedButton(
        onPressed: loading ? null : onPressed,
        child: _child,
      );
    }
    return ElevatedButton(
      onPressed: loading ? null : onPressed,
      child: _child,
    );
  }

  Widget get _child => loading
      ? const SizedBox(
          width: 18,
          height: 18,
          child: CircularProgressIndicator(
              color: ClaraColors.bgDeep, strokeWidth: 2),
        )
      : Row(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 17),
              const SizedBox(width: 8),
            ],
            Text(label),
          ],
        );
}
