import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:deen_o_duniya_planner/utils/constants.dart';

/// Beautiful Islamic-themed background with Makkah/Madinah inspired visuals
/// Features animated geometric patterns, particle effects, and divine light rays
class IslamicBackground extends StatefulWidget {
  final Widget child;
  final bool showPattern;
  final double patternOpacity;
  final Gradient? customGradient;
  final bool enableParticles;
  final BackgroundTheme theme;

  const IslamicBackground({
    super.key,
    required this.child,
    this.showPattern = true,
    this.patternOpacity = 0.1,
    this.customGradient,
    this.enableParticles = true,
    this.theme = BackgroundTheme.auto,
  });

  @override
  State<IslamicBackground> createState() => _IslamicBackgroundState();
}

enum BackgroundTheme { auto, makkahDay, madinahNight, makkahNight, madinahDay }

class _IslamicBackgroundState extends State<IslamicBackground>
    with TickerProviderStateMixin {
  late AnimationController _rotationController;
  late AnimationController _pulseController;
  late AnimationController _floatController;
  late AnimationController _particleController;
  late AnimationController _shimmerController;
  late List<_Particle> _particles;

  @override
  void initState() {
    super.initState();
    _rotationController = AnimationController(
      duration: const Duration(seconds: 40),
      vsync: this,
    )..repeat(reverse: false);

    _pulseController = AnimationController(
      duration: const Duration(seconds: 3),
      vsync: this,
    )..repeat(reverse: true);

    _floatController = AnimationController(
      duration: const Duration(seconds: 8),
      vsync: this,
    )..repeat(reverse: true);

    _particleController = AnimationController(
      duration: const Duration(seconds: 20),
      vsync: this,
    )..repeat(reverse: false);

    _shimmerController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    )..repeat(reverse: true);

    _initializeParticles();
  }

  void _initializeParticles() {
    final random = math.Random();
    _particles = List.generate(50, (index) {
      return _Particle(
        x: random.nextDouble(),
        y: random.nextDouble(),
        size: random.nextDouble() * 3 + 1,
        speed: random.nextDouble() * 0.5 + 0.1,
        opacity: random.nextDouble() * 0.5 + 0.1,
        colorIndex: random.nextInt(3),
      );
    });
  }

  @override
  void dispose() {
    _rotationController.dispose();
    _pulseController.dispose();
    _floatController.dispose();
    _particleController.dispose();
    _shimmerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final theme = _resolveTheme(isDark);

    return Stack(
      children: [
        // Layer 1: Deep base gradient
        Container(
          decoration: BoxDecoration(
            gradient: widget.customGradient ?? _getBaseGradient(theme, isDark),
          ),
        ),

        // Layer 2: Atmospheric gradient overlay
        AnimatedBuilder(
          animation: _pulseController,
          builder: (context, child) {
            return Container(
              decoration: BoxDecoration(
                gradient: _getAtmosphericGradient(theme, isDark, _pulseController.value),
              ),
            );
          },
        ),

        // Layer 3: Kaaba/Green Dome silhouette (subtle)
        if (widget.showPattern)
          AnimatedBuilder(
            animation: _floatController,
            builder: (context, child) {
              return CustomPaint(
                painter: _SilhouettePainter(
                  float: _floatController.value,
                  theme: theme,
                  isDark: isDark,
                ),
                size: Size.infinite,
              );
            },
          ),

        // Layer 4: Animated geometric Islamic patterns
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
                  theme: theme,
                ),
                size: Size.infinite,
              );
            },
          ),

        // Layer 5: Floating particles (dust motes in divine light)
        if (widget.enableParticles)
          AnimatedBuilder(
            animation: _particleController,
            builder: (context, child) {
              return CustomPaint(
                painter: _ParticlePainter(
                  particles: _particles,
                  progress: _particleController.value,
                  theme: theme,
                  isDark: isDark,
                ),
                size: Size.infinite,
              );
            },
          ),

        // Layer 6: Divine light rays (Allah's noor)
        AnimatedBuilder(
          animation: Listenable.merge([_pulseController, _shimmerController]),
          builder: (context, child) {
            return CustomPaint(
              painter: _DivineLightPainter(
                pulse: _pulseController.value,
                shimmer: _shimmerController.value,
                isDark: isDark,
                theme: theme,
              ),
              size: Size.infinite,
            );
          },
        ),

        // Layer 7: Subtle vignette
        Container(
          decoration: BoxDecoration(
            gradient: RadialGradient(
              center: Alignment.center,
              radius: 1.2,
              colors: [
                Colors.transparent,
                (isDark ? Colors.black : Colors.grey[900]!).withValues(alpha: 0.15),
              ],
              stops: const [0.6, 1.0],
            ),
          ),
        ),

        // Main content
        widget.child,
      ],
    );
  }

  BackgroundTheme _resolveTheme(bool isDark) {
    switch (widget.theme) {
      case BackgroundTheme.auto:
        return isDark ? BackgroundTheme.madinahNight : BackgroundTheme.makkahDay;
      default:
        return widget.theme;
    }
  }

  Gradient _getBaseGradient(BackgroundTheme theme, bool isDark) {
    switch (theme) {
      case BackgroundTheme.makkahDay:
        // Masjid al-Haram - White marble, gold, warm sand
        return const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFFFFFFFF), // Pure white marble
            Color(0xFFF8F4EB), // Warm ivory
            Color(0xFFF0E8D8), // Light sand
            Color(0xFFE8DCC8), // Golden sand
            Color(0xFFD4C4A8), // Deeper gold
          ],
          stops: [0.0, 0.2, 0.4, 0.7, 1.0],
        );
      case BackgroundTheme.makkahNight:
        // Masjid al-Haram at night - Illuminated
        return const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFF0A0A12), // Deep night sky
            Color(0xFF1A1A2E), // Dark midnight
            Color(0xFF2D1B3E), // Purple night
            Color(0xFF4A2C4A), // Illuminated horizon
            Color(0xFF6B3A4A), // Warm ground lights
          ],
          stops: [0.0, 0.25, 0.5, 0.75, 1.0],
        );
      case BackgroundTheme.madinahDay:
        // Masjid an-Nabawi - Green dome, white marble
        return const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFFE8F5E9), // Light green sky
            Color(0xFFF1F8E9), // Pale green
            Color(0xFFFFFFFF), // White marble
            Color(0xFFF5F5F5), // Cool white
            Color(0xFFE8E8E8), // Light grey marble
          ],
          stops: [0.0, 0.2, 0.4, 0.7, 1.0],
        );
      case BackgroundTheme.madinahNight:
        // Masjid an-Nabawi at night - Green illumination
        return const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFF0D1B12), // Deep green night
            Color(0xFF1A3A2A), // Dark forest
            Color(0xFF2D5A3E), // Midnight green
            Color(0xFF1B4A2E), // Green glow
            Color(0xFF0D2B1A), // Dark ground
          ],
          stops: [0.0, 0.25, 0.5, 0.75, 1.0],
        );
      default:
        return _getBaseGradient(BackgroundTheme.makkahDay, false);
    }
  }

  Gradient _getAtmosphericGradient(BackgroundTheme theme, bool isDark, double pulse) {
    final opacity = 0.03 + pulse * 0.02;
    switch (theme) {
      case BackgroundTheme.makkahDay:
        return RadialGradient(
          center: Alignment(0, -0.3),
          radius: 1.5,
          colors: [
            AppConstants.accentGold.withValues(alpha: opacity * 2),
            AppConstants.primaryGreenLight.withValues(alpha: opacity),
            Colors.transparent,
          ],
        );
      case BackgroundTheme.makkahNight:
        return RadialGradient(
          center: Alignment(0, -0.3),
          radius: 1.5,
          colors: [
            AppConstants.accentGold.withValues(alpha: opacity * 3),
            Colors.deepOrange.withValues(alpha: opacity),
            Colors.transparent,
          ],
        );
      case BackgroundTheme.madinahDay:
        return RadialGradient(
          center: Alignment(0, -0.3),
          radius: 1.5,
          colors: [
            AppConstants.primaryGreen.withValues(alpha: opacity * 2),
            AppConstants.primaryGreenLight.withValues(alpha: opacity),
            Colors.transparent,
          ],
        );
      case BackgroundTheme.madinahNight:
        return RadialGradient(
          center: Alignment(0, -0.3),
          radius: 1.5,
          colors: [
            AppConstants.primaryGreen.withValues(alpha: opacity * 3),
            Colors.teal.withValues(alpha: opacity),
            Colors.transparent,
          ],
        );
      default:
        return RadialGradient(
          center: Alignment.center,
          radius: 1.0,
          colors: [Colors.transparent, Colors.transparent],
        );
    }
  }
}

