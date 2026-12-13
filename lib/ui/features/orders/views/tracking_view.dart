import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../domain/models/order_status.dart';
import '../../../../domain/repositories/laundry_repository.dart';
import '../../../core/widgets/lk_app_chrome.dart';
import '../../../core/widgets/lk_page_content.dart';
import '../../../core/widgets/lk_status_pill.dart';
import '../../../core/widgets/lk_surface_card.dart';
import '../view_models/tracking_view_model.dart';

class TrackingView extends StatelessWidget {
  const TrackingView({super.key, required this.orderId});

  final String orderId;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) {
        final repository = context.read<LaundryRepository>();
        return TrackingViewModel(repository)..load(orderId);
      },
      builder: (context, _) => _TrackingBody(orderId: orderId),
    );
  }
}

class _TrackingBody extends StatelessWidget {
  const _TrackingBody({required this.orderId});

  final String orderId;

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<TrackingViewModel>();
    final order = viewModel.order;
    final theme = Theme.of(context);

    if (viewModel.isLoading && order == null) {
      return const LkAppChrome(
        title: 'Pengerjaan',
        child: Center(child: CircularProgressIndicator()),
      );
    }

    if (order == null) {
      return LkAppChrome(
        title: 'Pengerjaan',
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(viewModel.errorMessage ?? 'Pesanan tidak ditemukan.'),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: () => viewModel.load(orderId),
                child: const Text('Coba Lagi'),
              ),
            ],
          ),
        ),
      );
    }

    final canConfirm = viewModel.canConfirmReceived && !viewModel.isReceived;

    return LkAppChrome(
      title: 'Pengerjaan',
      child: LkPageContent(
        maxWidth: 640,
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 40),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            LkSurfaceCard(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          order.orderNumber,
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      LkStatusPill.forOrder(order.status),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '${order.service.name} Reguler',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 12),
                  _MetaRow(
                    icon: Icons.monitor_weight_outlined,
                    label: 'Total Beban: ${order.weightLabel}',
                  ),
                  const SizedBox(height: 8),
                  _MetaRow(
                    icon: Icons.schedule_rounded,
                    label: 'Estimasi selesai: ${order.estimatedReadyLabel}',
                  ),
                  const SizedBox(height: 8),
                  _MetaRow(
                    icon: Icons.storefront_outlined,
                    label: 'Mitra: ${order.partnerName}',
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            LkSurfaceCard(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Status Pengerjaan',
                    style: theme.textTheme.titleMedium,
                  ),
                  const SizedBox(height: 16),
                  for (var i = 0; i < viewModel.steps.length; i++) ...[
                    _TimelineStep(
                      step: viewModel.steps[i],
                      isLast: i == viewModel.steps.length - 1,
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.surfaceMuted,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.support_agent_outlined,
                    color: AppColors.primary,
                    size: 20,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Butuh bantuan dengan pesanan ini?',
                          style: theme.textTheme.titleSmall,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Layanan pelanggan siap 08.00 - 20.00',
                          style: theme.textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            FilledButton(
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Menghubungi mitra Laundry di WhatsApp...'),
                  ),
                );
              },
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.chat_bubble_outline_rounded, size: 18),
                  SizedBox(width: 8),
                  Text('Hubungi Mitra Laundry'),
                ],
              ),
            ),
            const SizedBox(height: 10),
            OutlinedButton(
              onPressed: canConfirm && !viewModel.isBusy
                  ? () => _confirm(context, viewModel)
                  : null,
              child: viewModel.isBusy
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(
                      viewModel.isReceived
                          ? 'Pesanan Diterima'
                          : 'Konfirmasi Diterima',
                    ),
            ),
            const SizedBox(height: 8),
            Text(
              viewModel.isReceived
                  ? 'Terima kasih sudah mempercayakan cucianmu ke LaundryKu.'
                  : 'Tombol aktif setelah pesanan berstatus Diantar',
              textAlign: TextAlign.center,
              style: theme.textTheme.labelSmall?.copyWith(
                color: AppColors.textTertiary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _confirm(
    BuildContext context,
    TrackingViewModel viewModel,
  ) async {
    await viewModel.confirmReceived();
    if (!context.mounted) return;
    if (viewModel.errorMessage != null && viewModel.order != null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(viewModel.errorMessage!)));
    }
  }
}

class _MetaRow extends StatelessWidget {
  const _MetaRow({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 17, color: AppColors.primary),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            label,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: AppColors.textPrimary,
            ),
          ),
        ),
      ],
    );
  }
}

class _TimelineStep extends StatelessWidget {
  const _TimelineStep({required this.step, required this.isLast});

  final OrderProgressStep step;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isPending = !step.isCompleted && !step.isActive;

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            children: [
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: step.isActive
                      ? AppColors.primary
                      : step.isCompleted
                      ? AppColors.success
                      : AppColors.surfaceMuted,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: isPending
                        ? AppColors.border
                        : AppColors.transparent,
                  ),
                ),
                child: Icon(
                  step.isActive
                      ? Icons.local_laundry_service_rounded
                      : step.isCompleted
                      ? Icons.check_rounded
                      : Icons.circle_outlined,
                  color: isPending
                      ? AppColors.textTertiary
                      : AppColors.white,
                  size: 15,
                ),
              ),
              if (!isLast)
                Expanded(
                  child: Container(
                    width: 2,
                    margin: const EdgeInsets.symmetric(vertical: 2),
                    color: step.isCompleted
                        ? AppColors.success.withValues(alpha: 0.4)
                        : AppColors.border,
                  ),
                ),
            ],
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: isLast ? 0 : 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          step.title,
                          style: theme.textTheme.titleSmall?.copyWith(
                            color: isPending
                                ? AppColors.textTertiary
                                : AppColors.textPrimary,
                            fontWeight: step.isActive
                                ? FontWeight.w800
                                : FontWeight.w700,
                          ),
                        ),
                      ),
                      if (step.timeLabel != null)
                        Text(
                          step.timeLabel!,
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: AppColors.textTertiary,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    step.description,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: isPending
                          ? AppColors.textTertiary
                          : AppColors.textSecondary,
                    ),
                  ),
                  if (step.isActive) ...[
                    const SizedBox(height: 4),
                    Text(
                      'Proses pencucian dengan deterjen higienis dan pewangi premium.',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: AppColors.primary,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
