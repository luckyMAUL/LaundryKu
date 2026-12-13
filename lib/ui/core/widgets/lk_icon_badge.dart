import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_colors.dart';

class LkIconBadge extends StatelessWidget {
  const LkIconBadge({
    super.key,
    required this.icon,
    this.background = AppColors.primarySoft,
    this.foreground = AppColors.primary,
    this.size = 44,
    this.iconSize = 22,
  });

  final IconData icon;
  final Color background;
  final Color foreground;
  final double size;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(size * 0.34),
      ),
      child: Icon(icon, color: foreground, size: iconSize),
    );
  }
}
