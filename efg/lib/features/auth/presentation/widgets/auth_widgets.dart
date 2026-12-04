import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/constants/app_assets.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_theme.dart';

/// Club emblem + wordmark ("IEU / Engineering for Good").
class ClubLogo extends StatelessWidget {
  const ClubLogo({super.key, this.size = 56});

  final double size;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        ClipOval(
          child: _AssetOr(
            asset: AppAssets.logo,
            width: size,
            height: size,
            fit: BoxFit.cover,
            fallback: Container(
              width: size,
              height: size,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [AppColors.primary, AppColors.primaryDark],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                shape: BoxShape.circle,
              ),
              child: Icon(LucideIcons.chevronsUp, color: Colors.white, size: size * 0.6),
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        Flexible(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('IEU', style: textTheme.headlineSmall?.copyWith(height: 1.05, color: AppColors.primaryDark)),
              Text(
                'Engineering for Good',
                style: textTheme.titleLarge?.copyWith(height: 1.1, color: AppColors.primaryDark),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Campus photo with rounded corners and a fade into the scaffold background.
class CampusBanner extends StatelessWidget {
  const CampusBanner({super.key, this.height = 170});

  final double height;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: AppRadius.card,
      child: SizedBox(
        height: height,
        width: double.infinity,
        child: Stack(
          fit: StackFit.expand,
          children: [
            _AssetOr(asset: AppAssets.campusHero, fit: BoxFit.cover, fallback: const _CampusIllustration()),
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  stops: const [0, 0.78, 1],
                  colors: [
                    Theme.of(context).scaffoldBackgroundColor.withValues(alpha: 0),
                    Theme.of(context).scaffoldBackgroundColor.withValues(alpha: 0),
                    Theme.of(context).scaffoldBackgroundColor,
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Drawn stand-in used until `assets/images/campus_hero.jpg` is added.
class _CampusIllustration extends StatelessWidget {
  const _CampusIllustration();

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFEAF1FE), Color(0xFFDCE7FD)],
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            right: 28,
            top: 18,
            child: Container(
              width: 64,
              height: 64,
              decoration: const BoxDecoration(color: Color(0xFFFDBA8C), shape: BoxShape.circle),
            ),
          ),
          const Positioned(
            left: 18,
            bottom: 10,
            child: Icon(LucideIcons.treePalm, size: 64, color: Color(0xFF64748B)),
          ),
          const Positioned(
            right: 16,
            bottom: 8,
            child: Icon(LucideIcons.treePalm, size: 52, color: Color(0xFF64748B)),
          ),
          const Align(
            alignment: Alignment(0, 0.7),
            child: Icon(LucideIcons.landmark, size: 84, color: AppColors.primaryDark),
          ),
        ],
      ),
    );
  }
}

/// "—— veya ——"
class OrDivider extends StatelessWidget {
  const OrDivider({super.key, this.label = 'veya'});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Expanded(child: Divider(color: AppColors.border)),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
          child: Text(label, style: Theme.of(context).textTheme.bodySmall),
        ),
        const Expanded(child: Divider(color: AppColors.border)),
      ],
    );
  }
}

/// İzmir Ekonomi Üniversitesi footer.
class UniversityFooter extends StatelessWidget {
  const UniversityFooter({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _AssetOr(
          asset: AppAssets.ieuLogo,
          height: 28,
          fallback: const Icon(LucideIcons.graduationCap, color: Color(0xFFF97316), size: 26),
        ),
        const SizedBox(width: AppSpacing.sm),
        Flexible(
          child: Text(
            AppStrings.university,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.labelLarge?.copyWith(color: AppColors.textBody),
          ),
        ),
      ],
    );
  }
}

/// Google "G" mark. Uses `assets/icons/google.png` when present.
class GoogleLogo extends StatelessWidget {
  const GoogleLogo({super.key, this.size = 20});

  final double size;

  @override
  Widget build(BuildContext context) {
    return _AssetOr(
      asset: AppAssets.googleIcon,
      width: size,
      height: size,
      fallback: CustomPaint(size: Size.square(size), painter: _GoogleGPainter()),
    );
  }
}

class _GoogleGPainter extends CustomPainter {
  static const _blue = Color(0xFF4285F4);
  static const _green = Color(0xFF34A853);
  static const _yellow = Color(0xFFFBBC05);
  static const _red = Color(0xFFEA4335);

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = size.width * 0.2;
    final rect = Rect.fromLTWH(stroke / 2, stroke / 2, size.width - stroke, size.height - stroke);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke;

    double rad(double deg) => deg * math.pi / 180;

    void arc(Color c, double start, double sweep) =>
        canvas.drawArc(rect, rad(start), rad(sweep), false, paint..color = c);

    arc(_red, 200, 120);
    arc(_yellow, 145, 55);
    arc(_green, 45, 100);
    arc(_blue, 0, 45);

    final center = size.height / 2;
    canvas.drawRect(
      Rect.fromLTRB(size.width / 2, center - stroke / 2, size.width - stroke / 4, center + stroke / 2),
      Paint()..color = _blue,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Shows an asset image, or [fallback] if the asset is missing.
class _AssetOr extends StatelessWidget {
  const _AssetOr({required this.asset, required this.fallback, this.width, this.height, this.fit});

  final String asset;
  final Widget fallback;
  final double? width;
  final double? height;
  final BoxFit? fit;

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      asset,
      width: width,
      height: height,
      fit: fit,
      errorBuilder: (_, _, _) => fallback,
    );
  }
}
