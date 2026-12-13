import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../domain/models/laundry_service.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/lk_icon_badge.dart';
import '../../../core/widgets/lk_page_content.dart';
import '../../../core/widgets/lk_responsive_two_column.dart';
import '../../../core/widgets/lk_section_header.dart';
import '../../../core/widgets/lk_surface_card.dart';
import '../view_models/home_view_model.dart';

class HomeView extends StatelessWidget {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    final viewModel = context.read<HomeViewModel>();

    return ListenableBuilder(
      listenable: viewModel,
      builder: (context, _) {
        if (viewModel.isLoading) {
          return const SafeArea(
            bottom: false,
            child: Center(child: CircularProgressIndicator()),
          );
        }

        if (viewModel.customer == null) {
          return SafeArea(
            bottom: false,
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    viewModel.errorMessage ?? 'Gagal memuat beranda.',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: viewModel.load,
                    child: const Text('Coba Lagi'),
                  ),
                ],
              ),
            ),
          );
        }

        return SafeArea(
          bottom: false,
          child: LkPageContent(
            maxWidth: 1080,
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 40),
            child: LkResponsiveTwoColumn(
              breakpoint: 900,
              left: _HomeLeftColumn(viewModel: viewModel),
              right: _HomeRightColumn(viewModel: viewModel),
            ),
          ),
        );
      },
    );
  }
}

class _HomeLeftColumn extends StatelessWidget {
  const _HomeLeftColumn({required this.viewModel});

  final HomeViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _HomeHeader(viewModel: viewModel),
        const SizedBox(height: 20),
        _PromoCard(viewModel: viewModel),
        const SizedBox(height: 16),
        const _HeroCard(),
        const SizedBox(height: 20),
        _PickupDetails(viewModel: viewModel),
      ],
    );
  }
}

class _HomeRightColumn extends StatelessWidget {
  const _HomeRightColumn({required this.viewModel});

  final HomeViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LkSectionHeader(
          title: 'Pilih Layanan',
          subtitle: 'Bisa satuan atau kiloan',
        ),
        const SizedBox(height: 12),
        for (final service in viewModel.services) ...[
          _ServiceCard(
            service: service,
            selected: service.id == viewModel.selectedService?.id,
            onTap: () => viewModel.selectService(service.id),
          ),
          const SizedBox(height: 10),
        ],
        const SizedBox(height: 10),
        LkSectionHeader(
          title: 'Jenis Cucian',
          subtitle: 'Pilih satu atau lebih',
        ),
        const SizedBox(height: 12),
        _ItemTypeSelector(viewModel: viewModel),
        const SizedBox(height: 22),
        _OrderSummary(viewModel: viewModel),
      ],
    );
  }
}

class _HomeHeader extends StatelessWidget {
  const _HomeHeader({required this.viewModel});

  final HomeViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final customer = viewModel.customer;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Beranda',
                style: theme.textTheme.labelMedium?.copyWith(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.3,
                ),
              ),
              const SizedBox(height: 4),
              Text('Halo, ${customer?.name ?? 'Budi'}', style: theme.textTheme.headlineLarge),
              const SizedBox(height: 4),
              Row(
                children: [
                  const Icon(
                    Icons.location_on_outlined,
                    size: 16,
                    color: AppColors.textTertiary,
                  ),
                  const SizedBox(width: 4),
                  Flexible(
                    child: Text(
                      customer?.address.detail.split(',').take(2).join(', ') ??
                          'Mertoyudan, Magelang',
                      style: theme.textTheme.bodySmall,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        _PointsPill(points: customer?.points ?? 0),
      ],
    );
  }
}

class _PointsPill extends StatelessWidget {
  const _PointsPill({required this.points});

  final int points;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.stars_rounded,
            color: AppColors.warning,
            size: 18,
          ),
          const SizedBox(width: 6),
          Text(
            '${formatNumber(points)} Poin',
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _PromoCard extends StatelessWidget {
  const _PromoCard({required this.viewModel});

  final HomeViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.primarySoft,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFD6E3FF)),
      ),
      child: Row(
        children: [
          const LkIconBadge(
            icon: Icons.local_offer_outlined,
            background: AppColors.surface,
            size: 42,
            iconSize: 20,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'PROMO SPESIAL',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: AppColors.primaryDark,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.6,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  'Antar-Jemput Gratis min. 3kg',
                  style: theme.textTheme.titleSmall,
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          FilledButton(
            onPressed: () {
              viewModel.showPromoClaimed();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Promo berhasil diklaim.')),
              );
            },
            style: FilledButton.styleFrom(
              minimumSize: const Size(0, 38),
              padding: const EdgeInsets.symmetric(horizontal: 16),
              backgroundColor: AppColors.primary,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: const Text('KLAIM'),
          ),
        ],
      ),
    );
  }
}

