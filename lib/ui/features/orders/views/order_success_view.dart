import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/lk_page_content.dart';
import '../../../core/widgets/lk_status_pill.dart';
import '../../../core/widgets/lk_success_mark.dart';
import '../../../core/widgets/lk_surface_card.dart';
import '../view_models/order_success_view_model.dart';

class OrderSuccessView extends StatelessWidget {
  const OrderSuccessView({super.key});

  @override
  Widget build(BuildContext context) {
    final viewModel = context.read<OrderSuccessViewModel>();

    return ListenableBuilder(
      listenable: viewModel,
      builder: (context, _) {
        final order = viewModel.order;

        if (viewModel.isLoading && order == null) {
          return const SafeArea(
            bottom: false,
            child: Center(child: CircularProgressIndicator()),
          );
        }

        if (order == null) {
          return SafeArea(
            bottom: false,
            child: Center(
              child: Text(
                viewModel.errorMessage ?? 'Pesanan tidak ditemukan.',
              ),
            ),
          );
        }

        final theme = Theme.of(context);

        return SafeArea(
          bottom: false,
          child: LkPageContent(
            maxWidth: 640,
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 40),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Beranda',
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: AppColors.textTertiary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Pesanan terkirim ke mitra kurir',
                  style: theme.textTheme.titleLarge,
                ),
                const SizedBox(height: 24),
                const Center(child: LkSuccessMark(size: 76)),
                const SizedBox(height: 16),
                Text(
                  'Pesanan Berhasil Dikirim',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.headlineMedium,
                ),
                const SizedBox(height: 6),
                Text(
                  'Mitra LaundryKu akan segera menjemput cucianmu',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium,
                ),
                const SizedBox(height: 22),
                LkSurfaceCard(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'NO. PESANAN',
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: AppColors.textTertiary,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 0.5,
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
                        padding: EdgeInsets.symmetric(vertical: 16),
                        child: Divider(),
                      ),
                      _FieldGroup(
                        icon: Icons.local_laundry_service_outlined,
                        label: 'Jenis Layanan',
                        value: order.serviceAndItemsLabel,
                        hint: 'Estimasi 2 hari kerja selesai',
                      ),
                      const SizedBox(height: 18),
                      _FieldGroup(
                        icon: Icons.location_on_outlined,
                        label: 'Alamat Penjemputan',
                        value: order.pickupAddress.detail,
                      ),
                      const SizedBox(height: 18),
                      _FieldGroup(
                        icon: Icons.event_outlined,
                        label: 'Jadwal Jemput',
                        value: order.pickupSchedule,
                        hint: 'Kurir akan menghubungi via WhatsApp',
                      ),
                      const SizedBox(height: 18),
                      _FieldGroup(
                        icon: Icons.payments_outlined,
                        label: 'Estimasi Biaya',
                        value:
                            '${formatRupiah(order.estimatedPrice)} Tunai / COD',
                        hint: 'Ditimbang ulang saat pengambilan',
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
                        Icons.tips_and_updates_outlined,
                        color: AppColors.primary,
                        size: 20,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Tips Persiapan',
                              style: theme.textTheme.titleSmall?.copyWith(
                                color: AppColors.primaryDark,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Pastikan pakaian kotor sudah dikemas rapi dalam kantong saat kurir LaundryKu tiba di lokasi penjemputan.',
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
                    AppRouteNames.billDetail,
                    pathParameters: {'orderId': order.id},
                  ),
                  child: const Text('Lihat Pesanan'),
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
      },
    );
  }
}

class _FieldGroup extends StatelessWidget {
  const _FieldGroup({
    required this.icon,
    required this.label,
    required this.value,
    this.hint,
  });

  final IconData icon;
  final String label;
  final String value;
  final String? hint;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: AppColors.primarySoft,
            borderRadius: BorderRadius.circular(11),
          ),
          child: Icon(icon, color: AppColors.primary, size: 18),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: AppColors.textTertiary,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.3,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                value,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w600,
                ),
              ),
              if (hint != null) ...[
                const SizedBox(height: 2),
                Text(hint!, style: theme.textTheme.bodySmall),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
