import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../domain/models/customer.dart';
import '../../../../domain/repositories/laundry_repository.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/lk_page_content.dart';
import '../../../core/widgets/lk_section_header.dart';
import '../../../core/widgets/lk_surface_card.dart';
import '../view_models/profile_view_model.dart';

class ProfileView extends StatelessWidget {
  const ProfileView({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) {
        final repository = context.read<LaundryRepository>();
        return ProfileViewModel(repository)..load();
      },
      builder: (context, _) => const _ProfileBody(),
    );
  }
}

class _ProfileBody extends StatelessWidget {
  const _ProfileBody();

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<ProfileViewModel>();
    final theme = Theme.of(context);
    final customer = viewModel.customer;

    if (viewModel.isLoading && customer == null) {
      return const SafeArea(
        bottom: false,
        child: Center(child: CircularProgressIndicator()),
      );
    }

    if (customer == null) {
      return SafeArea(
        bottom: false,
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(viewModel.errorMessage ?? 'Profil tidak ditemukan.'),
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
        maxWidth: 640,
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 40),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Profil', style: theme.textTheme.headlineLarge),
            const SizedBox(height: 16),
            _UserCard(customer: customer),
            const SizedBox(height: 14),
            _PointsCard(customer: customer),
            const SizedBox(height: 18),
            const LkSectionHeader(title: 'Akun & Layanan'),
            const SizedBox(height: 12),
            LkSurfaceCard(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  _MenuTile(
                    icon: Icons.location_on_outlined,
                    title: 'Alamat Penjemputan',
                    subtitle: customer.address.detail,
                    onTap: () => context.pushNamed(AppRouteNames.profileAddress),
                  ),
                  const Divider(height: 1, indent: 16, endIndent: 16),
                  _MenuTile(
                    icon: Icons.receipt_long_outlined,
                    title: 'Pesanan Saya',
                    subtitle: 'Lihat pesanan aktif & riwayat',
                    onTap: () => context.go(AppRoutes.orders),
                  ),
                  const Divider(height: 1, indent: 16, endIndent: 16),
                  _MenuTile(
                    icon: Icons.notifications_none_rounded,
                    title: 'Notifikasi',
                    subtitle: 'Kabar cucian & promo terbaru',
                    onTap: () => context.go(AppRoutes.notifications),
                  ),
                  const Divider(height: 1, indent: 16, endIndent: 16),
                  _MenuTile(
                    icon: Icons.support_agent_outlined,
                    title: 'Bantuan Layanan',
                    subtitle: 'Hubungi tim LaundryKu',
                    onTap: () => _showHelpDialog(context, customer),
                  ),
                  const Divider(height: 1, indent: 16, endIndent: 16),
                  _MenuTile(
                    icon: Icons.info_outline_rounded,
                    title: 'Tentang LaundryKu',
                    subtitle: 'Versi 1.0.0',
                    onTap: () => _showAboutDialog(context),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),
            OutlinedButton.icon(
              onPressed: viewModel.isLoggingOut
                  ? null
                  : () => _confirmLogout(context, viewModel),
              icon: viewModel.isLoggingOut
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.logout_rounded, size: 18),
              label: const Text('Keluar'),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.danger,
                side: const BorderSide(color: AppColors.dangerSurface),
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showHelpDialog(BuildContext context, Customer customer) {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Bantuan Layanan'),
        content: Text(
          'Halo ${customer.name}, tim LaundryKu siap membantu setiap hari '
          '08.00–20.00 WIB.\n\nWhatsApp: ${customer.phone}\nEmail: ${customer.email}',
        ),
        actions: [
          TextButton(
            onPressed: () => context.pop(),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }

  void _showAboutDialog(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Tentang LaundryKu'),
        content: const Text(
          'LaundryKu — Pakaian bersih, rapi, dan kilat. Antar-jemput gratis '
          'untuk pemesanan minimal 3 kg.',
        ),
        actions: [
          TextButton(
            onPressed: () => context.pop(),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmLogout(
    BuildContext context,
    ProfileViewModel viewModel,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Keluar dari LaundryKu?'),
        content: const Text(
          'Kamu tetap bisa melihat pesanan aktif setelah masuk kembali.',
        ),
        actions: [
          TextButton(
            onPressed: () => context.pop(false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => context.pop(true),
            child: const Text('Keluar'),
          ),
        ],
      ),
    );

    if (confirmed != true || !context.mounted) return;

    await viewModel.logout();
    if (!context.mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Kamu berhasil keluar. Sampai jumpa!')),
    );
    context.go(AppRoutes.home);
  }
}

class _UserCard extends StatelessWidget {
  const _UserCard({required this.customer});

  final Customer customer;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final initial = customer.name.isEmpty
        ? '?'
        : customer.name.characters.first.toUpperCase();

    return LkSurfaceCard(
      padding: const EdgeInsets.all(20),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 58,
            height: 58,
            decoration: const BoxDecoration(
              color: AppColors.primary,
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                initial,
                style: theme.textTheme.headlineSmall?.copyWith(
                  color: AppColors.white,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  customer.name,
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 6),
                _ContactRow(
                  icon: Icons.mail_outline_rounded,
                  label: customer.email.isEmpty ? '-' : customer.email,
                ),
                const SizedBox(height: 4),
                _ContactRow(
                  icon: Icons.phone_outlined,
                  label: customer.phone.isEmpty ? '-' : customer.phone,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ContactRow extends StatelessWidget {
  const _ContactRow({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 16, color: AppColors.textTertiary),
        const SizedBox(width: 6),
        Flexible(
          child: Text(
            label,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        ),
      ],
    );
  }
}

class _PointsCard extends StatelessWidget {
  const _PointsCard({required this.customer});

  final Customer customer;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.primaryDark, AppColors.primary],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: AppColors.white.withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(
              Icons.stars_rounded,
              color: AppColors.white,
              size: 24,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${formatNumber(customer.points)} Poin',
                  style: theme.textTheme.titleLarge?.copyWith(
                    color: AppColors.white,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Tukarkan dengan diskon cucian berikutnya',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: AppColors.white.withValues(alpha: 0.85),
                  ),
                ),
              ],
            ),
          ),
          FilledButton(
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Fitur tukar poin segera hadir.'),
                ),
              );
            },
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.white,
              foregroundColor: AppColors.primaryDark,
              minimumSize: const Size(0, 38),
              padding: const EdgeInsets.symmetric(horizontal: 14),
            ),
            child: const Text('Tukar'),
          ),
        ],
      ),
    );
  }
}

class _MenuTile extends StatelessWidget {
  const _MenuTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: AppColors.primarySoft,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: AppColors.primary, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: theme.textTheme.titleSmall),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.chevron_right_rounded,
              color: AppColors.textTertiary,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }
}