class _HeroCard extends StatelessWidget {
  const _HeroCard();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: Container(
        constraints: const BoxConstraints(minHeight: 208),
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [AppColors.primaryDark, AppColors.primary],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Stack(
          children: [
            Positioned(
              right: -34,
              top: -34,
              child: _DecorativeCircle(size: 150, opacity: 0.08),
            ),
            Positioned(
              right: 34,
              bottom: -34,
              child: _DecorativeCircle(size: 110, opacity: 0.1),
            ),
            Positioned(
              right: 18,
              bottom: 8,
              child: Icon(
                Icons.local_laundry_service_rounded,
                size: 118,
                color: AppColors.white.withValues(alpha: 0.14),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(22),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.max,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.successSurface,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      'HIGIENIS 100%',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: AppColors.success,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    'Pakaian Bersih & Rapi',
                    style: theme.textTheme.headlineLarge?.copyWith(
                      color: AppColors.white,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Kilat',
                    style: theme.textTheme.titleLarge?.copyWith(
                      color: const Color(0xFFB7F6EF),
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 6),
                  SizedBox(
                    width: 220,
                    child: Text(
                      'Siap dijemput dalam hitungan menit',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: AppColors.white.withValues(alpha: 0.82),
                      ),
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
}

class _DecorativeCircle extends StatelessWidget {
  const _DecorativeCircle({required this.size, required this.opacity});

  final double size;
  final double opacity;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: AppColors.white.withValues(alpha: opacity),
      ),
    );
  }
}

class _ServiceCard extends StatelessWidget {
  const _ServiceCard({
    required this.service,
    required this.selected,
    required this.onTap,
  });

  final LaundryService service;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final icon = switch (service.id) {
      'cuci-kering' => Icons.dry_cleaning_rounded,
      'setrika-saja' => Icons.iron_rounded,
      _ => Icons.local_laundry_service_rounded,
    };

    return LkSurfaceCard(
      onTap: onTap,
      padding: const EdgeInsets.all(14),
      borderColor: selected ? AppColors.primary : AppColors.border,
      borderWidth: selected ? 1.6 : 1,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          LkIconBadge(
            icon: icon,
            background: selected
                ? AppColors.primary
                : AppColors.primarySurface,
            foreground: selected ? AppColors.white : AppColors.primary,
            size: 44,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        service.name,
                        style: theme.textTheme.titleMedium,
                      ),
                    ),
                    if (service.isPopular) ...[
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.warningSurface,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          'POPULER',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: AppColors.warning,
                            fontWeight: FontWeight.w800,
                            fontSize: 9,
                          ),
                        ),
                      ),
                    ],
                    if (selected) ...[
                      const SizedBox(width: 6),
                      const Icon(
                        Icons.check_circle_rounded,
                        color: AppColors.primary,
                        size: 17,
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  service.description,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall,
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                formatRupiah(service.pricePerKg),
                style: theme.textTheme.titleSmall?.copyWith(
                  color: selected ? AppColors.primary : AppColors.textPrimary,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 2),
              Text('/kg', style: theme.textTheme.labelSmall),
            ],
          ),
        ],
      ),
    );
  }
}

class _ItemTypeSelector extends StatelessWidget {
  const _ItemTypeSelector({required this.viewModel});

  final HomeViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth < 340 ? 2 : 4;
        final spacing = 8.0;
        final width =
            (constraints.maxWidth - spacing * (columns - 1)) / columns;

        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: [
            for (final item in viewModel.itemTypes)
              SizedBox(
                width: width,
                child: _ItemTypeTile(
                  label: item.label,
                  icon: _itemTypeIcon(item.id),
                  selected: viewModel.selectedItemTypeIds.contains(item.id),
                  onTap: () => viewModel.toggleItemType(item.id),
                ),
              ),
          ],
        );
      },
    );
  }

  IconData _itemTypeIcon(String id) {
    return switch (id) {
      'pakaian' => Icons.checkroom_rounded,
      'selimut' => Icons.bed_rounded,
      'sepatu' => Icons.directions_walk_rounded,
      _ => Icons.category_outlined,
    };
  }
}

