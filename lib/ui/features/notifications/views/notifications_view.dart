import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../domain/models/notification_item.dart';
import '../../../../domain/repositories/laundry_repository.dart';
import '../../../core/widgets/lk_icon_badge.dart';
import '../../../core/widgets/lk_page_content.dart';
import '../../../core/widgets/lk_surface_card.dart';
import '../view_models/notifications_view_model.dart';

class NotificationsView extends StatelessWidget {
  const NotificationsView({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) {
        final repository = context.read<LaundryRepository>();
        return NotificationsViewModel(repository)..load();
      },
      builder: (context, _) => const _NotificationsBody(),
    );
  }
}

class _NotificationsBody extends StatefulWidget {
  const _NotificationsBody();

  @override
  State<_NotificationsBody> createState() => _NotificationsBodyState();
}

class _NotificationsBodyState extends State<_NotificationsBody> {
  bool _showHistory = false;

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<NotificationsViewModel>();
    final theme = Theme.of(context);

    if (viewModel.isLoading && viewModel.items.isEmpty) {
      return const SafeArea(
        bottom: false,
        child: Center(child: CircularProgressIndicator()),
      );
    }

    final visibleItems = _showHistory
        ? viewModel.items.where((item) => item.isRead).toList()
        : viewModel.items;

    return SafeArea(
      bottom: false,
      child: LkPageContent(
        maxWidth: 760,
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 40),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Notifikasi', style: theme.textTheme.headlineLarge),
                      const SizedBox(height: 4),
                      Text(
                        viewModel.unreadCount > 0
                            ? 'Ada ${viewModel.unreadCount} kabar terbaru tentang cucianmu hari ini'
                            : 'Semua notifikasi sudah dibaca. Terima kasih!',
                        style: theme.textTheme.bodyMedium,
                      ),
                    ],
                  ),
                ),
                TextButton.icon(
                  onPressed: viewModel.unreadCount == 0
                      ? null
                      : viewModel.markAllRead,
                  icon: const Icon(Icons.done_all_rounded, size: 18),
                  label: const Text('Tandai dibaca'),
                ),
              ],
            ),
            const SizedBox(height: 14),
            SegmentedButton<bool>(
              segments: const [
                ButtonSegment(value: false, label: Text('Notifikasi')),
                ButtonSegment(value: true, label: Text('Riwayat')),
              ],
              selected: {_showHistory},
              onSelectionChanged: (selection) {
                setState(() => _showHistory = selection.first);
              },
              style: SegmentedButton.styleFrom(
                selectedBackgroundColor: AppColors.primarySoft,
                selectedForegroundColor: AppColors.primaryDark,
              ),
            ),
            const SizedBox(height: 20),
            if (viewModel.errorMessage != null)
              _MessageCard(text: viewModel.errorMessage!)
            else if (visibleItems.isEmpty)
              _MessageCard(
                text: _showHistory
                    ? 'Belum ada riwayat notifikasi yang dibaca.'
                    : 'Belum ada notifikasi.',
              )
            else
              for (final entry in _grouped(visibleItems).entries) ...[
                _GroupHeader(
                  label: entry.key,
                  unreadCount: entry.value
                      .where((item) => !item.isRead)
                      .length,
                  totalCount: entry.value.length,
                ),
                const SizedBox(height: 10),
                for (final item in entry.value) ...[
                  _NotificationCard(item: item),
                  const SizedBox(height: 10),
                ],
                const SizedBox(height: 10),
              ],
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.primarySurface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFD5E2FF)),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const LkIconBadge(icon: Icons.lightbulb_outline_rounded, size: 38, iconSize: 19),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Tips LaundryKu',
                          style: theme.textTheme.titleSmall,
                        ),
                        const SizedBox(height: 3),
                        Text(
                          'Simpan pakaian di tempat kering agar tetap wangi dan tidak lembap.',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Map<String, List<NotificationItem>> _grouped(List<NotificationItem> source) {
    final map = <String, List<NotificationItem>>{};
    for (final item in source) {
      map.putIfAbsent(item.groupLabel, () => []).add(item);
    }
    return map;
  }
}

