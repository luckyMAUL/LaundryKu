import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../domain/repositories/laundry_repository.dart';
import '../../../core/widgets/lk_app_chrome.dart';
import '../../../core/widgets/lk_icon_badge.dart';
import '../../../core/widgets/lk_page_content.dart';
import '../../../core/widgets/lk_section_header.dart';
import '../../../core/widgets/lk_surface_card.dart';
import '../view_models/profile_address_view_model.dart';

class ProfileAddressView extends StatelessWidget {
  const ProfileAddressView({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) {
        final repository = context.read<LaundryRepository>();
        return ProfileAddressViewModel(repository)..load();
      },
      builder: (context, _) => const _ProfileAddressBody(),
    );
  }
}

class _ProfileAddressBody extends StatefulWidget {
  const _ProfileAddressBody();

  @override
  State<_ProfileAddressBody> createState() => _ProfileAddressBodyState();
}

class _ProfileAddressBodyState extends State<_ProfileAddressBody> {
  final TextEditingController _controller = TextEditingController();
  bool _initialized = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<ProfileAddressViewModel>();
    final theme = Theme.of(context);
    final customer = viewModel.customer;

    if (!_initialized && customer != null) {
      _controller.text = customer.address.detail;
      _initialized = true;
    }

    if (viewModel.isLoading && customer == null) {
      return const LkAppChrome(
        title: 'Profil',
        child: Center(child: CircularProgressIndicator()),
      );
    }

    if (customer == null) {
      return LkAppChrome(
        title: 'Profil',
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

    return LkAppChrome(
      title: 'Profil',
      child: LkPageContent(
        maxWidth: 640,
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 40),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            LkSurfaceCard(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  Container(
                    width: 52,
                    height: 52,
                    decoration: const BoxDecoration(
                      color: AppColors.primary,
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: Text(
                        customer.name.characters.first.toUpperCase(),
                        style: theme.textTheme.titleLarge?.copyWith(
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
                        const SizedBox(height: 2),
                        Text(
                          customer.email.isEmpty
                              ? customer.phone
                              : customer.email,
                          style: theme.textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            const LkSectionHeader(title: 'Alamat Penjemputan'),
            const SizedBox(height: 12),
            LkSurfaceCard(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      const LkIconBadge(
                        icon: Icons.location_on_outlined,
                        size: 40,
                        iconSize: 20,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          customer.address.label,
                          style: theme.textTheme.titleSmall,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: _controller,
                    minLines: 3,
                    maxLines: 5,
                    decoration: const InputDecoration(
                      hintText: 'Masukkan alamat penjemputan lengkap...',
                    ),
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
                  if (viewModel.savedMessage != null) ...[
                    const SizedBox(height: 10),
                    Text(
                      viewModel.savedMessage!,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: AppColors.success,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 20),
            FilledButton(
              onPressed: viewModel.isSaving
                  ? null
                  : () => _save(context, viewModel),
              child: viewModel.isSaving
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.4,
                        color: AppColors.white,
                      ),
                    )
                  : const Text('Simpan Alamat'),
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

  Future<void> _save(
    BuildContext context,
    ProfileAddressViewModel viewModel,
  ) async {
    final success = await viewModel.save(_controller.text);
    if (!context.mounted) return;
    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(viewModel.savedMessage ?? 'Alamat tersimpan.')),
      );
    }
  }
}
