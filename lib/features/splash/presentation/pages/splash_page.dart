import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../dashboard/presentation/pages/main_navigation_page.dart';

class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeInAnimation;
  late Animation<double> _zoomAnimation;
  late Animation<Color?> _bgColorAnimation;
  late Animation<double> _fadeOutAnimation;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    );

    // 1. Initial Fade In & Entrance (0.0 -> 0.3)
    _fadeInAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Interval(0.0, 0.3, curve: Curves.easeOut),
      ),
    );

    // 2. Fast Zooming towards the '+' symbol (0.3 -> 0.85)
    _zoomAnimation = Tween<double>(begin: 1.0, end: 40.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Interval(0.3, 0.85, curve: Curves.fastOutSlowIn),
      ),
    );

    // 3. Screen Background Color Transition (Green -> Orange) (0.45 -> 0.9)
    _bgColorAnimation = ColorTween(
      begin: AppColors.primary,
      end: AppColors.secondary,
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Interval(0.45, 0.9, curve: Curves.easeInOut),
      ),
    );

    // 4. Smooth Fade Out to Dashboard (0.85 -> 1.0)
    _fadeOutAnimation = Tween<double>(begin: 1.0, end: 0.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Interval(0.85, 1.0, curve: Curves.easeOut),
      ),
    );

    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        _navigateToDashboard();
      }
    });

    _controller.forward();
  }

  void _navigateToDashboard() {
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) =>
            const MainNavigationPage(),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(
            opacity: animation,
            child: child,
          );
        },
        transitionDuration: const Duration(milliseconds: 250),
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Scaffold(
          backgroundColor: _bgColorAnimation.value ?? AppColors.primary,
          body: RepaintBoundary(
            child: FadeTransition(
              opacity: _fadeOutAnimation,
              child: Center(
                child: Opacity(
                  opacity: _fadeInAnimation.value,
                  child: Transform.scale(
                    scale: _zoomAnimation.value,
                    // Alignment points directly at center of '+' symbol in SVG logo
                    alignment: const Alignment(0.77, 0.05),
                    child: SvgPicture.asset(
                      'assets/images/Logo dalam Bunda+.svg',
                      width: 140,
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