class _GroupHeader extends StatelessWidget {
  const _GroupHeader({
    required this.label,
    required this.unreadCount,
    required this.totalCount,
  });

  final String label;
  final int unreadCount;
  final int totalCount;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final badgeText = unreadCount > 0 ? '$unreadCount Baru' : '$totalCount dibaca';

    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: theme.textTheme.labelMedium?.copyWith(
              color: AppColors.textTertiary,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.8,
            ),
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
          decoration: BoxDecoration(
            color: unreadCount > 0
                ? AppColors.warningSurface
                : AppColors.surfaceMuted,
            borderRadius: BorderRadius.circular(999),
          ),
          child: Text(
            badgeText,
            style: theme.textTheme.labelSmall?.copyWith(
              color: unreadCount > 0
                  ? AppColors.warning
                  : AppColors.textTertiary,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }
}

class _NotificationCard extends StatelessWidget {
  const _NotificationCard({required this.item});

  final NotificationItem item;

  IconData get _icon => switch (item.kind) {
    NotificationKind.delivering => Icons.delivery_dining_outlined,
    NotificationKind.finished => Icons.check_circle_outline_rounded,
    NotificationKind.billReady => Icons.receipt_long_outlined,
    NotificationKind.orderCreated => Icons.shopping_bag_outlined,
    NotificationKind.general => Icons.notifications_none_rounded,
  };

  Color get _badgeColor => switch (item.kind) {
    NotificationKind.delivering => AppColors.primary,
    NotificationKind.finished => AppColors.success,
    NotificationKind.billReady => AppColors.warning,
    NotificationKind.orderCreated => AppColors.primaryDark,
    NotificationKind.general => AppColors.textSecondary,
  };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final iconColor = _badgeColor;

    return LkSurfaceCard(
      onTap: () => _open(context),
      padding: const EdgeInsets.all(16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: iconColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Icon(_icon, color: iconColor, size: 21),
              ),
              if (!item.isRead)
                Positioned(
                  right: -3,
                  top: -3,
                  child: Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.surface, width: 1.5),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        item.title,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: item.isRead
                              ? FontWeight.w600
                              : FontWeight.w800,
                          color: item.isRead
                              ? AppColors.textSecondary
                              : AppColors.textPrimary,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      item.timeLabel,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: AppColors.textTertiary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 3),
                Text(item.message, style: theme.textTheme.bodySmall),
                if (item.metaLabel != null) ...[
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          item.metaLabel!,
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: AppColors.textTertiary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      if (item.actionLabel != null) ...[
                        const SizedBox(width: 10),
                        TextButton(
                          onPressed: () => _open(context),
                          style: TextButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            minimumSize: const Size(0, 30),
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          ),
                          child: Text(item.actionLabel!),
                        ),
                      ],
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _open(BuildContext context) {
    context.read<NotificationsViewModel>().markRead(item.id);
    final orderId = item.orderId;
    if (orderId == null) return;

    switch (item.kind) {
      case NotificationKind.billReady:
        context.pushNamed(
          AppRouteNames.billDetail,
          pathParameters: {'orderId': orderId},
        );
        break;
      case NotificationKind.delivering:
      case NotificationKind.finished:
      case NotificationKind.orderCreated:
      case NotificationKind.general:
        context.pushNamed(
          AppRouteNames.tracking,
          pathParameters: {'orderId': orderId},
        );
        break;
    }
  }
}

class _MessageCard extends StatelessWidget {
  const _MessageCard({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return LkSurfaceCard(
      padding: const EdgeInsets.all(20),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: Theme.of(context).textTheme.bodyMedium,
      ),
    );
  }
}
