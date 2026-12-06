import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:deen_o_duniya_planner/utils/constants.dart';

/// Beautiful Islamic-themed background with animated geometric patterns
/// Inspired by Masjid al-Haram and Masjid an-Nabawi architectural motifs
class IslamicBackground extends StatefulWidget {
  final Widget child;
  final bool showPattern;
  final double patternOpacity;
  final Gradient? customGradient;

  const IslamicBackground({
    super.key,
    required this.child,
    this.showPattern = true,
    this.patternOpacity = 0.08,
    this.customGradient,
  });

  @override
  State<IslamicBackground> createState() => _IslamicBackgroundState();
}

class _IslamicBackgroundState extends State<IslamicBackground>
    with TickerProviderStateMixin {
  late AnimationController _rotationController;
  late AnimationController _pulseController;
  late AnimationController _floatController;

  @override
  void initState() {
    super.initState();
    _rotationController = AnimationController(
      duration: const Duration(seconds: 30),
      vsync: this,
    )..repeat(reverse: false);

    _pulseController = AnimationController(
      duration: const Duration(seconds: 4),
      vsync: this,
    )..repeat(reverse: true);

    _floatController = AnimationController(
      duration: const Duration(seconds: 6),
      vsync: this,
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _rotationController.dispose();
    _pulseController.dispose();
    _floatController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Stack(
      children: [
        // Base gradient background - Makkah/Madinah inspired
        Container(
          decoration: BoxDecoration(
            gradient: widget.customGradient ??
                (isDark
                    ? _madinaNightGradient()
                    : _makkahDayGradient()),
          ),
        ),

        // Animated geometric Islamic pattern overlay
        if (widget.showPattern)
          AnimatedBuilder(
            animation: Listenable.merge([
              _rotationController,
              _pulseController,
              _floatController,
            ]),
            builder: (context, child) {
              return CustomPaint(
                painter: _IslamicPatternPainter(
                  rotation: _rotationController.value * 2 * math.pi,
                  pulse: _pulseController.value,
                  float: _floatController.value,
                  opacity: widget.patternOpacity,
                  isDark: isDark,
                ),
                size: Size.infinite,
              );
            },
          ),

        // Subtle light rays (divine light effect)
        AnimatedBuilder(
          animation: _pulseController,
          builder: (context, child) {
            return CustomPaint(
              painter: _DivineLightPainter(
                pulse: _pulseController.value,
                isDark: isDark,
              ),
              size: Size.infinite,
            );
          },
        ),

        // Main content
        widget.child,
      ],
    );
  }

  Gradient _makkahDayGradient() {
    return const LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [
        Color(0xFFF5F0E8), // Warm sand
        Color(0xFFE8DCC8), // Light beige
        Color(0xFFD4C4A8), // Golden sand
        Color(0xFFE8DCC8), // Back to beige
        Color(0xFFF5F0E8), // Warm sand
      ],
      stops: [0.0, 0.25, 0.5, 0.75, 1.0],
    );
  }

  Gradient _madinaNightGradient() {
    return const LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [
        Color(0xFF0D1B2A), // Deep night
        Color(0xFF1B2A4A), // Dark blue
        Color(0xFF2D3A5E), // Midnight blue
        Color(0xFF1B2A4A), // Dark blue
        Color(0xFF0D1B2A), // Deep night
      ],
      stops: [0.0, 0.25, 0.5, 0.75, 1.0],
    );
  }
}

/// Painter for animated Islamic geometric patterns
class _IslamicPatternPainter extends CustomPainter {
  final double rotation;
  final double pulse;
  final double float;
  final double opacity;
  final bool isDark;

