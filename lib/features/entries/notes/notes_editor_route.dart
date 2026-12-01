import 'dart:ui';

import 'package:flutter/material.dart';

import '../../../core/theme/theme_context.dart';

class NotesEditorRoute<T> extends PageRoute<T> {
  NotesEditorRoute({required this.origin, required this.builder});

  static const _originRadius = 22.0;
  static const _contentFade = Interval(0.35, 1);

  final Rect origin;
  final WidgetBuilder builder;

  @override
  bool get opaque => false;

  @override
  bool get maintainState => true;

  @override
  Color? get barrierColor => null;

  @override
  String? get barrierLabel => null;

  @override
  Duration get transitionDuration => const Duration(milliseconds: 360);

  @override
  Duration get reverseTransitionDuration => const Duration(milliseconds: 280);

  @override
  Widget buildPage(BuildContext context, Animation<double> animation, Animation<double> secondaryAnimation) {
    return builder(context);
  }

  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    if (MediaQuery.disableAnimationsOf(context)) {
      return FadeTransition(opacity: animation, child: child);
    }

    final p = context.palette;
    final curved = CurvedAnimation(
      parent: animation,
      curve: Curves.easeInOutCubicEmphasized,
      reverseCurve: Curves.easeInOutCubicEmphasized.flipped,
    );

    return LayoutBuilder(
      builder: (context, constraints) => AnimatedBuilder(
        animation: curved,
        child: child,
        builder: (context, child) {
          final t = curved.value;
          final rect = Rect.lerp(origin, Offset.zero & constraints.biggest, t)!;

          return Stack(
            children: [
              Positioned.fromRect(
                rect: rect,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(lerpDouble(_originRadius, 0, t)!),
                  child: ColoredBox(
                    color: Color.lerp(p.card, p.background, t)!,
                    child: OverflowBox(
                      alignment: Alignment.topCenter,
                      minWidth: constraints.maxWidth,
                      maxWidth: constraints.maxWidth,
                      minHeight: constraints.maxHeight,
                      maxHeight: constraints.maxHeight,
                      child: Opacity(opacity: _contentFade.transform(t), child: child),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
