import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../utils/app_colors.dart';
import '../widgets/confetti.dart';
import '../widgets/feature_card.dart';
import '../widgets/halftone_background.dart';
import '../widgets/wallet_icon.dart';

/// Animated splash/intro screen for "blinkit MONEY".
///
/// Timeline (master controller is 7.2s, all sub-animations are intervals
/// expressed as fractions of that controller):
///
/// | t (ms)      | event                                            |
/// |-------------|--------------------------------------------------|
/// | 0   – 580   | Wallet fades in + scales down + blur clears      |
/// | 580 – 2300  | Confetti burst #1 (top → middle)                 |
/// | 2000 – 4500 | Wallet wobble (CCW → through-zero → CW → settle) |
/// | 2300 – 3000 | "blinkit" wordmark fades in                      |
/// | 3000 – 3750 | "MONEY" wordmark fades in                        |
/// | 3600 – 4750 | Confetti burst #2 (smaller, layered above)       |
/// | 4500 – 5300 | Hero (wallet + brand) shrinks and rises          |
/// | 5200 – 5600 | Feature card 1 slides up                         |
/// | 5450 – 5900 | Feature card 2 slides up                         |
/// | 5800 – 6200 | Feature card 3 slides up                         |
/// | 6200 – 6500 | Settings gear fades in                           |
/// | 6300 – 6900 | "Add Money" + "Claim Gift Card" slide up         |
/// | 6200 – 7200 | "Enjoy seamless one tap payments" watermark      |
class BlinkitMoneyScreen extends StatefulWidget {
  const BlinkitMoneyScreen({super.key});

  @override
  State<BlinkitMoneyScreen> createState() => _BlinkitMoneyScreenState();
}

