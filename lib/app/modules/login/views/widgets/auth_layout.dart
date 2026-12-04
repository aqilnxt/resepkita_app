import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:resepkita_app/app/core/theme/app_colors.dart';
import 'package:resepkita_app/app/core/widgets/app_icon_button.dart';
import 'package:resepkita_app/app/core/widgets/brand_logo.dart';

/// Kerangka halaman Login & Register: lingkaran dekoratif, logo, sapaan, judul.
class AuthLayout extends StatelessWidget {
  const AuthLayout({
    super.key,
    required this.eyebrow,
    required this.title,
    required this.subtitle,
    required this.child,
  });

  final String eyebrow;
  final String title;
  final String subtitle;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final text = Theme.of(context).textTheme;
    return Scaffold(
      body: Stack(
        children: [
          Positioned(
            top: -130,
            right: -110,
            child: Container(
              width: 280,
              height: 280,
              decoration: BoxDecoration(color: t.primarySoft, shape: BoxShape.circle),
            ),
          ),
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (Navigator.of(context).canPop())
                    AppIconButton(
                      icon: Icons.arrow_back_ios_new_rounded,
                      tooltip: 'Kembali',
                      style: AppIconButtonStyle.surface,
                      onPressed: Get.back,
                    )
                  else
                    const SizedBox(height: 44),
                  const SizedBox(height: 20),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(color: t.primarySoft, shape: BoxShape.circle),
                    child: const BrandLogo(size: 64),
                  ),
                  const SizedBox(height: 28),
                  Text(eyebrow, style: text.bodyLarge?.copyWith(color: t.textMuted)),
                  const SizedBox(height: 2),
                  Text(title, style: text.displaySmall),
                  const SizedBox(height: 6),
                  Text(subtitle, style: text.bodyMedium?.copyWith(fontSize: 14)),
                  const SizedBox(height: 32),
                  child,
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// "Belum punya akun? Daftar Sekarang" dengan garis bawah kuning.
class AuthFooterLink extends StatelessWidget {
  const AuthFooterLink({
    super.key,
    required this.question,
    required this.link,
    required this.onTap,
  });

  final String question;
  final String link;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Center(
      child: Wrap(
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text(question, style: TextStyle(color: t.textMuted, fontSize: 14)),
          InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(8),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 12),
              child: Container(
                padding: const EdgeInsets.only(bottom: 2),
                decoration: const BoxDecoration(
                  border: Border(bottom: BorderSide(color: AppColors.primary, width: 3)),
                ),
                child: Text(
                  link,
                  style: TextStyle(color: t.textPrimary, fontSize: 14, fontWeight: FontWeight.w700),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
