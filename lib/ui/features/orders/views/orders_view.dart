import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../domain/models/order.dart';
import '../../../../domain/models/order_status.dart';
import '../../../../domain/repositories/laundry_repository.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/lk_icon_badge.dart';
import '../../../core/widgets/lk_page_content.dart';
import '../../../core/widgets/lk_status_pill.dart';
import '../../../core/widgets/lk_surface_card.dart';
import '../view_models/orders_view_model.dart';

class OrdersView extends StatelessWidget {
  const OrdersView({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) {
        final repository = context.read<LaundryRepository>();
        return OrdersViewModel(repository)..load();
      },
      builder: (context, _) => const _OrdersBody(),
    );
  }
}

class _OrdersBody extends StatelessWidget {
  const _OrdersBody();

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<OrdersViewModel>();
    final theme = Theme.of(context);

    if (viewModel.isLoading && viewModel.orders.isEmpty) {
      return const SafeArea(
        bottom: false,
        child: Center(child: CircularProgressIndicator()),
      );
    }

    final subtitle = viewModel.isLoading
        ? 'Memuat pesanan...'
        : viewModel.activeCount > 0
        ? 'Ada ${viewModel.activeCount} pesanan aktif yang perlu kamu pantau'
        : 'Lacak dan bayar tagihan cucianmu';

    return SafeArea(
      bottom: false,
      child: LkPageContent(
        maxWidth: 760,
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 40),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Pesanan', style: theme.textTheme.headlineLarge),
            const SizedBox(height: 4),
            Text(subtitle, style: theme.textTheme.bodyMedium),
            const SizedBox(height: 14),
            SegmentedButton<OrdersTab>(
              segments: [
                ButtonSegment(
                  value: OrdersTab.active,
                  label: Text('Aktif (${viewModel.activeCount})'),
                ),
                ButtonSegment(
                  value: OrdersTab.history,
                  label: Text('Riwayat (${viewModel.historyCount})'),
                ),
              ],
              selected: {viewModel.tab},
              onSelectionChanged: (selection) =>
                  viewModel.selectTab(selection.first),
              style: SegmentedButton.styleFrom(
                selectedBackgroundColor: AppColors.primarySoft,
                selectedForegroundColor: AppColors.primaryDark,
              ),
            ),
            const SizedBox(height: 20),
            if (viewModel.errorMessage != null && viewModel.orders.isEmpty)
              _EmptyState(
                icon: Icons.error_outline_rounded,
                title: 'Gagal memuat pesanan',
                message: viewModel.errorMessage!,
                actionLabel: 'Coba Lagi',
                onAction: viewModel.load,
              )
            else if (viewModel.visibleOrders.isEmpty)
              _EmptyState(
                icon: viewModel.tab == OrdersTab.active
                    ? Icons.local_laundry_service_outlined
                    : Icons.history_rounded,
                title: viewModel.tab == OrdersTab.active
                    ? 'Belum ada pesanan aktif'
                    : 'Belum ada riwayat pesanan',
                message: viewModel.tab == OrdersTab.active
                    ? 'Pesanan yang sedang menunggu jemput, pembayaran, atau pengerjaan akan muncul di sini.'
                    : 'Pesanan yang sudah diterima akan tersimpan di sini sebagai riwayat.',
                actionLabel: viewModel.tab == OrdersTab.active
                    ? 'Buat Pesanan'
                    : null,
                onAction: viewModel.tab == OrdersTab.active
                    ? () => context.go(AppRoutes.home)
                    : null,
              )
            else
              for (final order in viewModel.visibleOrders) ...[
                _OrderCard(order: order),
                const SizedBox(height: 12),
              ],
          ],
        ),
      ),
    );
  }
}

class _OrderCard extends StatelessWidget {
  const _OrderCard({required this.order});

  final Order order;

  IconData get _icon => switch (order.status) {
    OrderStatus.awaitingPickup => Icons.schedule_rounded,
    OrderStatus.awaitingPayment => Icons.receipt_long_outlined,
    OrderStatus.cashPending => Icons.storefront_outlined,
    OrderStatus.paid ||
    OrderStatus.processing => Icons.local_laundry_service_outlined,
    OrderStatus.ready => Icons.checkroom_outlined,
    OrderStatus.delivering => Icons.delivery_dining_outlined,
    OrderStatus.received => Icons.task_alt_rounded,
  };

  String get _ctaLabel => switch (order.status) {
    OrderStatus.awaitingPayment => 'Bayar Sekarang',
    OrderStatus.cashPending => 'Bayar Tunai',
    OrderStatus.received => 'Lihat Detail',
    _ => 'Lacak Pesanan',
  };

  bool get _ctaIsPrimary => switch (order.status) {
    OrderStatus.awaitingPayment ||
    OrderStatus.cashPending => true,
    _ => false,
  };

  void _open(BuildContext context) {
    switch (order.status) {
      case OrderStatus.awaitingPayment:
        context.pushNamed(
          AppRouteNames.billDetail,
          pathParameters: {'orderId': order.id},
        );
        break;
      case OrderStatus.cashPending:
        context.pushNamed(
          AppRouteNames.cashPayment,
          pathParameters: {'orderId': order.id},
        );
        break;
      default:
        context.pushNamed(
          AppRouteNames.tracking,
          pathParameters: {'orderId': order.id},
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final total = order.isBillAvailable ? order.finalPrice : order.estimatedPrice;

    return LkSurfaceCard(
      onTap: () => _open(context),
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              LkIconBadge(icon: _icon, size: 42, iconSize: 21),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      order.orderNumber,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      order.serviceAndItemsLabel,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                fit: FlexFit.loose,
                child: LkStatusPill.forOrder(order.status),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 16,
            runSpacing: 8,
            children: [
              _MetaItem(
                icon: Icons.monitor_weight_outlined,
                label: order.weightLabel,
              ),
              _MetaItem(
                icon: Icons.payments_outlined,
                label: formatRupiah(total),
              ),
              _MetaItem(
                icon: Icons.event_outlined,
                label: order.pickupSchedule,
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: Text(
                  order.pickupAddress.detail,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: AppColors.textTertiary,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              if (_ctaIsPrimary)
                FilledButton(
                  onPressed: () => _open(context),
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(0, 38),
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                  ),
                  child: Text(_ctaLabel),
                )
              else
                OutlinedButton(
                  onPressed: () => _open(context),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(0, 38),
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                  ),
                  child: Text(_ctaLabel),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MetaItem extends StatelessWidget {
  const _MetaItem({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: AppColors.primary),
        const SizedBox(width: 6),
        Flexible(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({
    required this.icon,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return LkSurfaceCard(
      padding: const EdgeInsets.all(28),
      child: Column(
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: const BoxDecoration(
              color: AppColors.primarySoft,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: AppColors.primary, size: 30),
          ),
          const SizedBox(height: 16),
          Text(
            title,
            textAlign: TextAlign.center,
            style: theme.textTheme.titleLarge,
          ),
          const SizedBox(height: 6),
          Text(
            message,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium,
          ),
          if (actionLabel != null && onAction != null) ...[
            const SizedBox(height: 16),
            FilledButton(onPressed: onAction, child: Text(actionLabel!)),
          ],
        ],
      ),
    );
  }
}
