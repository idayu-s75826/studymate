
import 'dart:async';
import 'package:flutter/material.dart';

import '../widgets/studymate_logo.dart';
import 'welcome_screen.dart';

class SplashScreen extends StatefulWidget {
  final Future<void> initializationFuture;

  const SplashScreen({
    super.key,
    required this.initializationFuture,
  });

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  late Animation<double> _logoScale;
  late Animation<double> _logoFade;
  late Animation<double> _logoRotation;
  late Animation<double> _titleFade;
  late Animation<Offset> _titleSlide;
  late Animation<double> _taglineFade;

  late Animation<double> _studentFade;
  late Animation<double> _studentScale;
  late Animation<Offset> _studentSlide;

  bool _startupError = false;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 4000),
    );

    // Existing logo animation - unchanged.
    _logoScale = Tween<double>(
      begin: 0.65,
      end: 1.0,
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(
          0.0,
          0.65,
          curve: Curves.easeOutBack,
        ),
      ),
    );

    _logoFade = CurvedAnimation(
      parent: _controller,
      curve: const Interval(
        0.0,
        0.35,
        curve: Curves.easeIn,
      ),
    );

    _logoRotation = Tween<double>(
      begin: -0.08,
      end: 0.0,
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(
          0.0,
          0.7,
          curve: Curves.easeOutCubic,
        ),
      ),
    );

    _titleFade = CurvedAnimation(
      parent: _controller,
      curve: const Interval(
        0.35,
        0.75,
        curve: Curves.easeIn,
      ),
    );

    _titleSlide = Tween<Offset>(
      begin: const Offset(0, 0.5),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(
          0.35,
          0.8,
          curve: Curves.easeOutCubic,
        ),
      ),
    );

    _taglineFade = CurvedAnimation(
      parent: _controller,
      curve: const Interval(
        0.65,
        1.0,
        curve: Curves.easeIn,
      ),
    );

    // Student illustration animation.
    _studentFade = CurvedAnimation(
      parent: _controller,
      curve: const Interval(
        0.45,
        1.0,
        curve: Curves.easeIn,
      ),
    );

    _studentScale = Tween<double>(
      begin: 0.88,
      end: 1.0,
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(
          0.45,
          1.0,
          curve: Curves.easeOutCubic,
        ),
      ),
    );

    _studentSlide = Tween<Offset>(
      begin: const Offset(0, 0.25),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(
          0.45,
          1.0,
          curve: Curves.easeOutCubic,
        ),
      ),
    );

    _controller.forward();

    _startApplication();
  }

  Future<void> _startApplication() async {
    try {
      await Future.wait([
        widget.initializationFuture,
        Future<void>.delayed(
          const Duration(milliseconds: 2600),
        ),
      ]);

      if (!mounted) return;

      Navigator.pushReplacement(
        context,
        PageRouteBuilder(
          transitionDuration: const Duration(milliseconds: 650),
          pageBuilder: (context, animation, secondaryAnimation) {
            return const WelcomeScreen();
          },
          transitionsBuilder:
              (context, animation, secondaryAnimation, child) {
            return FadeTransition(
              opacity: CurvedAnimation(
                parent: animation,
                curve: Curves.easeInOut,
              ),
              child: child,
            );
          },
        ),
      );
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _startupError = true;
      });
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F6FF),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final screenHeight = constraints.maxHeight;

            return Stack(
              alignment: Alignment.center,
              children: [
                if (_startupError)
                  Center(
                    child: _buildErrorMessage(),
                  )
                else ...[
                  // Logo and branding section.
                  Positioned(
                    top: screenHeight * 0.09,
                    left: 0,
                    right: 0,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        AnimatedBuilder(
                          animation: _controller,
                          builder: (context, child) {
                            return Opacity(
                              opacity: _logoFade.value,
                              child: Transform.rotate(
                                angle: _logoRotation.value,
                                child: Transform.scale(
                                  scale: _logoScale.value,
                                  child: child,
                                ),
                              ),
                            );
                          },
                          child: Container(
                            padding: const EdgeInsets.all(22),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.white.withValues(alpha: 0.65),
                              boxShadow: [
                                BoxShadow(
                                  color: const Color(0xFF7656D6)
                                      .withValues(alpha: 0.12),
                                  blurRadius: 28,
                                  spreadRadius: 3,
                                ),
                              ],
                            ),
                            child: const StudyMateLogo(size: 115),
                          ),
                        ),

                        const SizedBox(height: 24),

                        FadeTransition(
                          opacity: _titleFade,
                          child: SlideTransition(
                            position: _titleSlide,
                            child: const Text(
                              'StudyMate',
                              style: TextStyle(
                                fontSize: 34,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 1.2,
                                color: Color(0xFF7656D6),
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(height: 10),

                        FadeTransition(
                          opacity: _taglineFade,
                          child: const Text(
                            'Your academic journey, organised.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 13,
                              color: Color(0xFF77718C),
                              letterSpacing: 0.5,
                            ),
                          ),
                        ),

                        const SizedBox(height: 28),

                        SizedBox(
                          width: 75,
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: const LinearProgressIndicator(
                              minHeight: 3,
                              backgroundColor: Color(0xFFDCD5F2),
                              color: Color(0xFF7656D6),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Student illustration at the bottom.
                  Positioned(
                    bottom: 20,
                    left: 0,
                    right: 0,
                    height: screenHeight * 0.39,
                    child: FadeTransition(
                      opacity: _studentFade,
                      child: SlideTransition(
                        position: _studentSlide,
                        child: ScaleTransition(
                          scale: _studentScale,
                          child: Image.asset(
                            'assets/images/studymate_splash_screen.png',
                            fit: BoxFit.contain,
                            alignment: Alignment.bottomCenter,
                          ),
                        ),
                      ),
                    ),
                  ),

                  const Positioned(
                    bottom: 12,
                    left: 0,
                    right: 0,
                    child: Center(
                      child: Text(
                        'LEARN • ORGANISE • ACHIEVE',
                        style: TextStyle(
                          fontSize: 9,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 1.8,
                          color: Color(0xFF9991B4),
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildErrorMessage() {
    return const Padding(
      padding: EdgeInsets.all(30),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.cloud_off_rounded,
            size: 55,
            color: Color(0xFF7656D6),
          ),
          SizedBox(height: 20),
          Text(
            'Unable to start StudyMate',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Color(0xFF292342),
            ),
          ),
          SizedBox(height: 10),
          Text(
            'Please check your connection and restart the application.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13,
              color: Colors.grey,
            ),
          ),
        ],
      ),
    );
  }
}
