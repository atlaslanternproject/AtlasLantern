// Q11-5 (09/12/2026) — BAGLIORE della classe al tocco dei pulsanti principali
// (Elevated, Filled e Outlined): un alone del colore della classe che parte dal bordo,
// entra nel pulsante e sfuma in 500 ms (modello StileWarlock). Flutter taglia il
// disegno del tocco alla forma del pulsante: per questo l'alone sta DENTRO il bordo.
// Solo con gli stili delle classi tranne il Bardo (atlas_interaction_theme.dart).
// Con "Riduci animazioni" (Aspetto o dispositivo) niente bagliore: solo il tocco normale.
// Se è troppo forte o lento: _spread, _duration, _alpha qui sotto.
import 'package:flutter/material.dart';

const Duration _duration = Duration(milliseconds: 500);
const double _spread = 14;
const double _alpha = .55;

/// Fabbrica del bagliore (va in ButtonStyle.splashFactory).
class ClassGlowSplashFactory extends InteractiveInkFeatureFactory {
  const ClassGlowSplashFactory({required this.glow, this.reduceMotion = false});

  /// Colore del bagliore (accento della classe nel tema).
  final Color glow;

  /// true = "Riduci animazioni" scelto in Aspetto.
  final bool reduceMotion;

  @override
  InteractiveInkFeature create({
    required MaterialInkController controller,
    required RenderBox referenceBox,
    required Offset position,
    required Color color,
    required TextDirection textDirection,
    bool containedInkWell = false,
    RectCallback? rectCallback,
    BorderRadius? borderRadius,
    ShapeBorder? customBorder,
    double? radius,
    VoidCallback? onRemoved,
  }) {
    final still = reduceMotion ||
        WidgetsBinding.instance.platformDispatcher.accessibilityFeatures.disableAnimations;
    if (still) {
      return InkRipple.splashFactory.create(
        controller: controller,
        referenceBox: referenceBox,
        position: position,
        color: color,
        textDirection: textDirection,
        containedInkWell: containedInkWell,
        rectCallback: rectCallback,
        borderRadius: borderRadius,
        customBorder: customBorder,
        radius: radius,
        onRemoved: onRemoved,
      );
    }
    return _ClassGlow(
      controller: controller,
      referenceBox: referenceBox,
      color: glow,
      borderRadius: borderRadius ?? BorderRadius.zero,
      shape: customBorder,
      onRemoved: onRemoved,
    );
  }
}

class _ClassGlow extends InteractiveInkFeature {
  _ClassGlow({
    required super.controller,
    required super.referenceBox,
    required super.color,
    required this.borderRadius,
    required this.shape,
    super.onRemoved,
  }) {
    _anim = AnimationController(duration: _duration, vsync: controller.vsync)
      ..addListener(controller.markNeedsPaint)
      ..addStatusListener((s) {
        if (s == AnimationStatus.completed) dispose();
      })
      ..forward();
    controller.addInkFeature(this);
  }

  final BorderRadius borderRadius;

  /// Forma del pulsante (es. a pillola): l'alone ne segue il contorno.
  final ShapeBorder? shape;
  late final AnimationController _anim;

  // Il bagliore parte al tocco e finisce da solo: conferma e annulla non cambiano nulla.
  @override
  void confirm() {}

  @override
  void cancel() {}

  @override
  void dispose() {
    _anim.dispose();
    super.dispose();
  }

  @override
  void paintFeature(Canvas canvas, Matrix4 transform) {
    final t = Curves.easeOut.transform(_anim.value);
    final rect = Offset.zero & referenceBox.size;
    final paint = Paint()
      ..color = color.withValues(alpha: _alpha * (1 - t))
      ..maskFilter = MaskFilter.blur(BlurStyle.inner, 2 + _spread * t);
    canvas.save();
    canvas.transform(transform.storage);
    final outline = shape?.getOuterPath(rect) ??
        (Path()..addRRect(borderRadius.resolve(TextDirection.ltr).toRRect(rect)));
    canvas.drawPath(outline, paint);
    canvas.restore();
  }
}
