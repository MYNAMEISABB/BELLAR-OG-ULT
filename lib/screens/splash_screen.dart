import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:bento_board/theme.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  double _sliderValue = 0.0;

  void _onSliderChanged(double value) {
    setState(() => _sliderValue = value);
    if (value >= 0.95) {
      context.go('/login');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            'images/connor-coyne-OgqWLzWRSaI-unsplash.jpg',
            fit: BoxFit.cover,
          ),
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.transparent,
                  Colors.black.withValues(alpha: 0.3),
                  BentoColors.deepCharcoal.withValues(alpha: 0.9),
                  BentoColors.deepCharcoal,
                ],
                stops: const [0.0, 0.5, 0.8, 1.0],
              ),
            ),
          ),
          SafeArea(
            maintainBottomViewPadding: true,
            child: Padding(
              padding: AppSpacing.paddingLg,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Spacer(),
                  Text(
                    'VENHA',
                    style: context.textStyles.displayLarge?.copyWith(
                      fontStyle: FontStyle.italic,
                      letterSpacing: -0.5,
                    ),
                    textAlign: TextAlign.left,
                  ),
                  Text(
                    "BELLAR !!",
                    style: context.textStyles.displayLarge
                        ?.withColor(BentoColors.acidLime),
                    textAlign: TextAlign.left,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    "Joga quando quiseres. Junta a tua equipa. Mostre o teu talento",
                    style: context.textStyles.bodyLarge
                        ?.withColor(BentoColors.textGrey),
                    textAlign: TextAlign.left,
                  ),
                  const SizedBox(height: 48),
                  SlideToStartWidget(
                      value: _sliderValue, onChanged: _onSliderChanged),
                  const SizedBox(height: 32),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class SlideToStartWidget extends StatelessWidget {
  final double value;
  final ValueChanged<double> onChanged;

  const SlideToStartWidget({
    super.key,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 70,
      child: Stack(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(35),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
              child: Container(
                height: 70,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(35),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.2),
                    width: 1,
                  ),
                ),
                child: Center(
                  child: Text(
                    'SLIDE TO START',
                    style: context.textStyles.labelLarge?.withColor(
                      Colors.white.withValues(alpha: 0.6),
                    ),
                  ),
                ),
              ),
            ),
          ),
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              trackHeight: 70,
              thumbShape: const FootballThumbShape(thumbRadius: 30),
              overlayShape: SliderComponentShape.noOverlay,
              activeTrackColor: Colors.transparent,
              inactiveTrackColor: Colors.transparent,
            ),
            child: Slider(
              value: value,
              onChanged: onChanged,
              min: 0,
              max: 1,
            ),
          ),
        ],
      ),
    );
  }
}

class FootballThumbShape extends SliderComponentShape {
  final double thumbRadius;

  const FootballThumbShape({required this.thumbRadius});

  @override
  Size getPreferredSize(bool isEnabled, bool isDiscrete) =>
      Size.fromRadius(thumbRadius);

  @override
  void paint(
    PaintingContext context,
    Offset center, {
    required Animation<double> activationAnimation,
    required Animation<double> enableAnimation,
    required bool isDiscrete,
    required TextPainter labelPainter,
    required RenderBox parentBox,
    required SliderThemeData sliderTheme,
    required TextDirection textDirection,
    required double value,
    required double textScaleFactor,
    required Size sizeWithOverflow,
  }) {
    final canvas = context.canvas;

    canvas.drawCircle(
      center,
      thumbRadius,
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.fill,
    );

    final textSpan = TextSpan(
      text: '⚽',
      style: TextStyle(fontSize: thumbRadius * 1.3),
    );
    final textPainter = TextPainter(
      text: textSpan,
      textDirection: TextDirection.ltr,
    );
    textPainter.layout();
    textPainter.paint(
      canvas,
      Offset(center.dx - textPainter.width / 2,
          center.dy - textPainter.height / 2),
    );
  }
}
