import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_colors.dart';

class LkSurfaceCard extends StatelessWidget {
  const LkSurfaceCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(20),
    this.color = AppColors.surface,
    this.borderColor = AppColors.border,
    this.borderWidth = 1,
    this.radius = 20,
    this.onTap,
    this.width,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color color;
  final Color borderColor;
  final double borderWidth;
  final double radius;
  final VoidCallback? onTap;
  final double? width;

  @override
  Widget build(BuildContext context) {
    final borderRadius = BorderRadius.circular(radius);
    final decoration = BoxDecoration(
      color: color,
      borderRadius: borderRadius,
      border: Border.all(color: borderColor, width: borderWidth),
    );

    final content = Container(
      width: width,
      decoration: decoration,
      child: Padding(padding: padding, child: child),
    );

    if (onTap == null) return content;

    return Material(
      color: AppColors.transparent,
      borderRadius: borderRadius,
      clipBehavior: Clip.antiAlias,
      child: InkWell(onTap: onTap, child: content),
    );
  }
}
