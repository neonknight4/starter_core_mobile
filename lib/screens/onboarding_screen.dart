import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../services/auth_service.dart';

class OnboardingScreen extends StatefulWidget {
  final void Function(BuildContext) onDone;
  const OnboardingScreen({super.key, required this.onDone});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  int _step = 0;

  static const _slides = [
    _Slide(
      title: 'Dobrodošao u\nstarter core',
      desc: 'Brza, čista osnova za rad. Sve što ti treba na jednom mestu.',
      type: _IlloType.logo,
    ),
    _Slide(
      title: 'Sve pod\nkontrolom',
      desc: 'Upravljaj korisnicima, podešavanjima i pristupom — jednostavno i brzo.',
      type: _IlloType.list,
    ),
    _Slide(
      title: 'Spreman\nza polazak',
      desc: 'Napravi nalog ili se prijavi i počni odmah.',
      type: _IlloType.check,
    ),
  ];

  Future<void> _skip() async {
    await AuthService.instance.completeOnboarding();
    if (!mounted) return;
    widget.onDone(context);
  }

  Future<void> _next() async {
    if (_step < _slides.length - 1) {
      setState(() => _step++);
    } else {
      await AuthService.instance.completeOnboarding();
      if (!mounted) return;
      widget.onDone(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final slide = _slides[_step];

    return Scaffold(
      backgroundColor: AppColors.adminBg0,
      body: SafeArea(
        child: Stack(children: [
          Column(children: [
            // Skip
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: _skip,
                child: Text(
                  'Preskoči',
                  style: TextStyle(fontSize: 13, color: AppColors.adminTextTertiary),
                ),
              ),
            ),

            // Illustration
            Expanded(
              child: Center(
                child: Container(
                  width: 220, height: 220,
                  decoration: BoxDecoration(
                    color: AppColors.adminBg1,
                    border: Border.all(color: AppColors.adminBorderSubtle),
                    borderRadius: BorderRadius.circular(32),
                  ),
                  child: Stack(children: [
                    Positioned.fill(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(32),
                          gradient: RadialGradient(
                            colors: [AppColors.adminAccentSoft, Colors.transparent],
                          ),
                        ),
                      ),
                    ),
                    Center(child: _Illustration(type: slide.type)),
                  ]),
                ),
              ),
            ),

            // Text
            Padding(
              padding: const EdgeInsets.fromLTRB(32, 20, 32, 0),
              child: Column(children: [
                Text(
                  slide.title,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 28, fontWeight: FontWeight.w500,
                    letterSpacing: -0.56, height: 1.15,
                    color: AppColors.adminTextPrimary,
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  slide.desc,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 14, color: AppColors.adminTextSecondary,
                    height: 1.55,
                  ),
                ),
              ]),
            ),

            // Dots
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 24),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(_slides.length, (i) {
                  final active = i == _step;
                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    margin: const EdgeInsets.symmetric(horizontal: 3),
                    width: active ? 22 : 6,
                    height: 6,
                    decoration: BoxDecoration(
                      color: active ? AppColors.adminAccent : AppColors.adminBg4,
                      borderRadius: BorderRadius.circular(999),
                    ),
                  );
                }),
              ),
            ),

            // CTA
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 40),
              child: SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: _next,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.adminTextPrimary,
                    foregroundColor: AppColors.adminBg0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        _step == _slides.length - 1 ? 'Započni' : 'Dalje',
                        style: const TextStyle(
                          fontSize: 15, fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Icon(Icons.arrow_forward, size: 16),
                    ],
                  ),
                ),
              ),
            ),
          ]),
        ]),
      ),
    );
  }
}

enum _IlloType { logo, list, check }

class _Slide {
  final String title, desc;
  final _IlloType type;
  const _Slide({required this.title, required this.desc, required this.type});
}

class _Illustration extends StatelessWidget {
  final _IlloType type;
  const _Illustration({required this.type});

  @override
  Widget build(BuildContext context) {
    switch (type) {
      case _IlloType.logo:
        return _LogoIllo();
      case _IlloType.list:
        return _ListIllo();
      case _IlloType.check:
        return _CheckIllo();
    }
  }
}

class _LogoIllo extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 160, height: 160,
      child: Stack(children: [
        Positioned(
          left: 28, top: 28,
          child: Container(
            width: 80, height: 80,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(11),
              border: Border.all(
                color: AppColors.adminTextSecondary.withValues(alpha:0.5),
                width: 1.5,
              ),
            ),
          ),
        ),
        Positioned(
          left: 52, top: 52,
          child: Container(
            width: 80, height: 80,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(11),
              color: AppColors.adminAccent,
            ),
          ),
        ),
      ]),
    );
  }
}

class _ListIllo extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final widths = [1.0, 0.7, 0.85, 0.55];
    final colors = [
      AppColors.adminBg3,
      AppColors.adminBg3,
      AppColors.adminBg3,
      AppColors.adminAccent,
    ];
    return SizedBox(
      width: 160, height: 160,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: List.generate(4, (i) => Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Container(
              width: 140 * widths[i],
              height: 20,
              decoration: BoxDecoration(
                color: colors[i],
                borderRadius: BorderRadius.circular(5),
              ),
            ),
          ),
        )),
      ),
    );
  }
}

class _CheckIllo extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 160, height: 160,
      child: CustomPaint(painter: _CheckPainter()),
    );
  }
}

class _CheckPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;
    final r = size.width * 0.43;

    final borderPaint = Paint()
      ..color = AppColors.adminBorderStrong
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;

    final accentPaint = Paint()
      ..color = AppColors.adminAccent
      ..strokeWidth = 3.0
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final checkPaint = Paint()
      ..color = AppColors.adminAccent
      ..strokeWidth = 3.0
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    canvas.drawCircle(Offset(cx, cy), r, borderPaint);

    final sweepAngle = 2 * 3.14159 * 0.89;
    canvas.drawArc(
      Rect.fromCircle(center: Offset(cx, cy), radius: r),
      -3.14159 / 2,
      sweepAngle,
      false,
      accentPaint,
    );

    final path = Path()
      ..moveTo(cx - r * 0.42, cy)
      ..lineTo(cx - r * 0.12, cy + r * 0.35)
      ..lineTo(cx + r * 0.45, cy - r * 0.32);
    canvas.drawPath(path, checkPaint);
  }

  @override
  bool shouldRepaint(_) => false;
}
