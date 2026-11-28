import 'dart:ui';

import 'package:flutter/material.dart';

import '../core/app_theme.dart';

/// Wadah kaca buram (*frosted glass*) transparan untuk bilah mengambang,
/// panel hero, dan tombol overlay.
class GlassSurface extends StatelessWidget {
  const GlassSurface({
    required this.child,
    this.dark = false,
    this.borderRadius = const BorderRadius.all(Radius.circular(24)),
    this.blurSigma = 24,
    this.padding,
    this.tintColor,
    this.gradient,
    this.borderColor,
    this.shadows,
    super.key,
  });

  const GlassSurface.dark({
    required Widget child,
    BorderRadius borderRadius = const BorderRadius.all(Radius.circular(999)),
    double blurSigma = 24,
    EdgeInsetsGeometry? padding,
    Key? key,
  }) : this(
          child: child,
          dark: true,
          borderRadius: borderRadius,
          blurSigma: blurSigma,
          padding: padding,
          key: key,
        );

  const GlassSurface.light({
    required Widget child,
    BorderRadius borderRadius = const BorderRadius.all(Radius.circular(20)),
    double blurSigma = 22,
    EdgeInsetsGeometry? padding,
    Key? key,
  }) : this(
          child: child,
          dark: false,
          borderRadius: borderRadius,
          blurSigma: blurSigma,
          padding: padding,
          key: key,
        );

  final Widget child;
  final bool dark;
  final BorderRadius borderRadius;
  final double blurSigma;
  final EdgeInsetsGeometry? padding;
  final Color? tintColor;
  final Gradient? gradient;
  final Color? borderColor;
  final List<BoxShadow>? shadows;

  @override
  Widget build(BuildContext context) {
    final border = borderColor ?? (dark ? dockBorder : outline);
    final boxShadows = shadows ?? (dark ? dockShadows : cardShadows);

    final effectiveGradient = gradient ??
        (tintColor == null
            ? LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: dark
                    ? const [
                        Color(0xCC18191D),
                        Color(0xF218191D),
                      ]
                    : [
                        Colors.white.withValues(alpha: 0.72),
                        Colors.white.withValues(alpha: 0.42),
                      ],
              )
            : null);

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: borderRadius,
        boxShadow: boxShadows,
      ),
      child: ClipRRect(
        borderRadius: borderRadius,
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: blurSigma, sigmaY: blurSigma),
          child: Container(
            padding: padding,
            decoration: BoxDecoration(
              color: effectiveGradient == null ? tintColor : null,
              gradient: effectiveGradient,
              borderRadius: borderRadius,
              border: Border.all(color: border, width: 1.2),
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}

/// Tombol ikon kaca bulat dengan target sentuh minimal 48x48 dp.
class GlassIconButton extends StatelessWidget {
  const GlassIconButton({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.dark = false,
    super.key,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;
  final bool dark;

  @override
  Widget build(BuildContext context) {
    final iconColor = dark ? Colors.white : ink;

    return Tooltip(
      message: tooltip,
      child: GlassSurface(
        dark: dark,
        borderRadius: const BorderRadius.all(Radius.circular(999)),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onPressed,
            customBorder: const CircleBorder(),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
              child: Center(
                child: Icon(icon, size: 22, color: iconColor),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
