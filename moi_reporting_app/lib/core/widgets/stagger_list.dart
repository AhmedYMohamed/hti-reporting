import 'package:flutter/material.dart';
import '../theme/app_tokens.dart';

class StaggerList extends StatelessWidget {
  final List<Widget> children;
  const StaggerList({super.key, required this.children});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (int i = 0; i < children.length; i++)
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: 1),
            duration: AppMotion.d(context, AppMotion.base + (i.clamp(0, 8) * AppMotion.stagger)),
            curve: Curves.easeOut,
            builder: (context, val, child) => Opacity(
              opacity: val,
              child: Transform.translate(
                offset: Offset(0, (1 - val) * AppTokens.s8),
                child: child,
              ),
            ),
            child: children[i],
          ),
      ],
    );
  }
}
