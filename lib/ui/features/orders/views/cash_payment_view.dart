import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:flutter/services.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../domain/repositories/laundry_repository.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/lk_app_chrome.dart';
import '../../../core/widgets/lk_detail_row.dart';
import '../../../core/widgets/lk_icon_badge.dart';
import '../../../core/widgets/lk_page_content.dart';
import '../../../core/widgets/lk_status_pill.dart';
import '../../../core/widgets/lk_surface_card.dart';
import '../view_models/cash_payment_view_model.dart';

class CashPaymentView extends StatelessWidget {
  const CashPaymentView({super.key, required this.orderId});

  final String orderId;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) {
        final repository = context.read<LaundryRepository>();
        return CashPaymentViewModel(repository)..load(orderId);
      },
      builder: (context, _) => _CashPaymentBody(orderId: orderId),
    );
  }
}

class _CashPaymentBody extends StatelessWidget {
  const _CashPaymentBody({required this.orderId});

  final String orderId;

  static const _outletName = 'LaundryKu Express Mertoyudan';
  static const _outletAddress =
      'Jl. Mayjen Bambang Sugeng No. 45, Mertoyudan, Magelang';
  static const _outletHours = 'Buka Hari Ini • Tutup pukul 21.00 WIB';
  static const _outletDistance = '1.2 km dari Anda';

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<CashPaymentViewModel>();
    final order = viewModel.order;
    final theme = Theme.of(context);

    if (viewModel.isLoading && order == null) {
      return const LkAppChrome(
        title: 'Pembayaran',
        child: Center(child: CircularProgressIndicator()),
      );
    }

    if (order == null) {
      return LkAppChrome(
        title: 'Pembayaran',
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

    return LkAppChrome(
      title: 'Pembayaran',
      child: LkPageContent(
        maxWidth: 640,
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 40),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Status Transaksi',
                    style: theme.textTheme.titleMedium,
                  ),
                ),
                LkStatusPill.forOrder(order.status),
              ],
            ),
            const SizedBox(height: 18),
            LkSurfaceCard(
              padding: const EdgeInsets.all(22),
              color: AppColors.primarySurface,
              borderColor: const Color(0xFFD5E2FF),
              child: Column(
                children: [
                  Text(
                    'Tunjukkan kode pesanan ini ke kasir outlet',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    order.orderNumber,
                    style: theme.textTheme.displaySmall?.copyWith(
                      color: AppColors.primaryDark,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1,
                    ),
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: () => _copyCode(context, order.id),
                    icon: const Icon(Icons.copy_rounded, size: 17),
                    label: const Text('Salin Kode'),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(0, 38),
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Text(
                      'PINDAI DI KASIR',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.titleLarge?.copyWith(
                        color: AppColors.white,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 2,
                      ),
                    ),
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
                    'Total Bayar Tunai',
                    style: theme.textTheme.titleMedium,
                  ),
                  const SizedBox(height: 10),
                  LkDetailRow(
                    label:
                        '${order.service.name} (${order.weightLabel})',
                    value: formatRupiah(order.finalPrice),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            LkSurfaceCard(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const LkIconBadge(
                        icon: Icons.storefront_outlined,
                        size: 44,
                        iconSize: 22,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _outletName,
                              style: theme.textTheme.titleMedium,
                            ),
                            const SizedBox(height: 3),
                            Text(
                              _outletAddress,
                              style: theme.textTheme.bodySmall,
                            ),
                            const SizedBox(height: 3),
                            Text(
                              _outletHours,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: AppColors.success,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      const Icon(
                        Icons.near_me_outlined,
                        size: 16,
                        color: AppColors.primary,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        _outletDistance,
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              'Membuka lokasi outlet di aplikasi peta...',
                            ),
                          ),
                        );
                      },
                      icon: const Icon(Icons.map_outlined, size: 18),
                      label: const Text('Buka Lokasi di Peta'),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.warningSurface.withValues(alpha: 0.45),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: AppColors.warningSurface,
                ),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.info_outline_rounded,
                    color: AppColors.warning,
                    size: 18,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Cucian belum dikerjakan sebelum pembayaran tunai diterima dan diverifikasi oleh kasir outlet.',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            FilledButton(
              onPressed: () => context.pushNamed(
                AppRouteNames.tracking,
                pathParameters: {'orderId': order.id},
              ),
              child: const Text('Lihat Status Pesanan'),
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

  Future<void> _copyCode(BuildContext context, String code) async {
    await Clipboard.setData(ClipboardData(text: code));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Kode $code disalin ke papan klip.')),
    );
  }
}
