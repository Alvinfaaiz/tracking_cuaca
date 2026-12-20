import 'dart:ui';

import 'package:flutter/material.dart';

/// Frosted glass container implementing modern Glassmorphism:
/// backdrop blur, semi-transparent tinted fill, 1px luminous border, soft shadow,
/// and subtle hover micro-interaction.
class GlassContainer extends StatefulWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final double borderRadius;
  final double blurSigma;
  final double opacity;
  final double borderOpacity;
  final VoidCallback? onTap;
  final bool enableHover;
  final double? width;
  final double? height;

  const GlassContainer({
    super.key,
    required this.child,
    this.padding,
    this.margin,
    this.borderRadius = 24,
    this.blurSigma = 18,
    this.opacity = 0.14,
    this.borderOpacity = 0.22,
    this.onTap,
    this.enableHover = false,
    this.width,
    this.height,
  });

  @override
  State<GlassContainer> createState() => _GlassContainerState();
}

class _GlassContainerState extends State<GlassContainer> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(widget.borderRadius);
    final activeHover = (widget.enableHover || widget.onTap != null) && _hovered;

    Widget content = ClipRRect(
      borderRadius: radius,
      child: BackdropFilter(
        filter: ImageFilter.blur(
          sigmaX: widget.blurSigma,
          sigmaY: widget.blurSigma,
        ),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          width: widget.width,
          height: widget.height,
          padding: widget.padding ?? const EdgeInsets.all(20),
          decoration: BoxDecoration(
            borderRadius: radius,
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Colors.white.withValues(
                  alpha: activeHover ? widget.opacity + 0.06 : widget.opacity + 0.03,
                ),
                Colors.white.withValues(
                  alpha: activeHover ? widget.opacity : (widget.opacity - 0.04).clamp(0.05, 0.4),
                ),
              ],
            ),
            border: Border.all(
              color: Colors.white.withValues(
                alpha: activeHover ? (widget.borderOpacity + 0.14).clamp(0.0, 0.5) : widget.borderOpacity,
              ),
              width: 1,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: activeHover ? 0.24 : 0.16),
                blurRadius: activeHover ? 28 : 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: widget.child,
        ),
      ),
    );

    if (widget.onTap != null) {
      content = Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: radius,
          splashColor: Colors.white.withValues(alpha: 0.12),
          highlightColor: Colors.white.withValues(alpha: 0.06),
          onTap: widget.onTap,
          child: content,
        ),
      );
    }

    if (widget.enableHover || widget.onTap != null) {
      content = MouseRegion(
        cursor: widget.onTap != null
            ? SystemMouseCursors.click
            : SystemMouseCursors.basic,
        onEnter: (_) => setState(() => _hovered = true),
        onExit: (_) => setState(() => _hovered = false),
        child: AnimatedScale(
          scale: activeHover ? 1.012 : 1.0,
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOutCubic,
          child: content,
        ),
      );
    }

    if (widget.margin != null) {
      return Padding(padding: widget.margin!, child: content);
    }
    return content;
  }
}

