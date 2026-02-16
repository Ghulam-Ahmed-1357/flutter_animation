import 'dart:math';
import 'package:flutter/material.dart';

class AnimatedLogo extends StatefulWidget {
  const AnimatedLogo({super.key});

  @override
  State<AnimatedLogo> createState() => _AnimatedLogoState();
}

class _AnimatedLogoState extends State<AnimatedLogo> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: SafeArea(
        child: Stack(
          children: [
            Center(child: MyWidget()),
            Center(child: ThreeDotsWidget()),
          ],
        ),
      ),
    );
  }
}

class MyWidget extends StatefulWidget {
  const MyWidget({super.key});

  @override
  State<MyWidget> createState() => _MyWidgetState();
}

class _MyWidgetState extends State<MyWidget> with TickerProviderStateMixin {
  late AnimationController _rotationController;
  late AnimationController _paddingController;
  late Animation<double> _paddingAnimation;

  @override
  void initState() {
    super.initState();
    _rotationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();

    _paddingController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);

    _paddingAnimation = Tween<double>(begin: 20, end: 100).animate(
      CurvedAnimation(parent: _paddingController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _rotationController.dispose();
    _paddingController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([_rotationController, _paddingAnimation]),
      builder: (context, child) {
        // print(_paddingAnimation.value);
        double showFactor =
            (_paddingAnimation.value >= 20.0 && _paddingAnimation.value <= 21.0)
            ? 1.0
            : 0.0;
        // ((_paddingAnimation.value - 20) / 80).clamp(
        //   0.0,
        //   1.0,
        // );
        // if (showFactor == 0.0) {
        //   print('showFactor $showFactor');
        // }
        return Container(
          width: 200,
          height: 200,
          padding: EdgeInsets.all(_paddingAnimation.value),
          child: Opacity(
            opacity: showFactor,
            child: Transform.rotate(
              angle: _rotationController.value * 2 * pi,
              child: CustomPaint(
                size: Size(200, 200),
                painter: TrianglePainter(
                  color: const Color.fromARGB(255, 0, 27, 88),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class TrianglePainter extends CustomPainter {
  final Color color;

  TrianglePainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      // ..maskFilter = MaskFilter.blur(BlurStyle.normal, 5)
      ..strokeWidth = 4.0;
    final path = Path();

    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.shortestSide / 2;

    for (int i = 0; i < 3; i++) {
      final angle = (2 * pi / 3) * i - pi / 2;
      final x = center.dx + radius * cos(angle);
      final y = center.dy + radius * sin(angle);
      if (i == 0)
        path.moveTo(x, y);
      else
        path.lineTo(x, y);
    }

    path.close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(TrianglePainter oldDelegate) => false;
}

class ThreeDotsWidget extends StatefulWidget {
  const ThreeDotsWidget({super.key});

  @override
  State<ThreeDotsWidget> createState() => _ThreeDotsWidgetState();
}

class _ThreeDotsWidgetState extends State<ThreeDotsWidget>
    with TickerProviderStateMixin {
  late AnimationController _rotationController;
  late AnimationController _paddingController;
  late Animation<double> _paddingAnimation;

  @override
  void initState() {
    super.initState();

    _rotationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();

    _paddingController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);

    _paddingAnimation = Tween<double>(begin: 20, end: 100).animate(
      CurvedAnimation(parent: _paddingController, curve: Curves.easeInOut),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([_rotationController, _paddingAnimation]),
      builder: (context, child) {
        const double size = 200;
        final double radius = (size / 2) - _paddingAnimation.value;
        final Offset center = Offset(size / 2, size / 2);

        // Triangle corners - same math as TrianglePainter
        final List<Offset> vertices = List.generate(3, (i) {
          final double angle = (2 * pi / 3) * i - pi / 2;
          return Offset(
            center.dx + radius * cos(angle),
            center.dy + radius * sin(angle),
          );
        });

        return SizedBox(
          width: size,
          height: size,
          child: Transform.rotate(
            angle: _rotationController.value * 2 * pi,
            child: Stack(
              clipBehavior: Clip.hardEdge,
              children: [
                // Blue dot (top corner)
                Positioned(
                  left: vertices[0].dx - 20,
                  top: vertices[0].dy - 20,
                  child: _dot(Colors.blue),
                ),
                // Red dot (bottom-left corner)
                Positioned(
                  left: vertices[1].dx - 20,
                  top: vertices[1].dy - 20,
                  child: _dot(Colors.red),
                ),
                // Orange dot (bottom-right corner)
                Positioned(
                  left: vertices[2].dx - 20,
                  top: vertices[2].dy - 20,
                  child: _dot(Colors.orange),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _dot(Color color) {
    // opacity: (_paddingAnimation.value < 90) ? 1 : (1 - ((_paddingAnimation.value - 90) / 10).clamp(0, 1)),
    // print((1 - ((_paddingAnimation.value - 90) / 10).clamp(0, 1)));
    return Opacity(
      opacity: (1 - ((_paddingAnimation.value - 90) / 10).clamp(0, 1)),
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(0.3),
              blurRadius: 6,
              offset: const Offset(0, 3),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _rotationController.dispose();
    _paddingController.dispose();
    super.dispose();
  }
}