  _IslamicPatternPainter({
    required this.rotation,
    required this.pulse,
    required this.float,
    required this.opacity,
    required this.isDark,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.8
      ..color = (isDark
          ? AppConstants.accentGold.withValues(alpha: opacity * (0.5 + pulse * 0.5))
          : AppConstants.primaryGreen.withValues(alpha: opacity * (0.5 + pulse * 0.5)));

    final centerX = size.width / 2;
    final centerY = size.height / 2;
    final radius = math.min(size.width, size.height) * 0.4 * (1 + float * 0.1);

    canvas.save();
    canvas.translate(centerX, centerY);
    canvas.rotate(rotation);

    // Draw 8-pointed star (Khatam Suleiman) pattern
    for (int i = 0; i < 8; i++) {
      canvas.save();
      canvas.rotate(i * math.pi / 4);
      _drawStarPattern(canvas, radius, paint);
      canvas.restore();
    }

    // Draw outer circles
    for (int i = 1; i <= 3; i++) {
      canvas.drawCircle(
        Offset.zero,
        radius * (0.3 + i * 0.2),
        paint..strokeWidth = 0.5,
      );
    }

    canvas.restore();

    // Draw corner motifs
    _drawCornerMotifs(canvas, size, paint);
  }

  void _drawStarPattern(Canvas canvas, double radius, Paint paint) {
    final path = Path();
    for (int i = 0; i < 8; i++) {
      final angle = i * math.pi / 4;
      final r = i % 2 == 0 ? radius : radius * 0.5;
      final x = r * math.cos(angle);
      final y = r * math.sin(angle);
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    path.close();
    canvas.drawPath(path, paint);

    // Inner star
    final innerPath = Path();
    for (int i = 0; i < 8; i++) {
      final angle = i * math.pi / 4 + math.pi / 8;
      final r = i % 2 == 0 ? radius * 0.6 : radius * 0.3;
      final x = r * math.cos(angle);
      final y = r * math.sin(angle);
      if (i == 0) {
        innerPath.moveTo(x, y);
      } else {
        innerPath.lineTo(x, y);
      }
    }
    innerPath.close();
    canvas.drawPath(innerPath, paint..strokeWidth = 0.5);
  }

  void _drawCornerMotifs(Canvas canvas, Size size, Paint paint) {
    const margin = 40.0;
    const motifSize = 60.0;
    final corners = [
      Offset(margin, margin),
      Offset(size.width - margin, margin),
      Offset(margin, size.height - margin),
      Offset(size.width - margin, size.height - margin),
    ];

    for (final corner in corners) {
      canvas.save();
      canvas.translate(corner.dx, corner.dy);
      _drawKhatamMotif(canvas, motifSize, paint);
      canvas.restore();
    }
  }

  void _drawKhatamMotif(Canvas canvas, double size, Paint paint) {
    // Simplified Khatam (8-pointed star) motif
    final path = Path();
    for (int i = 0; i < 8; i++) {
      final angle = i * math.pi / 4;
      final r = i % 2 == 0 ? size / 2 : size / 4;
      final x = r * math.cos(angle);
      final y = r * math.sin(angle);
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    path.close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return oldDelegate is _IslamicPatternPainter &&
        (oldDelegate.rotation != rotation ||
            oldDelegate.pulse != pulse ||
            oldDelegate.float != float);
  }
}

/// Painter for subtle divine light rays
class _DivineLightPainter extends CustomPainter {
  final double pulse;
  final bool isDark;

  _DivineLightPainter({required this.pulse, required this.isDark});

  @override
  void paint(Canvas canvas, Size size) {
    final centerX = size.width / 2;
    final centerY = size.height * 0.15; // Top area

    for (int i = 0; i < 5; i++) {
      final angle = -math.pi / 2 + (i - 2) * 0.3;
      final length = size.height * 0.4 * (0.5 + pulse * 0.5);

      final paint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..shader = LinearGradient(
          colors: [
            (isDark
                    ? AppConstants.accentGold
                    : AppConstants.primaryGreenLight)
                .withValues(alpha: 0.02 * (1 + pulse)),
            Colors.transparent,
          ],
        ).createShader(Rect.fromLTWH(0, 0, length, 1));

      final path = Path()
        ..moveTo(centerX, centerY)
        ..lineTo(
          centerX + length * math.cos(angle),
          centerY + length * math.sin(angle),
        );

      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return oldDelegate is _DivineLightPainter && oldDelegate.pulse != pulse;
  }
}

/// 3D-like card wrapper with depth animation
class IslamicCard3D extends StatefulWidget {
  final Widget child;
  final EdgeInsetsGeometry? margin;
  final EdgeInsetsGeometry? padding;
  final double elevation;
  final BorderRadius? borderRadius;
  final Color? color;
  final VoidCallback? onTap;
  final bool enableTilt;
  final Duration animationDuration;

  const IslamicCard3D({
    super.key,
    required this.child,
    this.margin,
    this.padding,
    this.elevation = 8,
    this.borderRadius,
    this.color,
    this.onTap,
    this.enableTilt = true,
    this.animationDuration = const Duration(milliseconds: 300),
  });

  @override
  State<IslamicCard3D> createState() => _IslamicCard3DState();
}

class _IslamicCard3DState extends State<IslamicCard3D>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  late Animation<double> _elevationAnimation;
  Offset _hoverPosition = Offset.zero;
  bool _isHovered = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: widget.animationDuration,
      vsync: this,
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 1.02).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic),
    );
    _elevationAnimation = Tween<double>(begin: widget.elevation, end: widget.elevation * 2.5).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onEnter(PointerEvent event) {
    if (!widget.enableTilt) return;
    setState(() => _isHovered = true);
    _controller.forward();
  }

