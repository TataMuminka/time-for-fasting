import 'package:flutter/material.dart';

import '../../app/theme.dart';

/// Brand mark used on onboarding and splash screens.
class BrandLogo extends StatelessWidget {
  const BrandLogo({super.key, this.size = 96, this.radius});

  final double size;
  final double? radius;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius ?? size * 0.26),
      child: Image.asset(
        'assets/branding/logo.png',
        width: size,
        height: size,
        fit: BoxFit.cover,
        filterQuality: FilterQuality.high,
        errorBuilder: (context, error, stackTrace) => Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [AppColors.primary, AppColors.primaryLight],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(radius ?? size * 0.26),
          ),
          child: Icon(
            Icons.timer_outlined,
            color: Colors.white,
            size: size * 0.5,
          ),
        ),
      ),
    );
  }
}