/// Particle for floating dust motes
class _Particle {
  final double x;
  final double y;
  final double size;
  final double speed;
  final double opacity;
  final int colorIndex;

  _Particle({
    required this.x,
    required this.y,
    required this.size,
    required this.speed,
    required this.opacity,
    required this.colorIndex,
  });
}

/// Painter for floating particles
class _ParticlePainter extends CustomPainter {
  final List<_Particle> particles;
  final double progress;
  final BackgroundTheme theme;
  final bool isDark;

  _ParticlePainter({
    required this.particles,
    required this.progress,
    required this.theme,
    required this.isDark,
  });

  @override
  void paint(Canvas canvas, Size size) {
    for (final particle in particles) {
      final y = (particle.y - progress * particle.speed) % 1.0;
      final x = particle.x + math.sin(progress * 2 * math.pi + particle.x * 10) * 0.02;

      final colors = _getParticleColors();
      final paint = Paint()
        ..color = colors[particle.colorIndex].withValues(alpha: particle.opacity)
        ..style = PaintingStyle.fill;

      canvas.drawCircle(
        Offset(x * size.width, y * size.height),
        particle.size,
        paint,
      );
    }
  }

  List<Color> _getParticleColors() {
    switch (theme) {
      case BackgroundTheme.makkahDay:
      case BackgroundTheme.makkahNight:
        return [
          AppConstants.accentGold,
          AppConstants.accentGoldLight,
          AppConstants.primaryGreenLight,
        ];
      case BackgroundTheme.madinahDay:
      case BackgroundTheme.madinahNight:
        return [
          AppConstants.primaryGreen,
          AppConstants.primaryGreenLight,
          AppConstants.accentGold,
        ];
      default:
        return [AppConstants.accentGold, AppConstants.primaryGreen, AppConstants.accentGoldLight];
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return oldDelegate is _ParticlePainter && oldDelegate.progress != progress;
  }
}

/// Painter for Kaaba/Green Dome silhouette
class _SilhouettePainter extends CustomPainter {
  final double float;
  final BackgroundTheme theme;
  final bool isDark;

