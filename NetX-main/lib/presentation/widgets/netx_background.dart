import 'dart:math' as math;
import 'dart:ui';
import 'package:flutter/material.dart';
import '../theme/colors.dart';

class _SignalPulse {
  double x;
  double y;
  double targetX;
  double targetY;
  String direction; // 'UP', 'DOWN', 'LEFT', 'RIGHT'
  final List<Offset> trail = [];

  _SignalPulse({
    required this.x,
    required this.y,
    required this.targetX,
    required this.targetY,
    required this.direction,
  }) {
    trail.add(Offset(x, y));
  }

  void chooseNextTarget(Size size, double gridSpacing) {
    final rand = math.Random();
    
    // Add current position to trail
    trail.add(Offset(x, y));
    if (trail.length > 8) {
      trail.removeAt(0);
    }

    final double r = rand.nextDouble();

    if (direction == 'UP') {
      if (r < 0.6) {
        targetY = y - gridSpacing;
      } else if (r < 0.8) {
        targetX = x + gridSpacing;
        direction = 'RIGHT';
      } else {
        targetX = x - gridSpacing;
        direction = 'LEFT';
      }
    } else if (direction == 'DOWN') {
      if (r < 0.6) {
        targetY = y + gridSpacing;
      } else if (r < 0.8) {
        targetX = x + gridSpacing;
        direction = 'RIGHT';
      } else {
        targetX = x - gridSpacing;
        direction = 'LEFT';
      }
    } else if (direction == 'RIGHT') {
      if (r < 0.6) {
        targetX = x + gridSpacing;
      } else if (r < 0.8) {
        targetY = y - gridSpacing;
        direction = 'UP';
      } else {
        targetY = y + gridSpacing;
        direction = 'DOWN';
      }
    } else if (direction == 'LEFT') {
      if (r < 0.6) {
        targetX = x - gridSpacing;
      } else if (r < 0.8) {
        targetY = y - gridSpacing;
        direction = 'UP';
      } else {
        targetY = y + gridSpacing;
        direction = 'DOWN';
      }
    }
  }
}

class NetXBackground extends StatefulWidget {
  final Widget child;

  const NetXBackground({super.key, required this.child});

  @override
  State<NetXBackground> createState() => _NetXBackgroundState();
}

class _NetXBackgroundState extends State<NetXBackground> with SingleTickerProviderStateMixin {
  Offset? _pointerPos;
  late AnimationController _animationController;
  final List<_SignalPulse> _pulses = [];
  final double _gridSpacing = 32.0;

