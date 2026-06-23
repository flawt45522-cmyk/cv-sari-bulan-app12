import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../shared/widgets/atoms/app_text.dart';
import '../../../shared/widgets/atoms/app_text_button.dart';
import '../../../shared/widgets/molecules/auth_footer.dart';
import '../../../shared/widgets/molecules/auth_header.dart';

class WelcomePage extends StatelessWidget {
  const WelcomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    AuthHeader(
                      title: 'Selamat Datang di CV. Sari Bulan POS',
                      subtitle:
                          'Solusi point-of-sale lengkap untuk bisnis kecil Anda',
                      showLogo: true,
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    _buildFeaturesList(),
                    const SizedBox(height: AppSpacing.xl),
                    _buildBenefitsSection(),
                  ],
                ),
              ),
            ),
            AuthFooter(
              primaryText: 'Siap untuk memulai?',
              actionText: 'Mulai',
              onAction: () => context.go('/register'),
              links: [
                AppTextButton(
                  'Sudah punya akun? Masuk',
                  onPressed: () => context.go('/login'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFeaturesList() {
    final features = [
      {
        'icon': Icons.point_of_sale,
        'title': 'Point of Sale yang Mudah',
        'description': 'Proses penjualan dengan cepat dan efisien',
      },
      {
        'icon': Icons.inventory,
        'title': 'Manajemen Inventaris',
        'description': 'Lacak tingkat stok dan kelola produk',
      },
      {
        'icon': Icons.analytics,
        'title': 'Analitik Penjualan',
        'description': 'Dapatkan wawasan tentang kinerja bisnis Anda',
      },
      {
        'icon': Icons.receipt,
        'title': 'Struk Digital',
        'description': 'Buat dan kirim struk melalui email kepada pelanggan',
      },
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      child: Column(
        children: features.map((feature) {
          return Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.lg),
            child: Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: AppColors.primaryContainer,
                    borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                  ),
                  child: Icon(
                    feature['icon'] as IconData,
                    color: AppColors.primary,
                    size: 24,
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AppText(
                        feature['title'] as String,
                        variant: AppTextVariant.titleMedium,
                        color: AppColors.textPrimary,
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      AppText(
                        feature['description'] as String,
                        variant: AppTextVariant.bodyMedium,
                        color: AppColors.textSecondary,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildBenefitsSection() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.primaryContainer,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
      ),
      child: Column(
        children: [
          AppText(
            'Mengapa Memilih CV. Sari Bulan POS?',
            variant: AppTextVariant.titleLarge,
            color: AppColors.onPrimaryContainer,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.md),
          AppText(
            '• Tanpa biaya penyiapan atau langganan bulanan\n'
            '• Bekerja offline saat internet tidak tersedia\n'
            '• Antarmuka yang mudah digunakan untuk semua tingkat keahlian\n'
            '• Cadangan cloud data Anda yang aman\n'
            '• Dukungan pelanggan 24/7',
            variant: AppTextVariant.bodyMedium,
            color: AppColors.onPrimaryContainer,
          ),
        ],
      ),
    );
  }
}
