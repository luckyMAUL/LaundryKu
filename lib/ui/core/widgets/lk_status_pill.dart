import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_colors.dart';
import '../../../domain/models/order_status.dart';

class LkStatusPill extends StatelessWidget {
  const LkStatusPill({super.key, required this.label, required this.tone});

  factory LkStatusPill.forOrder(OrderStatus status) {
    return switch (status) {
      OrderStatus.awaitingPickup ||
      OrderStatus.awaitingPayment ||
      OrderStatus.cashPending => LkStatusPill(
        label: status.label,
        tone: LkStatusTone.warning,
      ),
      OrderStatus.paid ||
      OrderStatus.ready ||
      OrderStatus.delivering ||
      OrderStatus.received => LkStatusPill(
        label: status.label,
        tone: LkStatusTone.success,
      ),
      OrderStatus.processing => LkStatusPill(
        label: status.label,
        tone: LkStatusTone.info,
      ),
    };
  }

  final String label;
  final LkStatusTone tone;

  @override
  Widget build(BuildContext context) {
    final (background, foreground) = switch (tone) {
      LkStatusTone.success => (AppColors.successSurface, AppColors.success),
      LkStatusTone.warning => (AppColors.warningSurface, AppColors.warning),
      LkStatusTone.info => (AppColors.primarySoft, AppColors.primary),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(
              color: foreground,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 7),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                color: foreground,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

enum LkStatusTone { success, warning, info }
