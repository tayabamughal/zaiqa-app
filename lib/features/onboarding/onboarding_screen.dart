import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:video_player/video_player.dart';
import '../../core/constants/app_colors.dart';
import '../../core/routes/app_router.dart';
import '../auth/widgets/auth_widgets.dart'; // AuthBrand + AuthButton (login/signup wale)


const String _kWelcomeBg = 'assets/images/welcome_bg.jpg';


const String _kWelcomeVideo = 'assets/videos/welcome.mp4';


class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  late final VideoPlayerController _controller;
  bool _videoReady = false;

  @override
  void initState() {
    super.initState();
    _controller = VideoPlayerController.asset(
      _kWelcomeVideo,
      videoPlayerOptions: VideoPlayerOptions(mixWithOthers: true),
    );
    _controller.setLooping(true);
    _controller.setVolume(0);
    _controller.initialize().then((_) {
      if (!mounted) return;
      _controller.play();
      setState(() => _videoReady = true);
    }).catchError((_) {

    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        fit: StackFit.expand,
        children: [
          // 1) Fallback photo (video load hone tak)
          Image.asset(
            _kWelcomeBg,
            fit: BoxFit.cover,
            alignment: const Alignment(0, -0.6),
            errorBuilder: (_, __, ___) => const ColoredBox(color: Colors.black),
          ),


          if (_videoReady)
            FittedBox(
              fit: BoxFit.cover,
              alignment: const Alignment(0, -0.6),
              child: SizedBox(
                width: _controller.value.size.width,
                height: _controller.value.size.height,
                child: VideoPlayer(_controller),
              ),
            ).animate().fadeIn(duration: 600.ms),


          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0x33000000),
                  Color(0x00000000),
                  Color(0x99000000),
                  Color(0xE6000000),
                ],
                stops: [0.0, 0.35, 0.65, 1.0],
              ),
            ),
          ),

          // 4) Content
          SafeArea(
            child: Padding(
              // 44 = login/signup ke buttons ka side gap
              padding: const EdgeInsets.fromLTRB(44, 12, 44, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Upar: login/signup wala same brand
                  const Center(child: AuthBrand(size: 40))
                      .animate()
                      .fadeIn(duration: 600.ms),

                  const Spacer(),


                  const Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(text: 'Good food,\n'),
                        TextSpan(
                          text: 'ordered easy.',
                          style: TextStyle(color: Color(0xFFFF8A3D)),
                        ),
                      ],
                    ),
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 24,
                      height: 1.25,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                      shadows: [
                        Shadow(color: Colors.black54, blurRadius: 12),
                      ],
                    ),
                  )
                      .animate()
                      .fadeIn(duration: 500.ms)
                      .slideY(begin: 0.1, curve: Curves.easeOut),

                  const SizedBox(height: 20),


                  AuthButton(
                    label: 'Get Started',
                    onPressed: () => context.go(AppRoutes.signup),
                  ).animate().fadeIn(delay: 150.ms, duration: 500.ms),

                  const SizedBox(height: 14),

                  Center(
                    child: GestureDetector(
                      onTap: () => context.go(AppRoutes.login),
                      child: Text.rich(
                        TextSpan(
                          text: 'Already have an account? ',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.white.withValues(alpha: 0.85),
                          ),
                          children: const [
                            TextSpan(
                              text: 'Login',
                              style: TextStyle(
                                fontWeight: FontWeight.w700,
                                color: AppColors.orange,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ).animate().fadeIn(delay: 250.ms, duration: 500.ms),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}