  _SilhouettePainter({
    required this.float,
    required this.theme,
    required this.isDark,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final centerX = size.width / 2;
    final bottomY = size.height;
    final scale = math.min(size.width, size.height) * 0.15 * (1 + float * 0.02);

    final paint = Paint()
      ..style = PaintingStyle.fill
      ..color = (isDark ? Colors.black : Colors.grey[800]!).withValues(alpha: 0.04);

    canvas.save();
    canvas.translate(centerX, bottomY - 50);

    if (theme == BackgroundTheme.makkahDay || theme == BackgroundTheme.makkahNight) {
      _drawKaaba(canvas, scale, paint);
    } else {
      _drawGreenDome(canvas, scale, paint);
    }

    canvas.restore();
  }

  void _drawKaaba(Canvas canvas, double scale, Paint paint) {
    // Simplified Kaaba cube
    final path = Path();
    final w = scale;
    final h = scale * 1.3;

    path.moveTo(-w/2, 0);
    path.lineTo(-w/2, -h);
    path.lineTo(w/2, -h);
    path.lineTo(w/2, 0);
    path.close();

    canvas.drawPath(path, paint);

    // Black cloth band (Hizam)
    final bandPaint = Paint()
      ..color = Colors.black.withValues(alpha: 0.06)
      ..style = PaintingStyle.fill;
    final bandPath = Path()
      ..addRect(Rect.fromLTWH(-w/2, -h * 0.7, w, h * 0.15));
    canvas.drawPath(bandPath, bandPaint);
  }

  void _drawGreenDome(Canvas canvas, double scale, Paint paint) {
    // Simplified Green Dome
    final path = Path();
    final w = scale * 1.2;
    final h = scale * 0.8;

    // Dome arch
    path.moveTo(-w/2, 0);
    path.quadraticBezierTo(0, -h, w/2, 0);
    path.close();

    canvas.drawPath(path, paint);

    // Crescent on top
    final crescentPaint = Paint()
      ..color = AppConstants.accentGold.withValues(alpha: 0.05)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    canvas.drawArc(
      Rect.fromCircle(center: Offset(0, -h * 0.8), radius: w * 0.15),
      -math.pi * 0.8,
      math.pi * 1.6,
      false,
      crescentPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return oldDelegate is _SilhouettePainter &&
        (oldDelegate.float != float || oldDelegate.theme != theme);
  }
}

/// Painter for animated Islamic geometric patterns
class _IslamicPatternPainter extends CustomPainter {
  final double rotation;
  final double pulse;
  final double float;
  final double opacity;
  final bool isDark;
  final BackgroundTheme theme;

  _IslamicPatternPainter({
    required this.rotation,
    required this.pulse,
    required this.float,
    required this.opacity,
    required this.isDark,
    required this.theme,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final colors = _getPatternColors();
    final primaryColor = colors[0];
    final secondaryColor = colors[1];

    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.6
      ..color = primaryColor.withValues(alpha: opacity * (0.4 + pulse * 0.4));

    final centerX = size.width / 2;
    final centerY = size.height / 2;
    final radius = math.min(size.width, size.height) * 0.35 * (1 + float * 0.08);

    canvas.save();
    canvas.translate(centerX, centerY);
    canvas.rotate(rotation);

    // Draw layered geometric patterns
    _drawSacredGeometry(canvas, radius, paint, primaryColor, secondaryColor);

    canvas.restore();

    // Draw corner Khatam motifs
    _drawCornerKhatams(canvas, size, paint, primaryColor, secondaryColor);
  }

  List<Color> _getPatternColors() {
    switch (theme) {
      case BackgroundTheme.makkahDay:
      case BackgroundTheme.makkahNight:
        return [AppConstants.accentGold, AppConstants.accentGoldLight];
      case BackgroundTheme.madinahDay:
      case BackgroundTheme.madinahNight:
        return [AppConstants.primaryGreen, AppConstants.primaryGreenLight];
      default:
        return [AppConstants.primaryGreen, AppConstants.accentGold];
    }
  }

  void _drawSacredGeometry(Canvas canvas, double radius, Paint paint, Color primary, Color secondary) {
    // Outer circle
    canvas.drawCircle(Offset.zero, radius, paint..strokeWidth = 0.4);

    // 8-fold symmetry (Khatam Suleiman)
    for (int layer = 0; layer < 3; layer++) {
      final layerRadius = radius * (0.3 + layer * 0.2);
      final layerPaint = paint..strokeWidth = 0.5 - layer * 0.1;

      for (int i = 0; i < 8; i++) {
        canvas.save();
        canvas.rotate(i * math.pi / 4);

        // Draw star points
        final starPath = Path();
        for (int p = 0; p < 8; p++) {
          final angle = p * math.pi / 4;
          final r = p % 2 == 0 ? layerRadius : layerRadius * 0.45;
          final x = r * math.cos(angle);
          final y = r * math.sin(angle);
          if (p == 0) starPath.moveTo(x, y);
          else starPath.lineTo(x, y);
        }
        starPath.close();
        canvas.drawPath(starPath, layerPaint..color = (layer % 2 == 0 ? primary : secondary).withValues(alpha: opacity * (0.3 + pulse * 0.3)));

        canvas.restore();
      }
    }

    // Central rosette
    _drawRosette(canvas, radius * 0.15, paint, primary);
  }

  void _drawRosette(Canvas canvas, double radius, Paint paint, Color color) {
    final rosettePaint = paint
      ..style = PaintingStyle.fill
      ..color = color.withValues(alpha: opacity * 0.4);

    for (int i = 0; i < 16; i++) {
      canvas.save();
      canvas.rotate(i * math.pi / 8);
      final petalPath = Path()
        ..moveTo(0, 0)
        ..quadraticBezierTo(radius * 0.5, -radius * 0.3, radius, 0)
        ..quadraticBezierTo(radius * 0.5, radius * 0.3, 0, 0);
      canvas.drawPath(petalPath, rosettePaint);
      canvas.restore();
    }

    // Center circle
    canvas.drawCircle(Offset.zero, radius * 0.3, rosettePaint);
  }

  void _drawCornerKhatams(Canvas canvas, Size size, Paint paint, Color primary, Color secondary) {
    const margin = 30.0;
    const motifSize = 50.0;
    final corners = [
      Offset(margin, margin),
      Offset(size.width - margin, margin),
      Offset(margin, size.height - margin),
      Offset(size.width - margin, size.height - margin),
    ];

    for (int i = 0; i < corners.length; i++) {
      canvas.save();
      canvas.translate(corners[i].dx, corners[i].dy);
      canvas.rotate(i * math.pi / 2);
      _drawKhatamMotif(canvas, motifSize, paint, primary, secondary);
      canvas.restore();
    }
  }

  void _drawKhatamMotif(Canvas canvas, double size, Paint paint, Color primary, Color secondary) {
    final motifPaint = paint..strokeWidth = 0.8;

    // 8-pointed star
    final path = Path();
    for (int i = 0; i < 8; i++) {
      final angle = i * math.pi / 4;
      final r = i % 2 == 0 ? size / 2 : size / 4;
      final x = r * math.cos(angle);
      final y = r * math.sin(angle);
      if (i == 0) path.moveTo(x, y);
      else path.lineTo(x, y);
    }
    path.close();
    canvas.drawPath(path, motifPaint..color = primary.withValues(alpha: opacity * 0.5));

    // Inner 8-pointed star
    final innerPath = Path();
    for (int i = 0; i < 8; i++) {
      final angle = i * math.pi / 4 + math.pi / 8;
      final r = i % 2 == 0 ? size * 0.35 : size * 0.15;
      final x = r * math.cos(angle);
      final y = r * math.sin(angle);
      if (i == 0) innerPath.moveTo(x, y);
      else innerPath.lineTo(x, y);
    }
    innerPath.close();
    canvas.drawPath(innerPath, motifPaint..color = secondary.withValues(alpha: opacity * 0.4));
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return oldDelegate is _IslamicPatternPainter &&
        (oldDelegate.rotation != rotation ||
         oldDelegate.pulse != pulse ||
         oldDelegate.float != float);
  }
}

/// Painter for divine light rays (Allah's noor)
class _DivineLightPainter extends CustomPainter {
  final double pulse;
  final double shimmer;
  final bool isDark;
  final BackgroundTheme theme;

  _DivineLightPainter({
    required this.pulse,
    required this.shimmer,
    required this.isDark,
    required this.theme,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final centerX = size.width / 2;
    final centerY = size.height * 0.08; // Near top
    final colors = _getLightColors();

    // Main divine rays
    for (int i = 0; i < 7; i++) {
      final angle = -math.pi / 2 + (i - 3) * 0.25;
      final length = size.height * 0.5 * (0.4 + pulse * 0.4 + shimmer * 0.1);
      final width = (i == 3 ? 4.0 : 2.0) * (1 + pulse * 0.3);

      final paint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = width
        ..shader = LinearGradient(
          colors: [
            colors[0].withValues(alpha: 0.04 * (1 + pulse + shimmer)),
            colors[1].withValues(alpha: 0.02 * (1 + pulse)),
            Colors.transparent,
          ],
        ).createShader(Rect.fromLTWH(0, 0, length, width));

      final path = Path()
        ..moveTo(centerX, centerY)
        ..lineTo(
          centerX + length * math.cos(angle),
          centerY + length * math.sin(angle),
        );

      canvas.drawPath(path, paint);
    }

    // Horizontal shimmer line (horizon light)
    if (shimmer > 0.5) {
      final horizonY = size.height * 0.25;
      final horizonPaint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..shader = LinearGradient(
          colors: [
            Colors.transparent,
            colors[0].withValues(alpha: 0.03 * (shimmer - 0.5) * 2),
            Colors.transparent,
          ],
        ).createShader(Rect.fromLTWH(0, horizonY, size.width, 1));

      canvas.drawLine(
        Offset(0, horizonY),
        Offset(size.width, horizonY),
        horizonPaint,
      );
    }
  }

  List<Color> _getLightColors() {
    switch (theme) {
      case BackgroundTheme.makkahDay:
      case BackgroundTheme.makkahNight:
        return [AppConstants.accentGold, AppConstants.accentGoldLight];
      case BackgroundTheme.madinahDay:
      case BackgroundTheme.madinahNight:
        return [AppConstants.primaryGreen, AppConstants.primaryGreenLight];
      default:
        return [AppConstants.accentGold, AppConstants.primaryGreen];
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return oldDelegate is _DivineLightPainter &&
        (oldDelegate.pulse != pulse || oldDelegate.shimmer != shimmer);
  }
}

/// 3D-like card wrapper with depth animation and tilt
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
  final Gradient? gradient;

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
    this.gradient,
  });

  @override
  State<IslamicCard3D> createState() => _IslamicCard3DState();
}

class _IslamicCard3DState extends State<IslamicCard3D>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  late Animation<double> _elevationAnimation;
  late Animation<double> _glowAnimation;
  Offset _hoverPosition = Offset.zero;
  bool _isHovered = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: widget.animationDuration,
      vsync: this,
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 1.025).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic),
    );
    _elevationAnimation = Tween<double>(begin: widget.elevation, end: widget.elevation * 3).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic),
    );
    _glowAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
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
    final primaryColor = widget.gradient != null ? null : theme.primaryColor;

    return MouseRegion(
      onEnter: _onEnter,
      onExit: _onExit,
      onHover: _onHover,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          final tiltX = _hoverPosition.dy * 0.1 * _controller.value;
          final tiltY = -_hoverPosition.dx * 0.1 * _controller.value;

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
                borderRadius: widget.borderRadius ?? BorderRadius.circular(24),
                boxShadow: [
                  // Main shadow
                  BoxShadow(
                    color: (isDark
                            ? Colors.black
                            : primaryColor?.withValues(alpha: 0.15) ?? Colors.grey.withValues(alpha: 0.15))
                        .withValues(alpha: 0.4 * _controller.value + 0.1),
                    blurRadius: _elevationAnimation.value,
                    offset: Offset(0, _elevationAnimation.value * 0.5),
                    spreadRadius: -4,
                  ),
                  // Colored glow shadow
                  BoxShadow(
                    color: (isDark
                            ? AppConstants.accentGold
                            : primaryColor ?? theme.primaryColor)
                        .withValues(alpha: 0.12 * _glowAnimation.value),
                    blurRadius: _elevationAnimation.value * 2,
                    offset: Offset(0, _elevationAnimation.value * 1.0),
                    spreadRadius: -6,
                  ),
                  // Inner highlight
                  BoxShadow(
                    color: Colors.white.withValues(alpha: isDark ? 0.02 : 0.1),
                    blurRadius: 4,
                    offset: const Offset(0, -2),
                    spreadRadius: -2,
                  ),
                ],
              ),
              child: Material(
                color: widget.color ?? theme.cardColor,
                borderRadius: widget.borderRadius ?? BorderRadius.circular(24),
                child: InkWell(
                  borderRadius: widget.borderRadius ?? BorderRadius.circular(24),
                  onTap: widget.onTap,
                  splashColor: (isDark ? AppConstants.accentGold : theme.primaryColor).withValues(alpha: 0.1),
                  highlightColor: (isDark ? AppConstants.accentGold : theme.primaryColor).withValues(alpha: 0.05),
                  child: Container(
                    decoration: widget.gradient != null
                        ? BoxDecoration(
                            gradient: widget.gradient,
                            borderRadius: widget.borderRadius ?? BorderRadius.circular(24),
                          )
                        : null,
                    child: Padding(
                      padding: widget.padding ?? const EdgeInsets.all(20),
                      child: widget.child,
                    ),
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

/// Animated floating action button with 3D entrance
class IslamicFAB3D extends StatefulWidget {
  final VoidCallback onPressed;
  final IconData icon;
  final String? label;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final bool isExtended;
  final Gradient? gradient;

  const IslamicFAB3D({
    super.key,
    required this.onPressed,
    required this.icon,
    this.label,
    this.backgroundColor,
    this.foregroundColor,
    this.isExtended = false,
    this.gradient,
  });

  @override
  State<IslamicFAB3D> createState() => _IslamicFAB3DState();
}

class _IslamicFAB3DState extends State<IslamicFAB3D>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  late Animation<double> _rotationAnimation;
  late Animation<double> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );
    _scaleAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.elasticOut),
    );
    _rotationAnimation = Tween<double>(begin: -0.2, end: 0.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutBack),
    );
    _slideAnimation = Tween<double>(begin: 100.0, end: 0.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic),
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
        elevation: 10,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      );
    } else {
      fab = Container(
        decoration: widget.gradient != null
            ? BoxDecoration(
                gradient: widget.gradient,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: (widget.gradient!.colors.first).withValues(alpha: 0.4),
                    blurRadius: 12,
                    offset: const Offset(0, 6),
                  ),
                ],
              )
            : null,
        child: FloatingActionButton(
          onPressed: widget.onPressed,
          backgroundColor: widget.gradient != null ? Colors.transparent : (widget.backgroundColor ?? theme.colorScheme.secondary),
          foregroundColor: widget.foregroundColor ?? Colors.black,
          elevation: widget.gradient != null ? 0 : 10,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          child: Icon(widget.icon),
        ),
      );
    }

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Transform.translate(
          offset: Offset(0, _slideAnimation.value),
          child: Transform.scale(
            scale: _scaleAnimation.value,
            child: Transform.rotate(
              angle: _rotationAnimation.value,
              child: fab,
            ),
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
            final slideTween = Tween<Offset>(
              begin: _getBeginOffset(direction),
              end: Offset.zero,
            ).chain(CurveTween(curve: Curves.easeInOutCubic));

            final rotationTween = Tween<double>(begin: 0.08, end: 0.0)
                .chain(CurveTween(curve: Curves.easeOutCubic));

            final scaleTween = Tween<double>(begin: 0.95, end: 1.0)
                .chain(CurveTween(curve: Curves.easeOutCubic));

            return AnimatedBuilder(
              animation: animation,
              builder: (context, child) {
                return Transform(
                  alignment: Alignment.center,
                  transform: Matrix4.identity()
                    ..setEntry(3, 2, 0.001)
                    ..rotateY(rotationTween.evaluate(animation))
                    ..scale(scaleTween.evaluate(animation)),
                  child: SlideTransition(
                    position: slideTween.animate(animation),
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

  static Offset _getBeginOffset(AxisDirection direction) {
    switch (direction) {
      case AxisDirection.left: return const Offset(1.0, 0.0);
      case AxisDirection.right: return const Offset(-1.0, 0.0);
      case AxisDirection.up: return const Offset(0.0, 1.0);
      case AxisDirection.down: return const Offset(0.0, -1.0);
    }
  }
}

/// Shimmer loading effect for cards
class IslamicShimmer extends StatefulWidget {
  final Widget child;
  final bool isLoading;
  final Duration duration;

  const IslamicShimmer({
    super.key,
    required this.child,
    required this.isLoading,
    this.duration = const Duration(milliseconds: 1500),
  });

  @override
  State<IslamicShimmer> createState() => _IslamicShimmerState();
}

class _IslamicShimmerState extends State<IslamicShimmer>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: widget.duration,
      vsync: this,
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.isLoading) return widget.child;

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final baseColor = isDark ? Colors.grey[800]! : Colors.grey[200]!;
    final highlightColor = isDark ? Colors.grey[700]! : Colors.grey[100]!;

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return ShaderMask(
          shaderCallback: (bounds) {
            return LinearGradient(
              begin: Alignment(-1.0 + 2 * _controller.value, 0),
              end: Alignment(1.0 + 2 * _controller.value, 0),
              colors: [baseColor, highlightColor, baseColor],
              stops: const [0.0, 0.5, 1.0],
            ).createShader(bounds);
          },
          child: widget.child,
        );
      },
    );
  }
}