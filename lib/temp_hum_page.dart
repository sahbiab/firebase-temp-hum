import 'dart:math';
import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';

class TempHumPage extends StatefulWidget {
  const TempHumPage({super.key});

  @override
  State<TempHumPage> createState() => _TempHumPageState();
}

class _TempHumPageState extends State<TempHumPage>
    with SingleTickerProviderStateMixin {
  double? temperature;
  double? humidity;

  final databaseRef = FirebaseDatabase.instance.ref();
  late final DatabaseReference tempRef;
  late final DatabaseReference humRef;

  late AnimationController _rainController;
  late Animation<double> _sunRotation;

  @override
  void initState() {
    super.initState();

    tempRef = databaseRef.child('SENSOR_DATA/temperature');
    humRef = databaseRef.child('SENSOR_DATA/humidity');

    tempRef.onValue.listen((event) {
      final val = event.snapshot.value;
      setState(() {
        temperature = val != null ? double.tryParse(val.toString()) : null;
      });
    });

    humRef.onValue.listen((event) {
      final val = event.snapshot.value;
      setState(() {
        humidity = val != null ? double.tryParse(val.toString()) : null;
      });
    });

    _rainController =
        AnimationController(vsync: this, duration: const Duration(seconds: 2))
          ..repeat();
    _sunRotation =
        Tween<double>(begin: 0, end: 2 * pi).animate(_rainController);
  }

  @override
  void dispose() {
    _rainController.dispose();
    super.dispose();
  }

  Map<String, dynamic> getWeatherCondition(double? temp, double? hum) {
    if (temp == null || hum == null) {
      return {
        'type': 'none',
        'icon': Icons.help_outline,
        'color': Colors.grey,
        'title': 'Données manquantes',
        'desc': 'Aucune lecture détectée.',
        'dew': null,
      };
    }

    const double a = 17.27;
    const double b = 237.7;
    final double rh = hum.clamp(0.1, 100.0);
    final double alpha = (a * temp) / (b + temp) + log(rh / 100.0);
    final double dewPoint = (b * alpha) / (a - alpha);
    final double diff = temp - dewPoint;

    if (hum >= 85 && diff <= 2.0) {
      return {
        'type': 'rain_heavy',
        'icon': Icons.grain,
        'color': Colors.indigo,
        'title': 'Pluie forte probable',
        'desc': 'Air presque saturé (ΔT≈${diff.toStringAsFixed(1)}°C).',
        'dew': dewPoint,
      };
    } else if (hum >= 75 && diff <= 4.0) {
      return {
        'type': 'rain',
        'icon': Icons.water_drop,
        'color': Colors.blue.shade700,
        'title': 'Pluie probable',
        'desc': 'Humidité élevée et point de rosée proche.',
        'dew': dewPoint,
      };
    } else if (hum >= 65 && temp >= 26) {
      return {
        'type': 'thunder',
        'icon': Icons.thunderstorm,
        'color': Colors.deepPurple,
        'title': 'Risque d\'orage',
        'desc': 'Air chaud et humide → instabilité.',
        'dew': dewPoint,
      };
    } else if (hum < 40 && temp >= 28) {
      return {
        'type': 'sunny_hot',
        'icon': Icons.wb_sunny,
        'color': Colors.orangeAccent,
        'title': 'Très ensoleillé',
        'desc': 'Temps chaud et sec.',
        'dew': dewPoint,
      };
    } else if (hum < 50) {
      return {
        'type': 'clear',
        'icon': Icons.wb_sunny,
        'color': Colors.amber,
        'title': 'Dégagé',
        'desc': 'Air sec et agréable.',
        'dew': dewPoint,
      };
    } else {
      return {
        'type': 'cloudy',
        'icon': Icons.cloud,
        'color': Colors.blueGrey,
        'title': 'Partiellement nuageux',
        'desc': 'Conditions modérées.',
        'dew': dewPoint,
      };
    }
  }

  @override
  Widget build(BuildContext context) {
    final condition = getWeatherCondition(temperature, humidity);

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text(
          'Température & Humidité',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.transparent,
        centerTitle: true,
        elevation: 0,
      ),
      body: Stack(
        children: [
          if (condition['type'].toString().contains('rain'))
            const _RainAnimation()
          else if (condition['type'] == 'sunny_hot' ||
              condition['type'] == 'clear')
            AnimatedBuilder(
              animation: _sunRotation,
              builder: (context, child) => Center(
                child: Transform.rotate(
                  angle: _sunRotation.value,
                  child: Icon(Icons.wb_sunny,
                      size: 200, color: Colors.yellow.withValues(alpha: 0.8)),
                ),
              ),
            )
          else
            Container(
              color: Colors.blueGrey.withValues(alpha: 0.1),
            ),

          Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 80),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      Expanded(
                        child: _buildDataCard(
                          icon: Icons.thermostat,
                          color: Colors.orangeAccent,
                          label: 'Température',
                          value: temperature != null
                              ? '${temperature!.toStringAsFixed(1)} °C'
                              : '--',
                        ),
                      ),
                      const SizedBox(width: 20),
                      Expanded(
                        child: _buildDataCard(
                          icon: Icons.water_drop,
                          color: Colors.blueAccent,
                          label: 'Humidité',
                          value: humidity != null
                              ? '${humidity!.toStringAsFixed(1)} %'
                              : '--',
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 30),

                  _buildConditionCard(condition),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDataCard({
    required IconData icon,
    required Color color,
    required String label,
    required String value,
  }) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 500),
      curve: Curves.easeInOut,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.85),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
              color: color.withValues(alpha: 0.4),
              blurRadius: 12,
              offset: const Offset(0, 4))
        ],
      ),
      padding: const EdgeInsets.symmetric(vertical: 25, horizontal: 10),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 60, color: color),
          const SizedBox(height: 10),
          Text(label,
              style:
                  const TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
          const SizedBox(height: 6),
          Text(value,
              style: TextStyle(
                  fontSize: 28, fontWeight: FontWeight.bold, color: color)),
        ],
      ),
    );
  }

  Widget _buildConditionCard(Map<String, dynamic> condition) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 600),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.85),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: condition['color'].withValues(alpha: 0.3),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Icon(condition['icon'], color: condition['color'], size: 60),
          const SizedBox(height: 10),
          Text(condition['title'],
              style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: condition['color'])),
          const SizedBox(height: 8),
          Text(
            condition['desc'],
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 16, color: Colors.black87),
          ),
          if (condition['dew'] != null) ...[
            const SizedBox(height: 8),
            Text(
              'Point de rosée : ${condition['dew'].toStringAsFixed(1)} °C',
              style: const TextStyle(color: Colors.black54, fontSize: 15),
            ),
          ],
        ],
      ),
    );
  }
}

class _RainAnimation extends StatefulWidget {
  const _RainAnimation();

  @override
  State<_RainAnimation> createState() => _RainAnimationState();
}

class _RainAnimationState extends State<_RainAnimation>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  final Random _random = Random();

  @override
  void initState() {
    super.initState();
    _controller =
        AnimationController(vsync: this, duration: const Duration(seconds: 1))
          ..repeat();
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
      builder: (context, _) {
        return CustomPaint(
          painter: _RainPainter(_random, _controller.value),
          child: Container(color: Colors.blueGrey.withValues(alpha: 0.15)),
        );
      },
    );
  }
}

class _RainPainter extends CustomPainter {
  final Random random;
  final double progress;

  _RainPainter(this.random, this.progress);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.blueAccent.withValues(alpha: 0.6)
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;

    for (int i = 0; i < 120; i++) {
      final x = random.nextDouble() * size.width;
      final length = 10 + random.nextDouble() * 10;
      final startY =
          (random.nextDouble() * size.height + progress * size.height) %
              size.height;
      canvas.drawLine(Offset(x, startY), Offset(x, startY + length), paint);
    }
  }

  @override
  bool shouldRepaint(covariant _RainPainter oldDelegate) => true;
}
