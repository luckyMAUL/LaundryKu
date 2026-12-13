import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_colors.dart';

class LkPlaceholderView extends StatelessWidget {
  const LkPlaceholderView({
    super.key,
    required this.title,
    this.subtitle,
    this.withChrome = false,
  });

  final String title;
  final String? subtitle;
  final bool withChrome;

  @override
  Widget build(BuildContext context) {
    final content = SafeArea(
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: const BoxDecoration(
                  color: AppColors.primarySoft,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.auto_awesome_rounded,
                  color: AppColors.primary,
                  size: 30,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                title,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              if (subtitle != null) ...[
                const SizedBox(height: 8),
                Text(
                  subtitle!,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
            ],
          ),
        ),
      ),
    );

    if (!withChrome) return content;

    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: content,
    );
  }
}
