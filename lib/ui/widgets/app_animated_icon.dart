import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:personal_finance_budget_tracker/app/app_theme.dart';

enum AppIconKind { wallet, transaction, categories, budget, report, privacy }

class AppAnimatedIcon extends StatefulWidget {
  const AppAnimatedIcon({
    super.key,
    required this.kind,
    this.size = 46,
    this.animated = true,
  });

  final AppIconKind kind;
  final double size;
  final bool animated;

  @override
  State<AppAnimatedIcon> createState() => _AppAnimatedIconState();
}

class _AppAnimatedIconState extends State<AppAnimatedIcon>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  static const _icons = {
    AppIconKind.wallet: Icons.account_balance_wallet_rounded,
    AppIconKind.transaction: Icons.receipt_long_rounded,
    AppIconKind.categories: Icons.category_rounded,
    AppIconKind.budget: Icons.savings_rounded,
    AppIconKind.report: Icons.insert_chart_rounded,
    AppIconKind.privacy: Icons.lock_rounded,
  };

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    );
    if (widget.animated) _controller.forward();
  }

  @override
  void didUpdateWidget(covariant AppAnimatedIcon oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.animated && !oldWidget.animated) {
      _controller.forward(from: 0);
    } else if (!widget.animated && oldWidget.animated) {
      _controller.stop();
      _controller.value = 0;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _controller,
    builder: (context, child) {
      final phase = widget.animated ? _controller.value * math.pi : 0.0;
      final tilt = math.sin(phase) * 0.08;
      return Transform(
        alignment: Alignment.center,
        transform: Matrix4.identity()
          ..setEntry(3, 2, 0.001)
          ..rotateY(tilt)
          ..rotateX(tilt * 0.45)
          ..translate(0.0, -math.sin(phase) * 2.0),
        child: child,
      );
    },
    child: Container(
      width: widget.size + 25,
      height: widget.size + 25,
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.72),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white.withValues(alpha: 0.96)),
        boxShadow: [
          BoxShadow(
            color: AppTheme.navy.withValues(alpha: 0.10),
            offset: const Offset(0, 7),
            blurRadius: 14,
          ),
        ],
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Transform.translate(
            offset: const Offset(2, 3),
            child: Icon(
              _icons[widget.kind]!,
              size: widget.size,
              color: AppTheme.navy.withValues(alpha: 0.3),
            ),
          ),
          ShaderMask(
            shaderCallback: (bounds) => const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [AppTheme.sky, AppTheme.primary, Color(0xFF6650C4)],
            ).createShader(bounds),
            child: Icon(
              _icons[widget.kind]!,
              size: widget.size,
              color: Colors.white,
              semanticLabel: _label(widget.kind),
            ),
          ),
        ],
      ),
    ),
  );

  String _label(AppIconKind kind) => switch (kind) {
    AppIconKind.wallet => 'Wallet icon',
    AppIconKind.transaction => 'Transaction icon',
    AppIconKind.categories => 'Categories icon',
    AppIconKind.budget => 'Budget icon',
    AppIconKind.report => 'Report icon',
    AppIconKind.privacy => 'Privacy icon',
  };
}
