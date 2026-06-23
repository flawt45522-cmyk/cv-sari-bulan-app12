import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/services/auth_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../shared/widgets/atoms/app_text.dart';
import '../../../shared/widgets/atoms/app_text_button.dart';
import '../../../shared/widgets/molecules/auth_footer.dart';
import '../../../shared/widgets/molecules/auth_header.dart';
import '../../../shared/widgets/molecules/register_form.dart';

class RegisterPage extends ConsumerStatefulWidget {
  const RegisterPage({super.key});

  @override
  ConsumerState<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends ConsumerState<RegisterPage> {
  bool _isLoading = false;
  String? _errorMessage;
  bool _agreeToTerms = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              AuthHeader(
                title: 'Buat Akun',
                subtitle: 'Bergabunglah dengan ribuan bisnis yang menggunakan CV. Sari Bulan POS',
                showLogo: true,
                onBack: () {
                  if (context.canPop()) {
                    context.pop();
                  } else {
                    context.go('/login');
                  }
                },
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                child: RegisterForm(
                  onSubmit: _handleRegister,
                  onLogin: () => context.go('/login'),
                  isLoading: _isLoading,
                  errorMessage: _errorMessage,
                  agreeToTerms: _agreeToTerms,
                  onAgreeToTermsChanged: (value) {
                    setState(() {
                      _agreeToTerms = value;
                    });
                  },
                ),
              ),
              AuthFooter(
                primaryText: 'Sudah punya akun?',
                actionText: 'Masuk',
                onAction: () => context.go('/login'),
                links: [
                  AppTextButton(
                    'Persyaratan Layanan',
                    onPressed: () => _showTermsDialog(),
                  ),
                  AppTextButton(
                    'Kebijakan Privasi',
                    onPressed: () => _showPrivacyDialog(),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _handleRegister(
    String name,
    String email,
    String password,
    String confirmPassword,
  ) async {
    if (!_agreeToTerms) {
      if (mounted) {
        setState(() {
          _errorMessage =
              'Harap setujui Persyaratan Layanan dan Kebijakan Privasi';
        });
      }
      return;
    }

    if (password != confirmPassword) {
      if (mounted) {
        setState(() {
          _errorMessage = 'Kata sandi tidak cocok';
        });
      }
      return;
    }

    if (mounted) {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });
    }

    try {
      final authService = ref.read(authServiceProvider);

      User? user;
      try {
        final credential = await authService.createUserWithEmailAndPassword(
          email: email,
          password: password,
        );
        user = credential.user;
      } catch (e) {
        if (e.toString().contains('PigeonUserDetails')) {
          await Future.delayed(const Duration(seconds: 1));
          user = authService.currentUser;
          if (user != null) {
          } else {
            throw Exception('Gagal membuat pengguna: $e');
          }
        } else {
          throw e;
        }
      }

      if (user != null) {
        try {
          await authService.updateUserProfile(displayName: name);
        } catch (e) {
          if (e.toString().contains('PigeonUserInfo')) {
          } else {}
        }

        final businessName = '$name Store';
        try {
          await authService.createUserDocument(
            uid: user.uid,
            email: email,
            displayName: name,
            businessName: businessName,
          );
        } catch (e) {}
      } else {
        throw Exception('Gagal membuat pengguna - tidak ada pengguna yang dikembalikan');
      }

      if (mounted) {
        context.go('/home');
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = e.toString();
        });
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _showTermsDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: AppText(
          'Persyaratan Layanan',
          variant: AppTextVariant.titleLarge,
          color: AppColors.textPrimary,
        ),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppText(
                'Terakhir Diperbarui: Desember 2024',
                variant: AppTextVariant.caption,
                color: AppColors.textSecondary,
              ),
              const SizedBox(height: AppSpacing.md),
              AppText(
                '1. Penerimaan Persyaratan',
                variant: AppTextVariant.titleSmall,
                color: AppColors.textPrimary,
              ),
              const SizedBox(height: AppSpacing.sm),
              AppText(
                'Dengan menggunakan CV. Sari Bulan POS, Anda setuju untuk terikat oleh Persyaratan Layanan ini. Jika Anda tidak menyetujui persyaratan ini, mohon jangan gunakan layanan kami.',
                variant: AppTextVariant.bodyMedium,
                color: AppColors.textPrimary,
              ),
              const SizedBox(height: AppSpacing.md),
              AppText(
                '2. Penggunaan Layanan',
                variant: AppTextVariant.titleSmall,
                color: AppColors.textPrimary,
              ),
              const SizedBox(height: AppSpacing.sm),
              AppText(
                'CV. Sari Bulan POS dirancang untuk tujuan bisnis yang sah. Anda tidak boleh menggunakan layanan ini untuk aktivitas ilegal atau tidak sah.',
                variant: AppTextVariant.bodyMedium,
                color: AppColors.textPrimary,
              ),
              const SizedBox(height: AppSpacing.md),
              AppText(
                '3. Data dan Privasi',
                variant: AppTextVariant.titleSmall,
                color: AppColors.textPrimary,
              ),
              const SizedBox(height: AppSpacing.sm),
              AppText(
                'Data bisnis Anda disimpan dengan aman dan hanya dapat diakses oleh Anda. Kami tidak membagikan data Anda dengan pihak ketiga tanpa persetujuan eksplisit Anda.',
                variant: AppTextVariant.bodyMedium,
                color: AppColors.textPrimary,
              ),
              const SizedBox(height: AppSpacing.md),
              AppText(
                '4. Ketersediaan Layanan',
                variant: AppTextVariant.titleSmall,
                color: AppColors.textPrimary,
              ),
              const SizedBox(height: AppSpacing.sm),
              AppText(
                'Kami berusaha untuk menjaga ketersediaan layanan yang tinggi, tetapi kami tidak menjamin akses tanpa gangguan ke layanan.',
                variant: AppTextVariant.bodyMedium,
                color: AppColors.textPrimary,
              ),
            ],
          ),
        ),
        actions: [
          AppTextButton('Tutup', onPressed: () => Navigator.pop(context)),
        ],
      ),
    );
  }

  void _showPrivacyDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: AppText(
          'Kebijakan Privasi',
          variant: AppTextVariant.titleLarge,
          color: AppColors.textPrimary,
        ),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppText(
                'Terakhir Diperbarui: Desember 2024',
                variant: AppTextVariant.caption,
                color: AppColors.textSecondary,
              ),
              const SizedBox(height: AppSpacing.md),
              AppText(
                '1. Informasi yang Kami Kumpulkan',
                variant: AppTextVariant.titleSmall,
                color: AppColors.textPrimary,
              ),
              const SizedBox(height: AppSpacing.sm),
              AppText(
                'Kami mengumpulkan informasi yang Anda berikan langsung kepada kami, seperti saat Anda membuat akun, termasuk nama, alamat email, dan informasi bisnis Anda.',
                variant: AppTextVariant.bodyMedium,
                color: AppColors.textPrimary,
              ),
              const SizedBox(height: AppSpacing.md),
              AppText(
                '2. Bagaimana Kami Menggunakan Informasi Anda',
                variant: AppTextVariant.titleSmall,
                color: AppColors.textPrimary,
              ),
              const SizedBox(height: AppSpacing.sm),
              AppText(
                'Kami menggunakan informasi Anda untuk menyediakan, memelihara, dan meningkatkan layanan kami, memproses transaksi, dan berkomunikasi dengan Anda tentang akun Anda.',
                variant: AppTextVariant.bodyMedium,
                color: AppColors.textPrimary,
              ),
              const SizedBox(height: AppSpacing.md),
              AppText(
                '3. Keamanan Data',
                variant: AppTextVariant.titleSmall,
                color: AppColors.textPrimary,
              ),
              const SizedBox(height: AppSpacing.sm),
              AppText(
                'Kami menerapkan langkah-langkah keamanan yang sesuai untuk melindungi informasi pribadi Anda dari akses, perubahan, pengungkapan, atau penghancuran yang tidak sah.',
                variant: AppTextVariant.bodyMedium,
                color: AppColors.textPrimary,
              ),
              const SizedBox(height: AppSpacing.md),
              AppText(
                '4. Berbagi Data',
                variant: AppTextVariant.titleSmall,
                color: AppColors.textPrimary,
              ),
              const SizedBox(height: AppSpacing.sm),
              AppText(
                'Kami tidak menjual, memperdagangkan, atau mentransfer informasi pribadi Anda ke pihak ketiga tanpa persetujuan Anda, kecuali sebagaimana diwajibkan oleh hukum.',
                variant: AppTextVariant.bodyMedium,
                color: AppColors.textPrimary,
              ),
              const SizedBox(height: AppSpacing.md),
              AppText(
                '5. Hak Anda',
                variant: AppTextVariant.titleSmall,
                color: AppColors.textPrimary,
              ),
              const SizedBox(height: AppSpacing.sm),
              AppText(
                'Anda memiliki hak untuk mengakses, memperbarui, atau menghapus informasi pribadi Anda. Anda dapat melakukannya melalui pengaturan akun Anda atau dengan menghubungi kami.',
                variant: AppTextVariant.bodyMedium,
                color: AppColors.textPrimary,
              ),
            ],
          ),
        ),
        actions: [
          AppTextButton('Tutup', onPressed: () => Navigator.pop(context)),
        ],
      ),
    );
  }
}