class _BlinkitMoneyScreenState extends State<BlinkitMoneyScreen>
    with TickerProviderStateMixin {
  static const _totalMs = 7200;

  late final AnimationController _intro;

  late final Animation<double> _walletFadeIn;
  late final Animation<double> _confetti1;
  late final Animation<double> _walletWobble;
  late final Animation<double> _brandBlinkit;
  late final Animation<double> _brandMoney;
  late final Animation<double> _confetti2;
  late final Animation<double> _heroSettle;
  late final Animation<double> _card1;
  late final Animation<double> _card2;
  late final Animation<double> _card3;
  late final Animation<double> _settingsReveal;
  late final Animation<double> _bottomReveal;
  late final Animation<double> _tagline;
  late final Animation<double> _halftoneFade;

  @override
  void initState() {
    super.initState();
    _intro = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: _totalMs),
    );

    _halftoneFade = CurvedAnimation(
      parent: _intro,
      curve: const Interval(0.00, 0.06, curve: Curves.easeOut),
    );

    _walletFadeIn = CurvedAnimation(
      parent: _intro,
      curve: const Interval(0.00, 0.08, curve: Curves.easeOutCubic),
    );

    _confetti1 = CurvedAnimation(
      parent: _intro,
      curve: const Interval(0.08, 0.32, curve: Curves.linear),
    );

    _walletWobble = CurvedAnimation(
      parent: _intro,
      // We drive the wobble across the whole 2.0s–4.5s window so the
      // piecewise easing inside [_walletAngle] decides the actual shape.
      curve: const Interval(0.28, 0.62, curve: Curves.linear),
    );

    _brandBlinkit = CurvedAnimation(
      parent: _intro,
      curve: const Interval(0.32, 0.42, curve: Curves.easeOutCubic),
    );
    _brandMoney = CurvedAnimation(
      parent: _intro,
      curve: const Interval(0.42, 0.52, curve: Curves.easeOutCubic),
    );

    _confetti2 = CurvedAnimation(
      parent: _intro,
      curve: const Interval(0.50, 0.66, curve: Curves.linear),
    );

    _heroSettle = CurvedAnimation(
      parent: _intro,
      curve: const Interval(0.62, 0.74, curve: Curves.easeInOutCubic),
    );

    _card1 = CurvedAnimation(
      parent: _intro,
      curve: const Interval(0.72, 0.78, curve: Curves.easeOutCubic),
    );
    _card2 = CurvedAnimation(
      parent: _intro,
      curve: const Interval(0.755, 0.82, curve: Curves.easeOutCubic),
    );
    _card3 = CurvedAnimation(
      parent: _intro,
      curve: const Interval(0.80, 0.86, curve: Curves.easeOutCubic),
    );

    _settingsReveal = CurvedAnimation(
      parent: _intro,
      curve: const Interval(0.86, 0.92, curve: Curves.easeOut),
    );

    _bottomReveal = CurvedAnimation(
      parent: _intro,
      curve: const Interval(0.875, 0.96, curve: Curves.easeOutCubic),
    );

    _tagline = CurvedAnimation(
      parent: _intro,
      curve: const Interval(0.86, 1.00, curve: Curves.easeOut),
    );

    _intro.forward();
  }

  @override
  void dispose() {
    _intro.dispose();
    super.dispose();
  }

  void _replay() {
    _intro
      ..reset()
      ..forward();
  }

  /// Piecewise wobble: from rest, swing CCW to -0.25 rad, through-zero to
  /// +0.18, then settle at the reference's final tilt (~+0.12 rad).
  double _walletAngle(double t) {
    if (t <= 0) return 0;
    if (t >= 1) return 0.12;
    if (t < 0.30) {
      final tt = Curves.easeInOut.transform(t / 0.30);
      return -0.26 * tt;
    } else if (t < 0.55) {
      final tt = Curves.easeInOut.transform((t - 0.30) / 0.25);
      return -0.26 + 0.26 * tt;
    } else if (t < 0.82) {
      final tt = Curves.easeInOut.transform((t - 0.55) / 0.27);
      return 0.18 * tt;
    } else {
      final tt = Curves.easeOut.transform((t - 0.82) / 0.18);
      return 0.18 - 0.06 * tt;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: AnimatedBuilder(
        animation: _intro,
        builder: (context, _) {
          return Stack(
            fit: StackFit.expand,
            children: [
              HalftoneBackground(intensity: _halftoneFade.value),

              // Two confetti layers — different seeds give different particle
              // distributions, so the second burst doesn't look like a replay.
              Positioned.fill(
                child: ConfettiOverlay(
                  animation: _confetti1,
                  seed: 7,
                  particleCount: 40,
                ),
              ),
              Positioned.fill(
                child: ConfettiOverlay(
                  animation: _confetti2,
                  seed: 23,
                  particleCount: 45,
                ),
              ),

              SafeArea(
                child: Stack(
                  children: [
                    _buildTagline(),
                    _buildContent(context),
                    _buildTopBar(),
                    _buildReplayButton(),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  /// Small refresh button that fades in after the intro completes and lets
  /// the user replay the whole animation.
  Widget _buildReplayButton() {
    // Reuse the tagline interval — the button appears at the same time the
    // animation is "done enough" to be worth replaying.
    final t = _tagline.value;
    if (t <= 0) return const SizedBox.shrink();
    return Positioned(
      right: 14,
      bottom: 14,
      child: Opacity(
        opacity: t,
        child: Transform.scale(
          scale: 0.85 + 0.15 * t,
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: _replay,
              borderRadius: BorderRadius.circular(22),
              child: Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: AppColors.cardBackground,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.10),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.4),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                alignment: Alignment.center,
                child: const Icon(
                  Icons.refresh,
                  color: AppColors.textPrimary,
                  size: 22,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Top bar — back button always present, settings gear fades in late.
  // ---------------------------------------------------------------------------
  Widget _buildTopBar() {
    return Positioned(
      top: 6,
      left: 14,
      right: 14,
      child: Row(
        children: [
          _circleButton(
            child: const Icon(
              Icons.arrow_back_ios_new,
              color: AppColors.textPrimary,
              size: 16,
            ),
          ),
          const Spacer(),
          Opacity(
            opacity: _settingsReveal.value,
            child: Transform.scale(
              scale: 0.85 + 0.15 * _settingsReveal.value,
              child: _circleButton(
                child: const Icon(
                  Icons.settings_outlined,
                  color: AppColors.textPrimary,
                  size: 18,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _circleButton({required Widget child}) {
    return Container(
      width: 38,
      height: 38,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.08),
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white.withValues(alpha: 0.10)),
      ),
      alignment: Alignment.center,
      child: child,
    );
  }

  // ---------------------------------------------------------------------------
  // Main content stacked column.
  // ---------------------------------------------------------------------------
  Widget _buildContent(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 56, 18, 24),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final settle = _heroSettle.value;

          // Vertical position of the hero block: starts at vertical centre,
          // ends just below the top bar. Linear-ish interpolation, with an
          // easing curve applied via [_heroSettle].
          final centerY = constraints.maxHeight * 0.36;
          final topY = 4.0;
          final heroTop = ui.lerpDouble(centerY, topY, settle)!;

          return Stack(
            children: [
              // Cards + bottom actions live in normal flow at the bottom 60%
              // of the screen so the hero can "drop" them into view.
              Positioned(
                left: 0,
                right: 0,
                top: constraints.maxHeight * 0.33,
                bottom: 0,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _buildFeatureCards(),
                    SizedBox(height: 8,),
                    _buildBottomActions(),
                    const SizedBox(height: 8),
                  ],
                ),
              ),
              // Hero is absolutely positioned so its vertical slot is
              // independent of card layout — this is the element that
              // moves the most during the intro.
              Positioned(
                top: heroTop,
                left: 0,
                right: 0,
                child: _buildHero(),
              ),
            ],
          );
        },
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Hero: wallet + "blinkit MONEY" branding.
  // ---------------------------------------------------------------------------
  Widget _buildHero() {
    final fadeIn = _walletFadeIn.value;
    final wobble = _walletAngle(_walletWobble.value);
    final settle = _heroSettle.value;

    // While the wallet fades in it starts slightly larger and blurred — this
    // mimics the camera-focus effect visible in the reference.
    final fadeScale = ui.lerpDouble(1.25, 1.0, fadeIn)!;
    final blurSigma = ui.lerpDouble(6.0, 0.0, fadeIn)!;
    final opacity = fadeIn;

    // Hero shrinks 28% as it migrates up.
    final settleScale = ui.lerpDouble(1.0, 0.72, settle)!;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Opacity(
          opacity: opacity,
          child: ImageFiltered(
            imageFilter: ui.ImageFilter.blur(
              sigmaX: blurSigma,
              sigmaY: blurSigma,
              tileMode: TileMode.decal,
            ),
            child: Transform.scale(
              scale: fadeScale * settleScale,
              child: Transform.rotate(
                angle: wobble,
                child: const WalletIcon(size: 130),
              ),
            ),
          ),
        ),
       // SizedBox(height: ui.lerpDouble(8, 6, settle)!),
        _buildBrandingText(settle),
      ],
    );
  }

  Widget _buildBrandingText(double settle) {
    final blinkitT = _brandBlinkit.value;
    final moneyT = _brandMoney.value;
    final brandScale = ui.lerpDouble(1.0, 0.82, settle)!;

    return Transform.scale(
      scale: brandScale,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Opacity(
            opacity: blinkitT,
            child: Transform.translate(
              offset: Offset(0, (1 - blinkitT) * 6),
              child: const Text(
                'blinkit',
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 30,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.3,
                ),
              ),
            ),
          ),
          const SizedBox(height: 2),
          Opacity(
            opacity: moneyT,
            child: Transform.translate(
              offset: Offset(0, (1 - moneyT) * 12),
              child: const Text(
                'MONEY',
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 46,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 3.5,
                  height: 1.0,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Feature cards.
  // ---------------------------------------------------------------------------
  Widget _buildFeatureCards() {
    return Column(
      children: [
        _animatedCard(
          _card1,
          child: const FeatureCard(
            title: 'Single tap payments',
            subtitle: 'Enjoy seamless payments without the wait for OTPs',
            iconBuilder: _iconTap,
          ),
        ),
        const SizedBox(height: 10),
        _animatedCard(
          _card2,
          child: const FeatureCard(
            title: 'Zero failures',
            subtitle: 'Zero payment failures ensure you never miss an order',
            iconBuilder: _iconSignal,
          ),
        ),
        const SizedBox(height: 10),
        _animatedCard(
          _card3,
          child: const FeatureCard(
            title: 'Real-time refunds',
            subtitle:
                'No need to wait for refunds. Blinkit Money refunds are instant!',
            iconBuilder: _iconRefund,
          ),
        ),
      ],
    );
  }

  Widget _animatedCard(Animation<double> anim, {required Widget child}) {
    final t = anim.value;
    return Opacity(
      opacity: t,
      child: Transform.translate(
        offset: Offset(0, (1 - t) * 32),
        child: child,
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // "Add Money" + "Claim Gift Card".
  // ---------------------------------------------------------------------------
  Widget _buildBottomActions() {
    final t = _bottomReveal.value;
    return Opacity(
      opacity: t,
      child: Transform.translate(
        offset: Offset(0, (1 - t) * 40),
        child: Column(
          children: [
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                onPressed: () {},
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryGreen,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: const Text(
                  'Add Money',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: AppColors.cardBackground,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: AppColors.cardIconBackground,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    alignment: Alignment.center,
                    child: const Icon(
                      Icons.card_giftcard,
                      size: 20,
                      color: AppColors.walletGold,
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Claim Gift Card',
                          style: TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        SizedBox(height: 2),
                        Text(
                          'Enter gift card details to claim your gift card',
                          style: TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 11.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(
                    Icons.chevron_right,
                    color: AppColors.textSecondary,
                    size: 20,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Tagline as a faint background watermark at the very bottom — visible
  // under/around the bottom actions so it reads as a closing flourish.
  // ---------------------------------------------------------------------------
  Widget _buildTagline() {
    final t = _tagline.value;
    if (t <= 0) return const SizedBox.shrink();
    return Positioned(
      left: 0,
      right: 0,
      bottom: 12,
      child: IgnorePointer(
        child: Opacity(
          opacity: t * 0.38,
          child: Transform.translate(
            offset: Offset(0, (1 - t) * 28),
            child: const Text(
              'Enjoy seamless\none tap payments',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 28,
                fontWeight: FontWeight.w900,
                letterSpacing: 0.2,
                height: 1.15,
              ),
            ),
          ),
        ),
      ),
    );
  }

  static Widget _iconTap(BuildContext context) =>
      const PhoneTapIcon(variant: PhoneIconVariant.tap);
  static Widget _iconSignal(BuildContext context) =>
      const PhoneTapIcon(variant: PhoneIconVariant.signal);
  static Widget _iconRefund(BuildContext context) =>
      const PhoneTapIcon(variant: PhoneIconVariant.refund);
}
