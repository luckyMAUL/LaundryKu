import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../domain/repositories/laundry_repository.dart';
import '../../../core/widgets/lk_app_chrome.dart';
import '../../../core/widgets/lk_icon_badge.dart';
import '../../../core/widgets/lk_page_content.dart';
import '../../../core/widgets/lk_status_pill.dart';
import '../../../core/widgets/lk_surface_card.dart';
import '../view_models/help_view_model.dart';

class HelpView extends StatelessWidget {
  const HelpView({super.key, required this.orderId});

  final String orderId;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) {
        final repository = context.read<LaundryRepository>();
        return HelpViewModel(repository)..load(orderId);
      },
      builder: (context, _) => _HelpBody(orderId: orderId),
    );
  }
}

class _HelpBody extends StatelessWidget {
  const _HelpBody({required this.orderId});

  final String orderId;

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<HelpViewModel>();
    final order = viewModel.order;
    final theme = Theme.of(context);

    if (viewModel.isLoading && order == null) {
      return const LkAppChrome(
        title: 'Bantuan Layanan',
        child: Center(child: CircularProgressIndicator()),
      );
    }

    if (order == null) {
      return LkAppChrome(
        title: 'Bantuan Layanan',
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
      title: 'Bantuan Layanan',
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
                    children: [
                      Expanded(
                        child: Text(
                          'Pesanan ${order.orderNumber}',
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      LkStatusPill.forOrder(order.status),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      const LkIconBadge(
                        icon: Icons.event_outlined,
                        size: 38,
                        iconSize: 19,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Jadwal',
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: AppColors.textTertiary,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              order.pickupSchedule,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: AppColors.textPrimary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: AppColors.primarySurface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFD5E2FF)),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.chat_bubble_outline_rounded,
                    color: AppColors.primary,
                    size: 20,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Kurir akan menghubungi via WhatsApp. Pastikan pakaian kotor sudah dikemas rapi dalam kantong saat kurir tiba di lokasi penjemputan.',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: AppColors.textSecondary,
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
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Butuh bantuan lain?',
                    style: theme.textTheme.titleMedium,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Layanan pelanggan LaundryKu siap membantu setiap hari 08.00 – 20.00 WIB. Kamu juga bisa menghubungi mitra langsung dari halaman pengerjaan.',
                    style: theme.textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            FilledButton(
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Menghubungi mitra via WhatsApp...'),
                  ),
                );
              },
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.chat_bubble_outline_rounded, size: 18),
                  SizedBox(width: 8),
                  Text('Hubungi Mitra via WhatsApp'),
                ],
              ),
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: () => context.pop(),
              child: const Text('Tutup'),
            ),
          ],
        ),
      ),
    );
  }
}
