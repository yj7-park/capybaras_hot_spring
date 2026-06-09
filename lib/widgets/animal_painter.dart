import 'dart:math';
import 'package:flutter/material.dart';

class AnimalWidget extends StatefulWidget {
  final String type;
  final double size;
  final bool isSoaking;
  final bool isIdle;

  const AnimalWidget({
    Key? key,
    required this.type,
    this.size = 80.0,
    this.isSoaking = false,
    this.isIdle = true,
  }) : super(key: key);

  @override
  State<AnimalWidget> createState() => _AnimalWidgetState();
}

class _AnimalWidgetState extends State<AnimalWidget> with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);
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
      builder: (context, child) {
        // Subtle breathing/bobbing effect
        final double translation = widget.isIdle ? _controller.value * 4.0 : 0.0;
        final double rotation = widget.isSoaking ? sin(_controller.value * pi * 2) * 0.04 : 0.0;
        final double scale = widget.isSoaking ? 0.95 + (_controller.value * 0.05) : 1.0;

        return Transform.translate(
          offset: Offset(0, translation),
          child: Transform.rotate(
            angle: rotation,
            child: Transform.scale(
              scale: scale,
              child: SizedBox(
                width: widget.size,
                height: widget.size,
                child: CustomPaint(
                  painter: _AnimalPainter(
                    type: widget.type,
                    isSoaking: widget.isSoaking,
                    animationValue: _controller.value,
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _AnimalPainter extends CustomPainter {
  final String type;
  final bool isSoaking;
  final double animationValue;

  _AnimalPainter({
    required this.type,
    required this.isSoaking,
    required this.animationValue,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..isAntiAlias = true;
    final w = size.width;
    final h = size.height;

    // Soft Shadow
    final shadowPaint = Paint()
      ..color = Colors.black.withOpacity(0.12)
      ..style = PaintingStyle.fill;
    canvas.drawOval(Rect.fromLTWH(w * 0.1, h * 0.85, w * 0.8, h * 0.12), shadowPaint);

    switch (type) {
      case 'capybara':
        _paintCapybara(canvas, size, paint);
        break;
      case 'monkey':
        _paintMonkey(canvas, size, paint);
        break;
      case 'duck':
        _paintDuck(canvas, size, paint);
        break;
      case 'bear':
        _paintBear(canvas, size, paint);
        break;
      case 'elephant':
        _paintElephant(canvas, size, paint);
        break;
      default:
        _paintCapybara(canvas, size, paint);
    }

    // Draw towel on head for soaking animals
    if (isSoaking) {
      _paintTowel(canvas, size, paint);
    }
  }

  void _paintCapybara(Canvas canvas, Size size, Paint paint) {
    final w = size.width;
    final h = size.height;

    // Body Color
    paint.color = const Color(0xFFC39B78); // Cozy brown
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.15, h * 0.25, w * 0.7, h * 0.6),
        Radius.circular(w * 0.25),
      ),
      paint,
    );

    // Snout / Nose Area
    paint.color = const Color(0xFF9E7755); // Darker brown
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.45, h * 0.45, w * 0.42, h * 0.35),
        Radius.circular(w * 0.12),
      ),
      paint,
    );

    // Nose (black)
    paint.color = const Color(0xFF423020);
    canvas.drawOval(Rect.fromLTWH(w * 0.72, h * 0.52, w * 0.12, h * 0.08), paint);

    // Eyes (sleepy)
    paint.color = const Color(0xFF2E2012);
    paint.style = PaintingStyle.stroke;
    paint.strokeWidth = 3.0;
    paint.strokeCap = StrokeCap.round;

    final path = Path();
    // Sleeping/relaxed curved line
    path.moveTo(w * 0.35, h * 0.48);
    path.quadraticBezierTo(w * 0.42, h * 0.53, w * 0.49, h * 0.48);
    canvas.drawPath(path, paint);

    // Back eye (partially hidden)
    final path2 = Path();
    path2.moveTo(w * 0.65, h * 0.46);
    path2.quadraticBezierTo(w * 0.7, h * 0.5, w * 0.75, h * 0.46);
    canvas.drawPath(path2, paint);

    // Reset style
    paint.style = PaintingStyle.fill;

    // Rosy Cheeks
    paint.color = const Color(0xFFFF9E9E).withOpacity(0.8);
    canvas.drawOval(Rect.fromLTWH(w * 0.25, h * 0.55, w * 0.14, h * 0.08), paint);
    canvas.drawOval(Rect.fromLTWH(w * 0.58, h * 0.54, w * 0.12, h * 0.08), paint);

    // Ears
    paint.color = const Color(0xFF9E7755);
    canvas.drawOval(Rect.fromLTWH(w * 0.22, h * 0.18, w * 0.12, h * 0.15), paint);
    paint.color = const Color(0xFFC39B78);
    canvas.drawOval(Rect.fromLTWH(w * 0.24, h * 0.21, w * 0.08, h * 0.1), paint);
  }

  void _paintMonkey(Canvas canvas, Size size, Paint paint) {
    final w = size.width;
    final h = size.height;

    // Ears (outer)
    paint.color = const Color(0xFF8D5B3A); // Monkey brown
    canvas.drawOval(Rect.fromLTWH(w * 0.05, h * 0.35, w * 0.22, h * 0.22), paint);
    canvas.drawOval(Rect.fromLTWH(w * 0.73, h * 0.35, w * 0.22, h * 0.22), paint);

    // Ears (inner)
    paint.color = const Color(0xFFFCD3B5); // Peach
    canvas.drawOval(Rect.fromLTWH(w * 0.1, h * 0.39, w * 0.12, h * 0.14), paint);
    canvas.drawOval(Rect.fromLTWH(w * 0.78, h * 0.39, w * 0.12, h * 0.14), paint);

    // Head
    paint.color = const Color(0xFF8D5B3A);
    canvas.drawOval(Rect.fromLTWH(w * 0.18, h * 0.22, w * 0.64, h * 0.62), paint);

    // Face Mask (heart shaped / peach)
    paint.color = const Color(0xFFFCD3B5);
    final facePath = Path();
    facePath.moveTo(w * 0.5, h * 0.4);
    // Left eye bulge
    facePath.quadraticBezierTo(w * 0.35, h * 0.26, w * 0.24, h * 0.42);
    // Left cheek
    facePath.quadraticBezierTo(w * 0.2, h * 0.65, w * 0.5, h * 0.76);
    // Right cheek
    facePath.quadraticBezierTo(w * 0.8, h * 0.65, w * 0.76, h * 0.42);
    // Right eye bulge
    facePath.quadraticBezierTo(w * 0.65, h * 0.26, w * 0.5, h * 0.4);
    canvas.drawPath(facePath, paint);

    // Eyes
    paint.color = const Color(0xFF4A311F);
    canvas.drawOval(Rect.fromLTWH(w * 0.36, h * 0.43, w * 0.07, h * 0.1), paint);
    canvas.drawOval(Rect.fromLTWH(w * 0.57, h * 0.43, w * 0.07, h * 0.1), paint);

    // Cute mouth & Nose
    paint.color = const Color(0xFF4A311F);
    canvas.drawOval(Rect.fromLTWH(w * 0.47, h * 0.52, w * 0.06, h * 0.04), paint);

    // Smiling line
    paint.style = PaintingStyle.stroke;
    paint.strokeWidth = 2.5;
    paint.strokeCap = StrokeCap.round;
    final mouthPath = Path();
    mouthPath.moveTo(w * 0.44, h * 0.6);
    mouthPath.quadraticBezierTo(w * 0.5, h * 0.66, w * 0.56, h * 0.6);
    canvas.drawPath(mouthPath, paint);

    // Rosy Cheeks
    paint.style = PaintingStyle.fill;
    paint.color = const Color(0xFFFF9EA4).withOpacity(0.6);
    canvas.drawOval(Rect.fromLTWH(w * 0.28, h * 0.54, w * 0.08, h * 0.05), paint);
    canvas.drawOval(Rect.fromLTWH(w * 0.64, h * 0.54, w * 0.08, h * 0.05), paint);
  }

  void _paintDuck(Canvas canvas, Size size, Paint paint) {
    final w = size.width;
    final h = size.height;

    // If soaking, draw a striped blue/white inner tube!
    if (isSoaking) {
      paint.color = Colors.lightBlueAccent;
      canvas.drawOval(Rect.fromLTWH(w * 0.05, h * 0.52, w * 0.9, h * 0.35), paint);
      // Stripes
      paint.color = Colors.white;
      canvas.drawOval(Rect.fromLTWH(w * 0.18, h * 0.57, w * 0.64, h * 0.24), paint);
      paint.color = const Color(0xFFFFD54F); // Yellow inner hole
    }

    // Head
    paint.color = const Color(0xFFFFD54F); // Bright yellow
    canvas.drawOval(Rect.fromLTWH(w * 0.22, h * 0.16, w * 0.56, h * 0.54), paint);

    // Wing
    if (!isSoaking) {
      paint.color = const Color(0xFFFFCA28);
      canvas.drawOval(Rect.fromLTWH(w * 0.18, h * 0.42, w * 0.14, h * 0.2), paint);
      canvas.drawOval(Rect.fromLTWH(w * 0.68, h * 0.42, w * 0.14, h * 0.2), paint);
    }

    // Eyes
    paint.color = const Color(0xFF37474F);
    canvas.drawOval(Rect.fromLTWH(w * 0.37, h * 0.34, w * 0.07, h * 0.1), paint);
    canvas.drawOval(Rect.fromLTWH(w * 0.56, h * 0.34, w * 0.07, h * 0.1), paint);

    // Eye shines
    paint.color = Colors.white;
    canvas.drawOval(Rect.fromLTWH(w * 0.41, h * 0.35, w * 0.025, h * 0.04), paint);
    canvas.drawOval(Rect.fromLTWH(w * 0.6, h * 0.35, w * 0.025, h * 0.04), paint);

    // Bill/Beak
    paint.color = const Color(0xFFFF8A65); // Soft orange
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.4, h * 0.42, w * 0.2, h * 0.12),
        Radius.circular(w * 0.06),
      ),
      paint,
    );

    // Blush
    paint.color = const Color(0xFFFF8A80).withOpacity(0.7);
    canvas.drawOval(Rect.fromLTWH(w * 0.29, h * 0.42, w * 0.07, h * 0.05), paint);
    canvas.drawOval(Rect.fromLTWH(w * 0.64, h * 0.42, w * 0.07, h * 0.05), paint);
  }

  void _paintBear(Canvas canvas, Size size, Paint paint) {
    final w = size.width;
    final h = size.height;

    // Ears (outer)
    paint.color = const Color(0xFF5A463B); // Chocolate brown
    canvas.drawOval(Rect.fromLTWH(w * 0.16, h * 0.15, w * 0.22, h * 0.22), paint);
    canvas.drawOval(Rect.fromLTWH(w * 0.62, h * 0.15, w * 0.22, h * 0.22), paint);

    // Ears (inner)
    paint.color = const Color(0xFFC39B78); // Tan
    canvas.drawOval(Rect.fromLTWH(w * 0.21, h * 0.2, w * 0.12, h * 0.12), paint);
    canvas.drawOval(Rect.fromLTWH(w * 0.67, h * 0.2, w * 0.12, h * 0.12), paint);

    // Head
    paint.color = const Color(0xFF5A463B);
    canvas.drawOval(Rect.fromLTWH(w * 0.14, h * 0.25, w * 0.72, h * 0.62), paint);

    // Muzzle (Snout)
    paint.color = const Color(0xFFF5DDAD); // Cream
    canvas.drawOval(Rect.fromLTWH(w * 0.38, h * 0.54, w * 0.24, h * 0.22), paint);

    // Nose
    paint.color = const Color(0xFF2D231E);
    canvas.drawOval(Rect.fromLTWH(w * 0.45, h * 0.57, w * 0.1, h * 0.07), paint);

    // Sleepy eyes (curved lines)
    paint.color = const Color(0xFF2D231E);
    paint.style = PaintingStyle.stroke;
    paint.strokeWidth = 3.0;
    paint.strokeCap = StrokeCap.round;

    final leftEye = Path();
    leftEye.moveTo(w * 0.29, h * 0.46);
    leftEye.quadraticBezierTo(w * 0.34, h * 0.51, w * 0.39, h * 0.46);
    canvas.drawPath(leftEye, paint);

    final rightEye = Path();
    rightEye.moveTo(w * 0.61, h * 0.46);
    rightEye.quadraticBezierTo(w * 0.66, h * 0.51, w * 0.71, h * 0.46);
    canvas.drawPath(rightEye, paint);

    // Reset style
    paint.style = PaintingStyle.fill;

    // Blush
    paint.color = const Color(0xFFFF8A80).withOpacity(0.5);
    canvas.drawOval(Rect.fromLTWH(w * 0.24, h * 0.52, w * 0.08, h * 0.05), paint);
    canvas.drawOval(Rect.fromLTWH(w * 0.68, h * 0.52, w * 0.08, h * 0.05), paint);
  }

  void _paintElephant(Canvas canvas, Size size, Paint paint) {
    final w = size.width;
    final h = size.height;

    // Ears (outer)
    paint.color = const Color(0xFFB0BEC5); // Soft blue-grey
    canvas.drawOval(Rect.fromLTWH(w * 0.02, h * 0.22, w * 0.36, h * 0.46), paint);
    canvas.drawOval(Rect.fromLTWH(w * 0.62, h * 0.22, w * 0.36, h * 0.46), paint);

    // Ears (inner)
    paint.color = const Color(0xFFFFCDD2); // Soft pink
    canvas.drawOval(Rect.fromLTWH(w * 0.08, h * 0.28, w * 0.24, h * 0.34), paint);
    canvas.drawOval(Rect.fromLTWH(w * 0.68, h * 0.28, w * 0.24, h * 0.34), paint);

    // Head/Body
    paint.color = const Color(0xFF90A4AE); // Blue-grey
    canvas.drawOval(Rect.fromLTWH(w * 0.22, h * 0.24, w * 0.56, h * 0.58), paint);

    // Eyes (dots)
    paint.color = const Color(0xFF263238);
    canvas.drawOval(Rect.fromLTWH(w * 0.38, h * 0.44, w * 0.05, h * 0.08), paint);
    canvas.drawOval(Rect.fromLTWH(w * 0.57, h * 0.44, w * 0.05, h * 0.08), paint);

    // Cheeks
    paint.color = const Color(0xFFFF8A80).withOpacity(0.6);
    canvas.drawOval(Rect.fromLTWH(w * 0.3, h * 0.52, w * 0.06, h * 0.04), paint);
    canvas.drawOval(Rect.fromLTWH(w * 0.64, h * 0.52, w * 0.06, h * 0.04), paint);

    // Trunk (crescent-like curved shape in the center)
    paint.color = const Color(0xFF90A4AE);
    final trunkPath = Path();
    trunkPath.moveTo(w * 0.45, h * 0.5);
    // Draw trunk going down and turning up
    trunkPath.quadraticBezierTo(w * 0.45, h * 0.82, w * 0.52, h * 0.82);
    trunkPath.quadraticBezierTo(w * 0.58, h * 0.82, w * 0.58, h * 0.74);
    trunkPath.quadraticBezierTo(w * 0.58, h * 0.78, w * 0.52, h * 0.78);
    trunkPath.quadraticBezierTo(w * 0.51, h * 0.78, w * 0.51, h * 0.5);
    canvas.drawPath(trunkPath, paint);
  }

  void _paintTowel(Canvas canvas, Size size, Paint paint) {
    final w = size.width;
    final h = size.height;

    // Draw a cute, folded white towel on top of the animal's head
    paint.color = Colors.white;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.3, h * 0.12, w * 0.4, h * 0.14),
        Radius.circular(w * 0.04),
      ),
      paint,
    );

    // Center fold line (light blue/grey line)
    paint.color = Colors.blueGrey.shade100;
    paint.style = PaintingStyle.stroke;
    paint.strokeWidth = 2.0;
    canvas.drawLine(Offset(w * 0.32, h * 0.19), Offset(w * 0.68, h * 0.19), paint);
    paint.style = PaintingStyle.fill;
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

