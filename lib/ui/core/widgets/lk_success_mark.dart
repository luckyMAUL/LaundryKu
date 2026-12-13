import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_colors.dart';

class LkSuccessMark extends StatelessWidget {
  const LkSuccessMark({super.key, this.size = 72});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: AppColors.successSurface,
        shape: BoxShape.circle,
        border: Border.all(color: const Color(0xFFBFF3EE)),
      ),
      child: Icon(
        Icons.check_rounded,
        color: AppColors.success,
        size: size * 0.52,
      ),
    );
  }
}
