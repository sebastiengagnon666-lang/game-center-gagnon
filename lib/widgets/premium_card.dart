import 'package:flutter/material.dart';

/// Carte premium réutilisable — gradients, ombres, reflet, animation légère.
class PremiumCard extends StatefulWidget {
  final Widget child;
  final double width;
  final double height;
  final List<Color> colors;
  final BorderRadius? borderRadius;
  final VoidCallback? onTap;
  final bool selected;
  final double elevation;

  const PremiumCard({
    super.key,
    required this.child,
    this.width = 72,
    this.height = 100,
    this.colors = const [Color(0xFF2A2A3A), Color(0xFF1A1A28)],
    this.borderRadius,
    this.onTap,
    this.selected = false,
    this.elevation = 8,
  });

  @override
  State<PremiumCard> createState() => _PremiumCardState();
}

class _PremiumCardState extends State<PremiumCard> with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 120));
    _scale = Tween(begin: 1.0, end: 0.94).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOut));
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final radius = widget.borderRadius ?? BorderRadius.circular(14);
    final colors = widget.selected
        ? [const Color(0xFFFFD783), const Color(0xFFB8860B)]
        : widget.colors;

    return GestureDetector(
      onTapDown: (_) => _ctrl.forward(),
      onTapUp: (_) {
        _ctrl.reverse();
        widget.onTap?.call();
      },
      onTapCancel: () => _ctrl.reverse(),
      child: ScaleTransition(
        scale: _scale,
        child: Container(
          width: widget.width,
          height: widget.height,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: colors,
            ),
            borderRadius: radius,
            border: Border.all(
              color: widget.selected ? const Color(0xFFFFF3C4) : Colors.white.withOpacity(0.22),
              width: widget.selected ? 2 : 1.2,
            ),
            boxShadow: [
              BoxShadow(
                color: colors.last.withOpacity(0.45),
                blurRadius: widget.elevation,
                offset: const Offset(0, 6),
              ),
              BoxShadow(
                color: Colors.black.withOpacity(0.35),
                blurRadius: 4,
                offset: const Offset(2, 3),
              ),
            ],
          ),
          child: Stack(
            children: [
              // reflet haut
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                height: widget.height * 0.35,
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.only(
                      topLeft: radius.topLeft,
                      topRight: radius.topRight,
                    ),
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.white.withOpacity(0.22),
                        Colors.white.withOpacity(0.0),
                      ],
                    ),
                  ),
                ),
              ),
              Center(child: widget.child),
            ],
          ),
        ),
      ),
    );
  }
}

/// Fond sombre premium avec halo doré optionnel.
class PremiumBackground extends StatelessWidget {
  final Widget child;
  final bool glow;

  const PremiumBackground({super.key, required this.child, this.glow = true});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFF0E121C),
            Color(0xFF080A10),
            Color(0xFF0A0D14),
          ],
        ),
      ),
      child: Stack(
        children: [
          if (glow)
            Positioned(
              top: -80,
              right: -60,
              child: Container(
                width: 220,
                height: 220,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      const Color(0xFFFFD783).withOpacity(0.12),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
          if (glow)
            Positioned(
              bottom: -40,
              left: -40,
              child: Container(
                width: 180,
                height: 180,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      const Color(0xFF5C6BC0).withOpacity(0.1),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
          child,
        ],
      ),
    );
  }
}
