import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../domain/models/order.dart';
import '../../../../domain/models/payment_method.dart';
import '../../../../domain/repositories/laundry_repository.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/lk_app_chrome.dart';
import '../../../core/widgets/lk_detail_row.dart';
import '../../../core/widgets/lk_page_content.dart';
import '../../../core/widgets/lk_status_pill.dart';
import '../../../core/widgets/lk_success_mark.dart';
import '../../../core/widgets/lk_surface_card.dart';
import '../view_models/payment_received_view_model.dart';

class PaymentReceivedView extends StatelessWidget {
  const PaymentReceivedView({
    super.key,
    required this.orderId,
    this.initialOrder,
  });

  final String orderId;
  final Order? initialOrder;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) {
        final repository = context.read<LaundryRepository>();
        final viewModel = PaymentReceivedViewModel(repository);
        if (initialOrder != null) {
          viewModel.order = initialOrder;
        } else {
          viewModel.load(orderId);
        }
        return viewModel;
      },
      builder: (context, _) => _PaymentReceivedBody(orderId: orderId),
    );
  }
}

class _PaymentReceivedBody extends StatelessWidget {
  const _PaymentReceivedBody({required this.orderId});

  final String orderId;

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<PaymentReceivedViewModel>();
    final order = viewModel.order;
    final theme = Theme.of(context);

    if (viewModel.isLoading && order == null) {
      return const LkAppChrome(
        title: 'Pembayaran Diterima',
        child: Center(child: CircularProgressIndicator()),
      );
    }

    if (order == null) {
      return LkAppChrome(
        title: 'Pembayaran Diterima',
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

    final paidAt = order.paidAtLabel ?? 'Hari ini, 15.15 WIB';
    final methodLabel = order.paymentMethod?.label ?? 'QRIS';

    return LkAppChrome(
      title: 'Pembayaran Diterima',
      child: LkPageContent(
        maxWidth: 640,
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 40),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Center(child: LkSuccessMark(size: 76)),
            const SizedBox(height: 16),
            Text(
              'Pembayaran Diterima',
              textAlign: TextAlign.center,
              style: theme.textTheme.headlineMedium,
            ),
            const SizedBox(height: 6),
            Text(
              'Pesananmu segera diproses oleh Mitra LaundryKu',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium,
            ),
            const SizedBox(height: 14),
            Center(
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: AppColors.successSurface,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.verified_rounded,
                      color: AppColors.success,
                      size: 16,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      '$paidAt • Otomatis Terverifikasi',
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: AppColors.success,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 22),
            LkSurfaceCard(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Nomor Pesanan',
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: AppColors.textTertiary,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.3,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              order.orderNumber,
                              style: theme.textTheme.titleLarge?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                      ),
                      LkStatusPill.forOrder(order.status),
                    ],
                  ),
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 12),
                    child: Divider(),
                  ),
                  LkDetailRow(label: 'Metode Pembayaran', value: methodLabel),
                  LkDetailRow(label: 'Waktu Pembayaran', value: paidAt),
                  LkDetailRow(
                    label: 'Layanan',
                    value:
                        '${order.service.name} (${order.weightLabel})',
                  ),
                  LkDetailRow(
                    label: 'Mitra Pengerjaan',
                    value: order.partnerName,
                  ),
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 12),
                    child: Divider(),
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Total Pembayaran',
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Termasuk pajak & kemasan',
                              style: theme.textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                      Text(
                        formatRupiah(order.finalPrice),
                        style: theme.textTheme.headlineSmall?.copyWith(
                          color: AppColors.primaryDark,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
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
                  const Icon(
                    Icons.local_laundry_service_outlined,
                    color: AppColors.primary,
                    size: 20,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Pakaian Segera Diproses',
                          style: theme.textTheme.titleSmall?.copyWith(
                            color: AppColors.primaryDark,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Mitra sedang menyiapkan penimbangan dan pencucian higienis. Anda dapat memantau tiap tahap secara real-time.',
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
            const SizedBox(height: 22),
            FilledButton(
              onPressed: () => context.pushNamed(
                AppRouteNames.tracking,
                pathParameters: {'orderId': order.id},
              ),
              child: const Text('Lihat Pengerjaan'),
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: () => context.go(AppRoutes.home),
              child: const Text('Kembali ke Beranda'),
            ),
          ],
        ),
      ),
    );
  }
}
