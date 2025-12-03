import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';

class LedControlPage extends StatefulWidget {
  final Function(bool) onToggleTheme;
  final bool isDarkMode;

  const LedControlPage({
    super.key,
    required this.onToggleTheme,
    required this.isDarkMode,
  });

  @override
  State<LedControlPage> createState() => _LedControlPageState();
}

class _LedControlPageState extends State<LedControlPage>
    with SingleTickerProviderStateMixin {
  bool isOn = false;
  late bool isDark;

  late AnimationController _controller;
  late Animation<double> _glowAnimation;

  final DatabaseReference ledRef = FirebaseDatabase.instance.ref().child(
    'LED_CONTROL/state',
  );

  @override
  void initState() {
    super.initState();
    isDark = widget.isDarkMode;

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);

    _glowAnimation = Tween<double>(
      begin: 0.8,
      end: 1.2,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));

    ledRef.onValue.listen((event) {
      final val = event.snapshot.value;
      bool newIsOn = val == true || val == 'true';
      if (mounted) {
        setState(() {
          isOn = newIsOn;
          isDark = isOn;
          if (isOn) {
            _controller.repeat(reverse: true);
          } else {
            _controller.stop();
          }
          widget.onToggleTheme(isDark);
        });
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void turnLedOn() async {
    try {
      await ledRef.set(true);
    } catch (e) {
      debugPrint("Erreur lors de la mise ON: $e");
    }
  }

  void turnLedOff() async {
    try {
      await ledRef.set(false);
    } catch (e) {
      debugPrint("Erreur lors de la mise OFF: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: isOn
          ? const Color(0xFFFFF3E0)
          : const Color(0xFF121212), 
      appBar: AppBar(
        title: const Text(
          'LED CONTROL',
          style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1.2),
        ),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        foregroundColor: isOn ? Colors.black : Colors.white,
        elevation: 0,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            
            AnimatedBuilder(
              animation: _controller,
              builder: (context, child) {
                return Transform.scale(
                  scale: isOn ? _glowAnimation.value : 1,
                  child: Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: isOn
                            ? [
                                Colors.amberAccent.withValues(alpha: 0.9),
                                Colors.orange.withValues(alpha: 0.6),
                              ]
                            : [Colors.grey.shade800, Colors.grey.shade600],
                      ),
                      boxShadow: isOn
                          ? [
                              BoxShadow(
                                color: Colors.amber.withValues(alpha: 0.6),
                                blurRadius: 60 * _glowAnimation.value,
                                spreadRadius: 20 * _glowAnimation.value,
                              ),
                            ]
                          : [],
                    ),
                    height: 200,
                    width: 200,
                    child: Icon(
                      Icons.lightbulb,
                      size: 100,
                      color: isOn ? Colors.white : Colors.grey.shade400,
                    ),
                  ),
                );
              },
            ),

            const SizedBox(height: 50),

            
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 500),
              transitionBuilder: (child, anim) =>
                  ScaleTransition(scale: anim, child: child),
              child: Text(
                isOn ? "LED is ON 💡" : "LED is OFF ⚫",
                key: ValueKey<bool>(isOn),
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: isOn ? Colors.orangeAccent : Colors.redAccent,
                  shadows: isOn
                      ? [
                          Shadow(
                            color: Colors.orangeAccent.withValues(alpha: 0.5),
                            blurRadius: 12,
                          ),
                        ]
                      : [],
                ),
              ),
            ),

            const SizedBox(height: 60),

            
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _modernButton(
                  label: "Turn ON",
                  icon: Icons.flash_on,
                  color1: Colors.orangeAccent,
                  color2: Colors.amber,
                  onTap: turnLedOn,
                ),
                const SizedBox(width: 25),
                _modernButton(
                  label: "Turn OFF",
                  icon: Icons.flash_off,
                  color1: Colors.redAccent,
                  color2: Colors.deepOrange,
                  onTap: turnLedOff,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _modernButton({
    required String label,
    required IconData icon,
    required Color color1,
    required Color color2,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 400),
        padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [color1, color2],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: color2.withValues(alpha: 0.4),
              blurRadius: 20,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Row(
          children: [
            Icon(icon, color: Colors.white, size: 24),
            const SizedBox(width: 10),
            Text(
              label,
              style: const TextStyle(
                fontSize: 18,
                color: Colors.white,
                fontWeight: FontWeight.bold,
                letterSpacing: 0.8,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
