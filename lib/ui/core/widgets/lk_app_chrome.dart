import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_colors.dart';

class LkAppChrome extends StatelessWidget {
  const LkAppChrome({
    super.key,
    required this.title,
    required this.child,
    this.actions,
  });

  final String title;
  final Widget child;
  final List<Widget>? actions;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        backgroundColor: AppColors.surface,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        actions: actions,
      ),
      body: child,
    );
  }
}
