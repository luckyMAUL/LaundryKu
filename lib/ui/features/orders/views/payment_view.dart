import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../domain/models/payment_method.dart';
import '../../../../domain/repositories/laundry_repository.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/lk_app_chrome.dart';
import '../../../core/widgets/lk_page_content.dart';
import '../../../core/widgets/lk_section_header.dart';
import '../../../core/widgets/lk_surface_card.dart';
import '../view_models/payment_view_model.dart';

class PaymentView extends StatelessWidget {
  const PaymentView({super.key, required this.orderId});

  final String orderId;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) {
        final repository = context.read<LaundryRepository>();
        return PaymentViewModel(repository)..load(orderId);
      },
      builder: (context, _) =>
          _PaymentScaffold(orderId: orderId),
    );
  }
}

class _PaymentScaffold extends StatelessWidget {
  const _PaymentScaffold({required this.orderId});

  final String orderId;

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<PaymentViewModel>();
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
            LkSurfaceCard(
              padding: const EdgeInsets.all(20),
              color: AppColors.primarySurface,
              borderColor: const Color(0xFFD5E2FF),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Total Tagihan',
                              style: theme.textTheme.labelMedium?.copyWith(
                                color: AppColors.textTertiary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              formatRupiah(viewModel.total),
                              style: theme.textTheme.displaySmall?.copyWith(
                                color: AppColors.primaryDark,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        order.orderNumber,
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: AppColors.textTertiary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${order.service.name} Reguler  •  ${order.weightLabel}',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),
            LkSectionHeader(title: 'Metode Pembayaran'),
            const SizedBox(height: 14),
            _GroupLabel(
              label: 'DIGITAL',
              badges: const ['Direkomendasikan', 'Otomatis'],
            ),
            const SizedBox(height: 10),
            for (final method in const [
              PaymentMethod.qris,
              PaymentMethod.virtualAccount,
              PaymentMethod.eWallet,
            ]) ...[
              _PaymentMethodCard(
                method: method,
                selected: viewModel.selectedMethod == method,
                onTap: () => viewModel.selectMethod(method),
              ),
              const SizedBox(height: 10),
            ],
            const SizedBox(height: 8),
            _GroupLabel(
              label: 'Opsi Pengecualian / Darurat',
              badges: const ['Kasir Outlet'],
            ),
            const SizedBox(height: 10),
            _PaymentMethodCard(
              method: PaymentMethod.cash,
              selected: viewModel.selectedMethod == PaymentMethod.cash,
              onTap: () => viewModel.selectMethod(PaymentMethod.cash),
            ),
            const SizedBox(height: 14),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.lock_outlined,
                  color: AppColors.success,
                  size: 16,
                ),
                const SizedBox(width: 6),
                Text(
                  'Transaksi Aman & Terenkripsi',
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: AppColors.success,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            LkSurfaceCard(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text('Rincian Pembayaran', style: theme.textTheme.titleMedium),
                  const SizedBox(height: 12),
                  _BreakdownRow(
                    label:
                        'Layanan Cuci (${order.weightLabel} × ${formatRupiah(order.service.pricePerKg)})',
                    value: formatRupiah(viewModel.serviceCost),
                  ),
                  const SizedBox(height: 8),
                  _BreakdownRow(
                    label: 'Biaya Antar-Jemput',
                    value: formatRupiah(viewModel.pickupFee),
                  ),
                  const SizedBox(height: 8),
                  _BreakdownRow(
                    label: 'Diskon Pelanggan Baru',
                    value: '-${formatRupiah(0)}',
                  ),
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 12),
                    child: Divider(),
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Total Akhir',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      Text(
                        formatRupiah(viewModel.total),
                        style: theme.textTheme.titleLarge?.copyWith(
                          color: AppColors.primaryDark,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            if (viewModel.errorMessage != null) ...[
              const SizedBox(height: 12),
              Text(
                viewModel.errorMessage!,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: AppColors.danger,
                ),
              ),
            ],
            const SizedBox(height: 20),
            FilledButton(
              onPressed: viewModel.isBusy
                  ? null
                  : () => _pay(context, viewModel),
              child: viewModel.isBusy
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.4,
                        color: AppColors.white,
                      ),
                    )
                  : const Text('Bayar Sekarang'),
            ),
            const SizedBox(height: 10),
            Text(
              'Dengan melanjutkan pembayaran, Anda menyetujui Syarat & Ketentuan restoran LaundryKu.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall?.copyWith(
                color: AppColors.textTertiary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pay(BuildContext context, PaymentViewModel viewModel) async {
    final success = await viewModel.pay(orderId);
    if (!context.mounted) return;

    if (!success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(viewModel.errorMessage ?? 'Pembayaran gagal.'),
        ),
      );
      return;
    }

    if (viewModel.selectedMethod == PaymentMethod.cash) {
      context.pushNamed(
        AppRouteNames.cashPayment,
        pathParameters: {'orderId': orderId},
        extra: viewModel.order,
      );
      return;
    }

    context.goNamed(
      AppRouteNames.paymentReceived,
      pathParameters: {'orderId': orderId},
      extra: viewModel.order,
    );
  }
}

class _GroupLabel extends StatelessWidget {
  const _GroupLabel({required this.label, required this.badges});

  final String label;
  final List<String> badges;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: theme.textTheme.labelMedium?.copyWith(
              color: AppColors.textTertiary,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.6,
            ),
          ),
        ),
        for (var i = 0; i < badges.length; i++) ...[
          if (i > 0) const SizedBox(width: 6),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.primarySoft,
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              badges[i],
              style: theme.textTheme.labelSmall?.copyWith(
                color: AppColors.primaryDark,
                fontWeight: FontWeight.w700,
                fontSize: 10,
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _PaymentMethodCard extends StatelessWidget {
  const _PaymentMethodCard({
    required this.method,
    required this.selected,
    required this.onTap,
  });

  final PaymentMethod method;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final icon = switch (method) {
      PaymentMethod.qris => Icons.qr_code_rounded,
      PaymentMethod.virtualAccount => Icons.account_balance_outlined,
      PaymentMethod.eWallet => Icons.account_balance_wallet_outlined,
      PaymentMethod.cash => Icons.storefront_outlined,
    };

    return LkSurfaceCard(
      onTap: onTap,
      padding: const EdgeInsets.all(14),
      borderColor: selected ? AppColors.primary : AppColors.border,
      borderWidth: selected ? 1.6 : 1,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: selected ? AppColors.primary : AppColors.primarySoft,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(
              icon,
              color: selected ? AppColors.white : AppColors.primary,
              size: 22,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(method.label, style: theme.textTheme.titleSmall),
                    ),
                    if (method == PaymentMethod.qris) ...[
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.successSurface,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          'INSTAN',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: AppColors.success,
                            fontWeight: FontWeight.w800,
                            fontSize: 9,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 3),
                Text(
                  method == PaymentMethod.cash
                      ? 'Khusus jika tidak punya saldo digital / lokasi dekat outlet. Cucian dikerjakan setelah bayar di kasir.'
                      : method.description,
                  style: theme.textTheme.bodySmall,
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Icon(
            selected
                ? Icons.radio_button_checked_rounded
                : Icons.radio_button_off_rounded,
            color: selected ? AppColors.primary : AppColors.textTertiary,
            size: 22,
          ),
        ],
      ),
    );
  }
}

class _BreakdownRow extends StatelessWidget {
  const _BreakdownRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        ),
        Text(
          value,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