class _ItemTypeTile extends StatelessWidget {
  const _ItemTypeTile({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Ink(
          height: 74,
          decoration: BoxDecoration(
            color: selected ? AppColors.primarySoft : AppColors.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: selected ? AppColors.primary : AppColors.border,
              width: selected ? 1.4 : 1,
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 22,
                color: selected ? AppColors.primary : AppColors.textTertiary,
              ),
              const SizedBox(height: 5),
              Text(
                label,
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: selected ? AppColors.primary : AppColors.textSecondary,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PickupDetails extends StatelessWidget {
  const _PickupDetails({required this.viewModel});

  final HomeViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final address = viewModel.customer?.address.detail ?? '-';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LkSectionHeader(title: 'Detail Penjemputan'),
        const SizedBox(height: 12),
        LkSurfaceCard(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  const LkIconBadge(
                    icon: Icons.location_on_outlined,
                    size: 36,
                    iconSize: 18,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Alamat Jemput',
                      style: theme.textTheme.titleSmall,
                    ),
                  ),
                  TextButton(
                    onPressed: () => _showAddressSheet(context, address),
                    child: const Text('Ubah'),
                  ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.only(left: 46, right: 4),
                child: Text(
                  address,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 14),
                child: Divider(),
              ),
              Row(
                children: [
                  const LkIconBadge(
                    icon: Icons.event_outlined,
                    size: 36,
                    iconSize: 18,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Jadwal Jemput',
                      style: theme.textTheme.titleSmall,
                    ),
                  ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.only(left: 46, right: 4),
                child: Text(
                  viewModel.pickupSchedule,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 14),
                child: Divider(),
              ),
              Row(
                children: [
                  const LkIconBadge(
                    icon: Icons.edit_note_rounded,
                    size: 36,
                    iconSize: 18,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Catatan Khusus (Opsional)',
                      style: theme.textTheme.titleSmall,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              TextField(
                onChanged: viewModel.updateNote,
                minLines: 2,
                maxLines: 3,
                decoration: const InputDecoration(
                  hintText: 'Contoh: Jangan campur baju putih, pagar hitam...',
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  void _showAddressSheet(BuildContext context, String address) {
    showModalBottomSheet<void>(
      context: context,
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(22, 4, 22, 28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Alamat Penjemputan',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 12),
              Text(address, style: Theme.of(context).textTheme.bodyMedium),
              const SizedBox(height: 20),
              FilledButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Tutup'),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _OrderSummary extends StatelessWidget {
  const _OrderSummary({required this.viewModel});

  final HomeViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return LkSurfaceCard(
      color: AppColors.primarySurface,
      borderColor: const Color(0xFFD5E2FF),
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Estimasi Total (3 kg)',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      formatRupiah(viewModel.estimatedTotal),
                      style: theme.textTheme.headlineMedium?.copyWith(
                        color: AppColors.primaryDark,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                '/ cucian',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: AppColors.textTertiary,
                ),
              ),
            ],
          ),
          if (viewModel.errorMessage != null) ...[
            const SizedBox(height: 10),
            Text(
              viewModel.errorMessage!,
              style: theme.textTheme.bodySmall?.copyWith(
                color: AppColors.danger,
              ),
            ),
          ],
          const SizedBox(height: 16),
          FilledButton(
            onPressed: viewModel.isSubmitting
                ? null
                : () => _submit(context),
            child: viewModel.isSubmitting
                ? const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.4,
                      color: AppColors.white,
                    ),
                  )
                : const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text('Kirim Pesanan'),
                      SizedBox(width: 8),
                      Icon(Icons.arrow_forward_rounded, size: 18),
                    ],
                  ),
          ),
          const SizedBox(height: 8),
          Text(
            'Pesanan diteruskan ke mitra kurir LaundryKu terdekat.',
            textAlign: TextAlign.center,
            style: theme.textTheme.labelSmall,
          ),
        ],
      ),
    );
  }

  Future<void> _submit(BuildContext context) async {
    final order = await viewModel.submitOrder();
    if (!context.mounted) return;

    if (order == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(viewModel.errorMessage ?? 'Pesanan gagal dikirim.'),
        ),
      );
      return;
    }

    context.pushNamed(AppRouteNames.orderSuccess, extra: order);
  }
}
