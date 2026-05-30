import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../auth/auth_provider.dart';
import '../auth/login_screen.dart';
import '../dashboard/dashboard_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  // Controllers
  late final AnimationController _pulseCtrl;
  late final AnimationController _fadeCtrl;
  late final AnimationController _scaleCtrl;
  late final AnimationController _slideCtrl;
  late final AnimationController _progressCtrl;
  late final AnimationController _particleCtrl;

  // Animations
  late final Animation<double> _pulseAnim;
  late final Animation<double> _fadeAnim;
  late final Animation<double> _scaleAnim;
  late final Animation<Offset> _taglineSlide;
  late final Animation<double> _taglineFade;
  late final Animation<double> _progressAnim;
  late final Animation<double> _particleAnim;

  String _statusText = 'Initializing neural networks...';
  int _statusIndex = 0;

  final List<String> _statusMessages = [
    'Initializing neural networks...',
    'Loading ResNet18 model...',
    'Calibrating MLP weights...',
    'Preparing SHAP explainer...',
    'System ready.',
  ];

  @override
  void initState() {
    super.initState();
    _setupAnimations();
    _startSequence();
  }

  void _setupAnimations() {
    // Pulse for ring glow
    _pulseCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 2000))
      ..repeat(reverse: true);
    _pulseAnim = Tween<double>(begin: 0.85, end: 1.0).animate(
        CurvedAnimation(parent: _pulseCtrl, curve: Curves.easeInOut));

    // Fade for whole content
    _fadeCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 800));
    _fadeAnim = CurvedAnimation(parent: _fadeCtrl, curve: Curves.easeOut);

    // Scale for logo
    _scaleCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 900));
    _scaleAnim = Tween<double>(begin: 0.6, end: 1.0).animate(
        CurvedAnimation(parent: _scaleCtrl, curve: Curves.elasticOut));

    // Slide + fade for tagline
    _slideCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 700));
    _taglineSlide = Tween<Offset>(
            begin: const Offset(0, 0.5), end: Offset.zero)
        .animate(CurvedAnimation(parent: _slideCtrl, curve: Curves.easeOut));
    _taglineFade = CurvedAnimation(parent: _slideCtrl, curve: Curves.easeOut);

    // Progress bar
    _progressCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 3000));
    _progressAnim = Tween<double>(begin: 0.0, end: 1.0).animate(
        CurvedAnimation(parent: _progressCtrl, curve: Curves.easeInOut));

    // Particle rotation
    _particleCtrl = AnimationController(
        vsync: this, duration: const Duration(seconds: 20))
      ..repeat();
    _particleAnim =
        Tween<double>(begin: 0, end: 2 * math.pi).animate(_particleCtrl);
  }

  void _startSequence() async {
    // Start background + fade
    _fadeCtrl.forward();
    await Future.delayed(const Duration(milliseconds: 200));
    _scaleCtrl.forward();
    await Future.delayed(const Duration(milliseconds: 400));
    _slideCtrl.forward();
    await Future.delayed(const Duration(milliseconds: 500));
    _progressCtrl.forward();

    // Cycle status messages
    for (int i = 0; i < _statusMessages.length; i++) {
      await Future.delayed(const Duration(milliseconds: 550));
      if (mounted) {
        setState(() {
          _statusIndex = i;
          _statusText = _statusMessages[i];
        });
      }
    }

    // Navigate
    await Future.delayed(const Duration(milliseconds: 600));
    if (mounted) _navigate();
  }

  void _navigate() {
    final auth = context.read<AuthProvider>();
    final screen = auth.isLoggedIn ? const DashboardScreen() : const LoginScreen();
    Navigator.pushReplacement(
      context,
      PageRouteBuilder(
        pageBuilder: (_, animation, __) => screen,
        transitionsBuilder: (_, animation, __, child) {
          return FadeTransition(
            opacity: animation,
            child: SlideTransition(
              position: Tween<Offset>(
                      begin: const Offset(0, 0.04), end: Offset.zero)
                  .animate(
                      CurvedAnimation(parent: animation, curve: Curves.easeOut)),
              child: child,
            ),
          );
        },
        transitionDuration: const Duration(milliseconds: 600),
      ),
    );
  }

  @override
  void dispose() {
    _pulseCtrl.dispose();
    _fadeCtrl.dispose();
    _scaleCtrl.dispose();
    _slideCtrl.dispose();
    _progressCtrl.dispose();
    _particleCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: ClaraColors.bgDeep,
      body: Stack(
        children: [
          // ── Animated particle background ──
          AnimatedBuilder(
            animation: _particleAnim,
            builder: (_, __) => CustomPaint(
              size: size,
              painter: _ParticlePainter(_particleAnim.value),
            ),
          ),

          // ── Radial glow behind logo ──
          Positioned(
            top: size.height * 0.25,
            left: size.width / 2 - 120,
            child: AnimatedBuilder(
              animation: _pulseAnim,
              builder: (_, __) => Container(
                width: 240,
                height: 240,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      ClaraColors.teal.withOpacity(0.12 * _pulseAnim.value),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
          ),

          // ── Main content ──
          FadeTransition(
            opacity: _fadeAnim,
            child: Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 40),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Spacer(flex: 2),

                    // Logo with animated rings
                    ScaleTransition(
                      scale: _scaleAnim,
                      child: AnimatedBuilder(
                        animation: _pulseAnim,
                        builder: (_, __) => Stack(
                          alignment: Alignment.center,
                          children: [
                            // Outer ring
                            Container(
                              width: 160,
                              height: 160,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: ClaraColors.teal
                                      .withOpacity(0.12 * _pulseAnim.value),
                                  width: 1,
                                ),
                              ),
                            ),
                            // Mid ring
                            Container(
                              width: 128,
                              height: 128,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: ClaraColors.teal
                                      .withOpacity(0.2 * _pulseAnim.value),
                                  width: 1,
                                ),
                              ),
                            ),
                            // Logo container
                            Container(
                              width: 100,
                              height: 100,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                shape: BoxShape.circle,
                                boxShadow: [
                                  BoxShadow(
                                    color: ClaraColors.teal
                                        .withOpacity(0.3 * _pulseAnim.value),
                                    blurRadius: 30,
                                    spreadRadius: 4,
                                  ),
                                ],
                              ),
                              child: ClipOval(
                                child: Padding(
                                  padding: const EdgeInsets.all(8),
                                  child: Image.asset(
                                    'assets/images/logo.png',
                                    fit: BoxFit.contain,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 32),

                    // App name
                    SlideTransition(
                      position: _taglineSlide,
                      child: FadeTransition(
                        opacity: _taglineFade,
                        child: Column(
                          children: [
                            RichText(
                              text: const TextSpan(
                                children: [
                                  TextSpan(
                                    text: 'Clara',
                                    style: TextStyle(
                                      fontSize: 36,
                                      fontWeight: FontWeight.w800,
                                      color: Color(0xFFF0F4FF),
                                      letterSpacing: -0.5,
                                    ),
                                  ),
                                  TextSpan(
                                    text: 'AI',
                                    style: TextStyle(
                                      fontSize: 36,
                                      fontWeight: FontWeight.w800,
                                      color: ClaraColors.teal,
                                      letterSpacing: -0.5,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 8),
                            const Text(
                              'Alzheimer Detection System',
                              style: TextStyle(
                                fontSize: 13,
                                color: ClaraColors.textSecondary,
                                letterSpacing: 2.5,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    const Spacer(flex: 2),

                    // Progress section
                    SlideTransition(
                      position: _taglineSlide,
                      child: FadeTransition(
                        opacity: _taglineFade,
                        child: Column(
                          children: [
                            // Status text
                            AnimatedSwitcher(
                              duration: const Duration(milliseconds: 300),
                              child: Text(
                                _statusText,
                                key: ValueKey(_statusIndex),
                                style: const TextStyle(
                                  fontSize: 11,
                                  color: ClaraColors.teal,
                                  letterSpacing: 0.5,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),

                            // Progress bar
                            AnimatedBuilder(
                              animation: _progressAnim,
                              builder: (_, __) => _ProgressBar(
                                  progress: _progressAnim.value),
                            ),
                            const SizedBox(height: 24),

                            // Version
                            const Text(
                              'v1.0.0 · For Clinical Use Only',
                              style: TextStyle(
                                fontSize: 10,
                                color: ClaraColors.textMuted,
                                letterSpacing: 1.0,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 48),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ProgressBar extends StatelessWidget {
  final double progress;
  const _ProgressBar({required this.progress});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 2,
      width: double.infinity,
      decoration: BoxDecoration(
        color: ClaraColors.bgBorder,
        borderRadius: BorderRadius.circular(2),
      ),
      child: FractionallySizedBox(
        alignment: Alignment.centerLeft,
        widthFactor: progress,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(2),
            gradient: const LinearGradient(
              colors: [ClaraColors.navy, ClaraColors.teal],
            ),
            boxShadow: [
              BoxShadow(
                color: ClaraColors.teal.withOpacity(0.4),
                blurRadius: 6,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ParticlePainter extends CustomPainter {
  final double rotation;
  static final List<_Particle> _particles = List.generate(
    18,
    (i) => _Particle(
      angle: (i / 18) * 2 * math.pi,
      radius: 80 + (i % 4) * 55.0,
      size: 1.5 + (i % 3) * 1.0,
      speed: 0.3 + (i % 3) * 0.2,
    ),
  );

  _ParticlePainter(this.rotation);

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height * 0.42;

    for (final p in _particles) {
      final a = p.angle + rotation * p.speed;
      final x = cx + math.cos(a) * p.radius;
      final y = cy + math.sin(a) * p.radius * 0.5;

      canvas.drawCircle(
        Offset(x, y),
        p.size,
        Paint()
          ..color = ClaraColors.teal.withOpacity(0.15)
          ..style = PaintingStyle.fill,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _ParticlePainter old) =>
      old.rotation != rotation;
}

class _Particle {
  final double angle;
  final double radius;
  final double size;
  final double speed;
  const _Particle(
      {required this.angle,
      required this.radius,
      required this.size,
      required this.speed});
}
