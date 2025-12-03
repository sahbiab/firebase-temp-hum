import 'dart:math';
import 'package:flutter/material.dart';
import 'lampe_page.dart';
import 'temp_hum_page.dart';

class MenuPage extends StatefulWidget {
  const MenuPage({super.key});

  @override
  State<MenuPage> createState() => _MenuPageState();
}

class _MenuPageState extends State<MenuPage>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late List<Particle> _particles;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 15),
    )..repeat();

    _particles = List.generate(25, (_) => Particle());
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _navigateWithAnimation(BuildContext context, Widget page) {
    Navigator.of(context).push(
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 600),
        pageBuilder: (_, __, ___) => page,
        transitionsBuilder: (_, animation, __, child) {
          return FadeTransition(
            opacity: animation,
            child: ScaleTransition(
              scale: Tween<double>(begin: 0.9, end: 1.0).animate(
                CurvedAnimation(parent: animation, curve: Curves.easeOut),
              ),
              child: child,
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // 🌌 Fond animé moderne
          AnimatedBuilder(
            animation: _controller,
            builder: (context, _) {
              return CustomPaint(
                painter: ParticlePainter(
                  particles: _particles,
                  progress: _controller.value,
                ),
                child: Container(color: Colors.black87),
              );
            },
          ),

          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  const SizedBox(height: 20),
                  ShaderMask(
                    shaderCallback: (rect) => const LinearGradient(
                      colors: [Colors.pinkAccent, Colors.purpleAccent],
                    ).createShader(rect),
                    child: const Text(
                      "ESP32 CONTROL CENTER",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.5,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  const SizedBox(height: 40),
                  Expanded(
                    child: ListView(
                      children: [
                        _buildAnimatedCard(
                          context,
                          title: "LED Control",
                          icon: Icons.lightbulb_outline,
                          colors: [Colors.pinkAccent, Colors.orangeAccent],
                          onTap: () => _navigateWithAnimation(
                            context,
                            LedControlPage(
                              onToggleTheme: (_) {},
                              isDarkMode: false,
                            ),
                          ),
                        ),
                        const SizedBox(height: 25),
                        _buildAnimatedCard(
                          context,
                          title: "Temperature & Humidity",
                          icon: Icons.thermostat,
                          colors: [Colors.cyanAccent, Colors.blueAccent],
                          onTap: () => _navigateWithAnimation(
                            context,
                            const TempHumPage(),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Cards animées modernes
  Widget _buildAnimatedCard(
    BuildContext context, {
    required String title,
    required IconData icon,
    required List<Color> colors,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: TweenAnimationBuilder(
        tween: Tween<double>(begin: 0, end: 1),
        duration: const Duration(milliseconds: 800),
        curve: Curves.easeOutBack,
        builder: (context, double value, child) {
          return Transform.scale(scale: value, child: child);
        },
        child: Container(
          height: 160,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            gradient: LinearGradient(
              colors: colors,
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            boxShadow: [
              BoxShadow(
                color: colors.last.withOpacity(0.6),
                blurRadius: 15,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: Colors.white, size: 70),
              const SizedBox(height: 10),
              Text(
                title,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 21,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.2,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// 🌟 Particules modernes et légères
class Particle {
  double x = Random().nextDouble();
  double y = Random().nextDouble();
  double radius = Random().nextDouble() * 2 + 1;
  double speed = Random().nextDouble() * 0.4 + 0.1;
  Color color = [
    Colors.purpleAccent,
    Colors.cyanAccent,
    Colors.pinkAccent,
    Colors.white,
  ][Random().nextInt(4)];
}

class ParticlePainter extends CustomPainter {
  final List<Particle> particles;
  final double progress;

  ParticlePainter({required this.particles, required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint();
    for (var p in particles) {
      final dx = (p.x * size.width + sin(progress * 2 * pi) * 30) % size.width;
      final dy = (p.y * size.height + progress * 120 * p.speed) % size.height;
      paint.color = p.color.withOpacity(0.7);
      canvas.drawCircle(Offset(dx, dy), p.radius, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
