import 'package:flutter/widgets.dart';

/// Fades and slides [child] up while [intro] runs from [begin] to
/// `begin + 0.5`, so the sheet's parts appear one after another.
class ForceUpdateReveal extends StatelessWidget {
  const ForceUpdateReveal({
    super.key,
    required this.intro,
    required this.begin,
    required this.child,
  });

  final Animation<double> intro;
  final double begin;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final anim = CurvedAnimation(
      parent: intro,
      curve: Interval(
        begin,
        (begin + 0.5).clamp(0.0, 1.0),
        curve: Curves.easeOutCubic,
      ),
    );
    return FadeTransition(
      opacity: anim,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0, 0.15),
          end: Offset.zero,
        ).animate(anim),
        child: child,
      ),
    );
  }
}