  @override
  void initState() {
    super.initState();
    // Continuous frame ticker to animate grid pulses at 60/120 FPS smoothly.
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..addListener(() {
        _updatePulseAnimation(); // Run calculation updates every frame silently without calling setState
      })
      ..repeat();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _updatePulseAnimation() {
    if (!mounted) return;
    
    // Read screen size from binding to avoid MediaQuery dependency inside frame updates
    final size = PlatformDispatcher.instance.views.first.physicalSize / 
                 PlatformDispatcher.instance.views.first.devicePixelRatio;

    if (size.width == 0 || size.height == 0) return;

    // Spawn new pulses up to a maximum limit of 3 concurrently
    final rand = math.Random();
    if (_pulses.length < 3 && rand.nextDouble() < 0.015) {
      _spawnPulse(size);
    }

    // Update active pulse coordinates
    for (int i = _pulses.length - 1; i >= 0; i--) {
      final pulse = _pulses[i];
      final dx = pulse.targetX - pulse.x;
      final dy = pulse.targetY - pulse.y;
      final dist = math.sqrt(dx * dx + dy * dy);
      
      const speed = 2.0; // Smooth pixel travel speed per frame

      if (dist <= speed) {
        pulse.x = pulse.targetX;
        pulse.y = pulse.targetY;
        
        // Reached intersection, seek next path
        pulse.chooseNextTarget(size, _gridSpacing);
      } else {
        pulse.x += (dx / dist) * speed;
        pulse.y += (dy / dist) * speed;
      }

      // Clean up when pulse moves off-screen
      if (_isOffScreen(pulse.x, pulse.y, size)) {
        _pulses.removeAt(i);
      }
    }
  }

  bool _isOffScreen(double px, double py, Size size) {
    const margin = 64.0;
    return px < -margin || px > size.width + margin || py < -margin || py > size.height + margin;
  }

  void _spawnPulse(Size size) {
    final rand = math.Random();
    final int cols = (size.width / _gridSpacing).floor();
    final int rows = (size.height / _gridSpacing).floor();

    if (cols <= 0 || rows <= 0) return;

    // Pick a random screen boundary edge to emerge from (0: bottom, 1: left, 2: top, 3: right)
    final edge = rand.nextInt(4);
    double startX = 0.0;
    double startY = 0.0;
    String dir = 'UP';

    switch (edge) {
      case 0: // Bottom edge
        startX = rand.nextInt(cols) * _gridSpacing;
        startY = rows * _gridSpacing;
        dir = 'UP';
        break;
      case 1: // Left edge
        startX = 0.0;
        startY = rand.nextInt(rows) * _gridSpacing;
        dir = 'RIGHT';
        break;
      case 2: // Top edge
        startX = rand.nextInt(cols) * _gridSpacing;
        startY = 0.0;
        dir = 'DOWN';
        break;
      case 3: // Right edge
        startX = cols * _gridSpacing;
        startY = rand.nextInt(rows) * _gridSpacing;
        dir = 'LEFT';
        break;
    }

    double targetX = startX;
    double targetY = startY;

    if (dir == 'UP') targetY -= _gridSpacing;
    if (dir == 'DOWN') targetY += _gridSpacing;
    if (dir == 'LEFT') targetX -= _gridSpacing;
    if (dir == 'RIGHT') targetX += _gridSpacing;

    _pulses.add(_SignalPulse(
      x: startX,
      y: startY,
      targetX: targetX,
      targetY: targetY,
      direction: dir,
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Listener(
      // Pointer updates write to variables silently without calling setState.
      // Since the AnimatedBuilder repaints the CustomPaint 60/120 times per second anyway,
      // it will automatically render the warp effect at the new coordinates on the next frame tick.
      onPointerDown: (event) {
        _pointerPos = event.localPosition;
      },
      onPointerMove: (event) {
        _pointerPos = event.localPosition;
      },
      onPointerUp: (event) {
        _pointerPos = null;
      },
      onPointerCancel: (event) {
        _pointerPos = null;
      },
      // Using AnimatedBuilder to trigger CustomPaint repaints only.
      // The `child` subtree (entire screen content) is passed statically and never rebuilt
      // during the animation ticks, ensuring perfect native performance (60/120 FPS).
      child: AnimatedBuilder(
        animation: _animationController,
        builder: (context, child) {
          return CustomPaint(
            painter: _GridBackgroundPainter(
              pointerPos: _pointerPos,
              pulses: _pulses,
              gridSpacing: _gridSpacing,
            ),
            child: child,
          );
        },
        child: widget.child,
      ),
    );
  }
}

class _GridBackgroundPainter extends CustomPainter {
  final Offset? pointerPos;
  final List<_SignalPulse> pulses;
  final double gridSpacing;

  _GridBackgroundPainter({
    this.pointerPos,
    required this.pulses,
    required this.gridSpacing,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // Solid white editorial paper base
    final bgPaint = Paint()..color = AxiomColors.background;
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), bgPaint);

    final dotPaint = Paint()..style = PaintingStyle.fill;

    // 1. Draw the base grid dots (warps reactively under touch pointers)
    for (double x = 0; x < size.width + gridSpacing; x += gridSpacing) {
      for (double y = 0; y < size.height + gridSpacing; y += gridSpacing) {
        double drawX = x;
        double drawY = y;

        double dotRadius = 0.8;
        Color dotColor = AxiomColors.hairline;

        if (pointerPos != null) {
          final dx = drawX - pointerPos!.dx;
          final dy = drawY - pointerPos!.dy;
          final dist = math.sqrt(dx * dx + dy * dy);

          const maxDist = 140.0;
          if (dist < maxDist) {
            final ratio = (maxDist - dist) / maxDist; // 0.0 (edge) to 1.0 (on pointer)
            
            // Subtle repulsive warp pushes dots away from finger
            final push = ratio * 12.0; 
            if (dist > 0) {
              drawX += (dx / dist) * push;
              drawY += (dy / dist) * push;
            }

            dotRadius = 0.8 + (ratio * 1.6);
            dotColor = Color.lerp(AxiomColors.hairline, AxiomColors.ink, ratio * 0.75)!;
          }
        }

        dotPaint.color = dotColor;
        canvas.drawCircle(Offset(drawX, drawY), dotRadius, dotPaint);
      }
    }

    // 2. Draw active blue signal pulses traveling along grid nodes with fading trails
    for (final pulse in pulses) {
      // Draw faded path trail lines
      for (int i = 0; i < pulse.trail.length - 1; i++) {
        final p1 = pulse.trail[i];
        final p2 = pulse.trail[i + 1];
        final ratio = i / pulse.trail.length; // Fades out the older tail segments
        
        final trailLinePaint = Paint()
          ..color = const Color(0xFF007AFF).withValues(alpha: ratio * 0.25)
          ..strokeWidth = 1.0
          ..style = PaintingStyle.stroke;
        canvas.drawLine(p1, p2, trailLinePaint);
      }

      // Draw line segment from last trail node to current moving coordinate
      if (pulse.trail.isNotEmpty) {
        final trailLinePaint = Paint()
          ..color = const Color(0xFF007AFF).withValues(alpha: 0.4)
          ..strokeWidth = 1.0
          ..style = PaintingStyle.stroke;
        canvas.drawLine(pulse.trail.last, Offset(pulse.x, pulse.y), trailLinePaint);
      }

      // Draw glowing blue signal pulse particle
      final pulsePaint = Paint()
        ..color = const Color(0xFF007AFF)
        ..style = PaintingStyle.fill;
      // Main particle: 1.25x the standard dot size
      canvas.drawCircle(Offset(pulse.x, pulse.y), 1.6, pulsePaint);

      // Subtle aura/glow around particle
      final auraPaint = Paint()
        ..color = const Color(0xFF007AFF).withValues(alpha: 0.25)
        ..style = PaintingStyle.fill;
      canvas.drawCircle(Offset(pulse.x, pulse.y), 3.5, auraPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _GridBackgroundPainter oldDelegate) {
    return true;
  }
}
