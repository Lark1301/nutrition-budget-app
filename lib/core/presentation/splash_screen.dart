import 'dart:async';

import 'package:flutter/material.dart';
import 'package:opennutritracker/core/presentation/disclaimer_consent_screen.dart';
import 'package:opennutritracker/core/utils/navigation_options.dart';

/// First screen shown on launch: the NutriTier ouroboros badge
/// making a single accelerating-then-settling spin, after which it routes on
/// to the main screen (returning user) or onboarding (first run).
///
/// The native launch screen (Android `launch_background`, iOS
/// `LaunchScreen.storyboard`) paints the same canvas colour behind the Flutter
/// engine while it boots, so the hand-off into this animated splash is seamless.
class SplashScreen extends StatefulWidget {
  /// Whether the user has already completed onboarding. Decides where the
  /// splash routes once the animation finishes.
  final bool userInitialized;

  const SplashScreen({super.key, required this.userInitialized});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  static const _logoSize = 168.0;
  static const _startDelay = Duration(milliseconds: 350);
  static const _spinDuration = Duration(milliseconds: 1700);

  late final AnimationController _controller;
  late final Animation<double> _spin;
  Timer? _startTimer;
  bool _navigated = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: _spinDuration);

    // Accelerate in, then decelerate to a stop — mirrors the design mock's
    // cubic-bezier easing (0.45, 0, 0.12, 1). A single full turn (turns: 0 → 1)
    // leaves the badge back in its original upright position.
    _spin = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Cubic(0.45, 0.0, 0.12, 1.0),
      ),
    );

    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed) _goNext();
    });

    // Honour the OS "reduce motion" setting: skip the spin and move on.
    final reduceMotion = WidgetsBinding
        .instance
        .platformDispatcher
        .accessibilityFeatures
        .disableAnimations;
    if (reduceMotion) {
      _startTimer = Timer(const Duration(milliseconds: 600), _goNext);
    } else {
      // A short beat on the upright logo before the spin begins.
      _startTimer = Timer(_startDelay, () {
        if (mounted) _controller.forward();
      });
    }
  }

  Future<void> _goNext() async {
    if (_navigated || !mounted) return;
    _navigated = true;
    final nextRoute = widget.userInitialized
        ? NavigationOptions.mainRoute
        : NavigationOptions.onboardingRoute;
    // First-launch disclaimer consent sits before onboarding/main.
    // checkDisclaimerConsent fails open, so a preference-read problem
    // can never strand the user on the splash.
    final decision = await checkDisclaimerConsent(
      userInitialized: widget.userInitialized,
    );
    if (!mounted) return;
    if (decision == DisclaimerConsentDecision.show) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(
          builder: (_) => DisclaimerConsentScreen(nextRoute: nextRoute),
        ),
      );
    } else {
      Navigator.of(context).pushReplacementNamed(nextRoute);
    }
  }

  @override
  void dispose() {
    _startTimer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // NutriTier ouroboros badge (same artwork as the app icon) making a
    // single full turn, replacing the upstream rings-and-spoon splash.
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Center(
        child: SizedBox(
          width: _logoSize,
          height: _logoSize,
          child: RotationTransition(
            turns: _spin,
            child: ClipOval(
              child: Image.asset(
                'assets/icon/ont_logo_square_color_back_1024x1024.png',
                width: _logoSize,
                height: _logoSize,
                fit: BoxFit.cover,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
