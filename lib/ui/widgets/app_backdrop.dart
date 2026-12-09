import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:personal_finance_budget_tracker/app/app_theme.dart';

class AppBackdrop extends StatelessWidget {
  const AppBackdrop({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Stack(
    fit: StackFit.expand,
    children: [
      const DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFF4FAFF), AppTheme.background, Color(0xFFF3F0FF)],
          ),
        ),
      ),
      Positioned(
        top: -110,
        right: -120,
        child: _Glow(color: AppTheme.sky.withValues(alpha: 0.62), size: 320),
      ),
      Positioned(
        bottom: -130,
        left: -120,
        child: _Glow(
          color: AppTheme.lavender.withValues(alpha: 0.42),
          size: 340,
        ),
      ),
      Positioned(
        top: 250,
        left: -150,
        child: _Glow(color: Colors.white.withValues(alpha: 0.75), size: 270),
      ),
      child,
    ],
  );
}

class _Glow extends StatelessWidget {
  const _Glow({required this.color, required this.size});

  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) => ImageFiltered(
    imageFilter: ImageFilter.blur(sigmaX: 70, sigmaY: 70),
    child: Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    ),
  );
}