  void _onExit(PointerEvent event) {
    if (!widget.enableTilt) return;
    setState(() => _isHovered = false);
    _controller.reverse();
    _hoverPosition = Offset.zero;
  }

  void _onHover(PointerEvent event) {
    if (!widget.enableTilt || !_isHovered) return;
    final renderBox = context.findRenderObject() as RenderBox?;
    if (renderBox != null) {
      final local = renderBox.globalToLocal(event.position);
      final center = renderBox.size.center(Offset.zero);
      setState(() {
        _hoverPosition = (local - center) / (renderBox.size.shortestSide / 2);
        _hoverPosition = Offset(
          _hoverPosition.dx.clamp(-1.0, 1.0),
          _hoverPosition.dy.clamp(-1.0, 1.0),
        );
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return MouseRegion(
      onEnter: _onEnter,
      onExit: _onExit,
      onHover: _onHover,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          final tiltX = _hoverPosition.dy * 0.08 * _controller.value;
          final tiltY = -_hoverPosition.dx * 0.08 * _controller.value;

          return Transform(
            alignment: Alignment.center,
            transform: Matrix4.identity()
              ..setEntry(3, 2, 0.001) // Perspective
              ..rotateX(tiltX)
              ..rotateY(tiltY)
              ..scale(_scaleAnimation.value),
            child: Container(
              margin: widget.margin,
              decoration: BoxDecoration(
                borderRadius: widget.borderRadius ?? BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: (isDark
                            ? Colors.black
                            : theme.primaryColor.withValues(alpha: 0.15))
                        .withValues(alpha: 0.3 * _controller.value + 0.1),
                    blurRadius: _elevationAnimation.value,
                    offset: Offset(0, _elevationAnimation.value * 0.4),
                    spreadRadius: -2,
                  ),
                  BoxShadow(
                    color: (isDark
                            ? AppConstants.accentGold
                            : theme.primaryColor)
                        .withValues(alpha: 0.08 * _controller.value),
                    blurRadius: _elevationAnimation.value * 1.5,
                    offset: Offset(0, _elevationAnimation.value * 0.8),
                    spreadRadius: -4,
                  ),
                ],
              ),
              child: Material(
                color: widget.color ?? theme.cardColor,
                borderRadius: widget.borderRadius ?? BorderRadius.circular(20),
                child: InkWell(
                  borderRadius: widget.borderRadius ?? BorderRadius.circular(20),
                  onTap: widget.onTap,
                  child: Padding(
                    padding: widget.padding ?? const EdgeInsets.all(20),
                    child: widget.child,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Animated floating action button with 3D effect
class IslamicFAB3D extends StatefulWidget {
  final VoidCallback onPressed;
  final IconData icon;
  final String? label;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final bool isExtended;

  const IslamicFAB3D({
    super.key,
    required this.onPressed,
    required this.icon,
    this.label,
    this.backgroundColor,
    this.foregroundColor,
    this.isExtended = false,
  });

  @override
  State<IslamicFAB3D> createState() => _IslamicFAB3DState();
}

class _IslamicFAB3DState extends State<IslamicFAB3D>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  late Animation<double> _rotationAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _scaleAnimation = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.elasticOut),
    );
    _rotationAnimation = Tween<double>(begin: -0.1, end: 0.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutBack),
    );
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    Widget fab;
    if (widget.isExtended) {
      fab = FloatingActionButton.extended(
        onPressed: widget.onPressed,
        icon: Icon(widget.icon),
        label: Text(widget.label ?? ''),
        backgroundColor: widget.backgroundColor ?? theme.colorScheme.secondary,
        foregroundColor: widget.foregroundColor ?? Colors.black,
        elevation: 8,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      );
    } else {
      fab = FloatingActionButton(
        onPressed: widget.onPressed,
        backgroundColor: widget.backgroundColor ?? theme.colorScheme.secondary,
        foregroundColor: widget.foregroundColor ?? Colors.black,
        elevation: 8,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Icon(widget.icon),
      );
    }

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Transform.scale(
          scale: _scaleAnimation.value,
          child: Transform.rotate(
            angle: _rotationAnimation.value,
            child: fab,
          ),
        );
      },
    );
  }
}

/// Page transition with 3D rotation
class IslamicPageRoute<T> extends PageRouteBuilder<T> {
  final Widget child;
  final AxisDirection direction;

  IslamicPageRoute({
    required this.child,
    this.direction = AxisDirection.left,
    super.settings,
  }) : super(
          pageBuilder: (context, animation, secondaryAnimation) => child,
          transitionDuration: const Duration(milliseconds: 500),
          reverseTransitionDuration: const Duration(milliseconds: 400),
          transitionsBuilder: (BuildContext context, Animation<double> animation, Animation<double> secondaryAnimation, Widget child) {
            Offset begin, end;
            switch (direction) {
              case AxisDirection.left:
                begin = const Offset(1.0, 0.0);
                end = Offset.zero;
                break;
              case AxisDirection.right:
                begin = const Offset(-1.0, 0.0);
                end = Offset.zero;
                break;
              case AxisDirection.up:
                begin = const Offset(0.0, 1.0);
                end = Offset.zero;
                break;
              case AxisDirection.down:
                begin = const Offset(0.0, -1.0);
                end = Offset.zero;
                break;
            }

            final Animatable<Offset> tween = Tween(begin: begin, end: end)
                .chain(CurveTween(curve: Curves.easeInOutCubic));

            final rotationTween = Tween<double>(begin: 0.05, end: 0.0)
                .chain(CurveTween(curve: Curves.easeOutCubic));

            return AnimatedBuilder(
              animation: animation,
              builder: (context, child) {
                return Transform(
                  alignment: Alignment.center,
                  transform: Matrix4.identity()
                    ..setEntry(3, 2, 0.001)
                    ..rotateY(rotationTween.evaluate(animation)),
                  child: SlideTransition(
                    position: tween.animate(animation),
                    child: FadeTransition(
                      opacity: animation,
                      child: child,
                    ),
                  ),
                );
              },
              child: child,
            );
          },
        );
}