class DragonWidget extends StatefulWidget {
  final double sleepDepth; // 1.0 = fully asleep, 0.0 = fully awake
  final double size;

  const DragonWidget({
    Key? key,
    required this.sleepDepth,
    this.size = 200.0,
  }) : super(key: key);

  @override
  State<DragonWidget> createState() => _DragonWidgetState();
}

class _DragonWidgetState extends State<DragonWidget> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  final List<_ZzzBubble> _bubbles = [];

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat();

    _controller.addListener(() {
      if (widget.sleepDepth > 0.0 && _controller.value % 0.2 < 0.01 && _bubbles.length < 5) {
        setState(() {
          _bubbles.add(_ZzzBubble());
        });
      }

      // Update bubbles
      for (int i = _bubbles.length - 1; i >= 0; i--) {
        _bubbles[i].progress += 0.01;
        if (_bubbles[i].progress >= 1.0) {
          _bubbles.removeAt(i);
        }
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      alignment: Alignment.center,
      children: [
        // The Dragon Drawing
        SizedBox(
          width: widget.size,
          height: widget.size,
          child: CustomPaint(
            painter: _DragonPainter(
              sleepDepth: widget.sleepDepth,
              animationValue: _controller.value,
            ),
          ),
        ),

        // Zzz Floating Bubbles (if asleep)
        if (widget.sleepDepth > 0.0)
          ..._bubbles.map((bubble) {
            // Calculate coordinates
            final double xOffset = sin(bubble.progress * pi * 4) * 30.0 + (widget.size * 0.2);
            final double yOffset = -bubble.progress * 120.0 - (widget.size * 0.1);
            final double scale = 0.5 + (1.0 - bubble.progress) * 0.8;
            final double opacity = (1.0 - bubble.progress).clamp(0.0, 1.0);

            return Positioned(
              left: (widget.size / 2) + xOffset,
              top: (widget.size / 2) + yOffset,
              child: Opacity(
                opacity: opacity,
                child: Transform.scale(
                  scale: scale,
                  child: Text(
                    bubble.text,
                    style: TextStyle(
                      fontFamily: 'Outfit',
                      fontSize: bubble.fontSize,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF90CAF9),
                      shadows: const [
                        Shadow(color: Colors.black45, blurRadius: 4, offset: Offset(1, 1)),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }),
      ],
    );
  }
}

class _ZzzBubble {
  double progress = 0.0;
  final String text;
  final double fontSize;

  _ZzzBubble()
      : text = Random().nextBool() ? 'Zzz..' : 'zZ',
        fontSize = 18.0 + Random().nextDouble() * 12.0;
}

class _DragonPainter extends CustomPainter {
  final double sleepDepth;
  final double animationValue;

  _DragonPainter({
    required this.sleepDepth,
    required this.animationValue,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..isAntiAlias = true;
    final w = size.width;
    final h = size.height;

    // Scaled breathing offset
    final breathVal = sin(animationValue * pi * 2);
    final double breathScale = 1.0 + (breathVal * 0.02 * sleepDepth);

    canvas.save();
    canvas.translate(w / 2, h / 2);
    canvas.scale(breathScale);
    canvas.translate(-w / 2, -h / 2);

    // Color definitions
    const primaryColor = Color(0xFF26A69A); // Teal Dragon
    const secondaryColor = Color(0xFF80CBC4); // Light Teal
    const hornColor = Color(0xFFFFD54F); // Golden Horns
    const cheekColor = Color(0xFFFFAB91); // Rosy cheeks

    // 1. Horns
    paint.color = hornColor;
    final leftHorn = Path()
      ..moveTo(w * 0.35, h * 0.3)
      ..quadraticBezierTo(w * 0.28, h * 0.1, w * 0.22, h * 0.15)
      ..quadraticBezierTo(w * 0.28, h * 0.22, w * 0.38, h * 0.35);
    canvas.drawPath(leftHorn, paint);

    final rightHorn = Path()
      ..moveTo(w * 0.65, h * 0.3)
      ..quadraticBezierTo(w * 0.72, h * 0.1, w * 0.78, h * 0.15)
      ..quadraticBezierTo(w * 0.72, h * 0.22, w * 0.62, h * 0.35);
    canvas.drawPath(rightHorn, paint);

    // 2. Large Ears
    paint.color = const Color(0xFF00796B);
    canvas.drawOval(Rect.fromLTWH(w * 0.18, h * 0.38, w * 0.16, h * 0.18), paint);
    canvas.drawOval(Rect.fromLTWH(w * 0.66, h * 0.38, w * 0.16, h * 0.18), paint);
    paint.color = secondaryColor;
    canvas.drawOval(Rect.fromLTWH(w * 0.22, h * 0.41, w * 0.1, h * 0.12), paint);
    canvas.drawOval(Rect.fromLTWH(w * 0.68, h * 0.41, w * 0.1, h * 0.12), paint);

    // 3. Head shape
    paint.color = primaryColor;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.25, h * 0.26, w * 0.5, h * 0.52),
        Radius.circular(w * 0.25),
      ),
      paint,
    );

    // 4. Belly/Muzzle (overlapping bottom head)
    paint.color = secondaryColor;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.3, h * 0.54, w * 0.4, h * 0.25),
        Radius.circular(w * 0.12),
      ),
      paint,
    );

    // 5. Nostrils
    paint.color = const Color(0xFF004D40);
    canvas.drawOval(Rect.fromLTWH(w * 0.42, h * 0.64, w * 0.05, h * 0.04), paint);
    canvas.drawOval(Rect.fromLTWH(w * 0.53, h * 0.64, w * 0.05, h * 0.04), paint);

    // 6. Eyes (sleepy or awake)
    if (sleepDepth > 0.05) {
      // Sleepy eyes (curve pointing down)
      paint.color = const Color(0xFF004D40);
      paint.style = PaintingStyle.stroke;
      paint.strokeWidth = 4.0;
      paint.strokeCap = StrokeCap.round;

      // Draw sleepy closed eyelids
      final pathL = Path()
        ..moveTo(w * 0.36, h * 0.45)
        ..quadraticBezierTo(w * 0.41, h * 0.52, w * 0.46, h * 0.45);
      canvas.drawPath(pathL, paint);

      final pathR = Path()
        ..moveTo(w * 0.54, h * 0.45)
        ..quadraticBezierTo(w * 0.59, h * 0.52, w * 0.64, h * 0.45);
      canvas.drawPath(pathR, paint);
      
      paint.style = PaintingStyle.fill;
    } else {
      // Wide awake happy eyes
      paint.color = const Color(0xFF004D40);
      canvas.drawOval(Rect.fromLTWH(w * 0.35, h * 0.42, w * 0.1, h * 0.1), paint);
      canvas.drawOval(Rect.fromLTWH(w * 0.55, h * 0.42, w * 0.1, h * 0.1), paint);

      // Eye shines
      paint.color = Colors.white;
      canvas.drawOval(Rect.fromLTWH(w * 0.38, h * 0.43, w * 0.04, h * 0.04), paint);
      canvas.drawOval(Rect.fromLTWH(w * 0.58, h * 0.43, w * 0.04, h * 0.04), paint);
    }

    // 7. Cheeks
    paint.color = cheekColor.withOpacity(0.8);
    canvas.drawOval(Rect.fromLTWH(w * 0.28, h * 0.51, w * 0.09, h * 0.06), paint);
    canvas.drawOval(Rect.fromLTWH(w * 0.63, h * 0.51, w * 0.09, h * 0.06), paint);

    // 8. Sleepy Bubble (small blue bubble growing/shrinking near nose when asleep)
    if (sleepDepth > 0.1) {
      paint.color = Colors.blue.shade200.withOpacity(0.5);
      final double bubbleRadius = 8.0 + (breathVal * 4.0 * sleepDepth);
      canvas.drawCircle(Offset(w * 0.48, h * 0.68), bubbleRadius, paint);
    }

    // 9. Tiny White Towel on dragon head for cozy decoration
    paint.color = Colors.white;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.4, h * 0.2, w * 0.2, h * 0.08),
        Radius.circular(w * 0.02),
      ),
      paint,
    );
    paint.color = Colors.grey.shade300;
    paint.style = PaintingStyle.stroke;
    paint.strokeWidth = 1.5;
    canvas.drawLine(Offset(w * 0.41, h * 0.24), Offset(w * 0.59, h * 0.24), paint);

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
