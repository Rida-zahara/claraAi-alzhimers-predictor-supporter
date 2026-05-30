import 'package:flutter/material.dart';
import '../core/theme/app_theme.dart';

class ClaraCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final Color? borderColor;
  final Color? backgroundColor;
  final double? borderRadius;

  const ClaraCard({
    super.key,
    required this.child,
    this.padding,
    this.borderColor,
    this.backgroundColor,
    this.borderRadius,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: padding ?? const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: backgroundColor ?? ClaraColors.bgCard,
        borderRadius: BorderRadius.circular(borderRadius ?? 14),
        border: Border.all(
          color: borderColor ?? ClaraColors.bgBorder,
          width: 1,
        ),
      ),
      child: child,
    );
  }
}
