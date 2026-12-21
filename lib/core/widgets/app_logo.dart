import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Ilova belgisi: yarim shaffof kvadrat ichida soat + sariq "eslatma" nuqtasi.
class AppLogo extends StatelessWidget {
  const AppLogo({super.key, this.size = 88});
  final double size;

  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: const Color(0x1FFFFFFF),
          borderRadius: BorderRadius.circular(size * 0.3),
          border: Border.all(color: const Color(0x33FFFFFF)),
        ),
        child: Stack(alignment: Alignment.center, children: [
          Icon(Icons.schedule_rounded, color: Colors.white, size: size * 0.55),
          Positioned(
            top: size * 0.16,
            right: size * 0.16,
            child: Container(
              width: size * 0.16,
              height: size * 0.16,
              decoration: BoxDecoration(
                color: AppColors.reminder,
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.gradientBottom, width: size * 0.03),
              ),
            ),
          ),
        ]),
      );
}

/// To'liq ekranli brend gradienti (splash va auth sahifalari uchun).
class BrandBackground extends StatelessWidget {
  const BrandBackground({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [AppColors.gradientTop, AppColors.gradientBottom],
          ),
        ),
        child: SizedBox.expand(child: child),
      );
}
