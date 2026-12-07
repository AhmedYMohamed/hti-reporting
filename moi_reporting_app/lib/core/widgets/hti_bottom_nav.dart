import 'package:flutter/material.dart';
import '../theme/app_tokens.dart';
import 'pressable.dart';

class HtiNavItem {
  final String label;
  final Widget icon;
  final Widget activeIcon;
  const HtiNavItem({required this.label, required this.icon, required this.activeIcon});
}

class HtiBottomNav extends StatelessWidget {
  final List<HtiNavItem> items;
  final int currentIndex;
  final ValueChanged<int> onTap;
  final VoidCallback? onFabTap;
  final Widget? fabIcon;

  const HtiBottomNav({
    super.key,
    required this.items,
    required this.currentIndex,
    required this.onTap,
    this.onFabTap,
    this.fabIcon,
  });

  @override
  Widget build(BuildContext context) {
    final hasFab = onFabTap != null && fabIcon != null && items.length == 4;
    return Container(
      height: AppTokens.bottomNav,
      decoration: const BoxDecoration(
        color: AppTokens.surface,
        border: Border(top: BorderSide(color: AppTokens.line)),
      ),
      padding: const EdgeInsets.only(top: AppTokens.s8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (int i = 0; i < items.length; i++) ...[
            if (hasFab && i == 2)
              Transform.translate(
                offset: const Offset(0, -AppTokens.s24),
                child: Pressable(
                  onTap: onFabTap,
                  haptic: true,
                  child: Container(
                    width: AppTokens.fab,
                    height: AppTokens.fab,
                    decoration: BoxDecoration(
                      gradient: AppTokens.primaryGradient,
                      shape: BoxShape.circle,
                      border: Border.all(color: AppTokens.bg, width: AppTokens.s4),
                      boxShadow: AppTokens.fabShadow,
                    ),
                    alignment: Alignment.center,
                    child: fabIcon,
                  ),
                ),
              ),
            _NavTab(
              item: items[i],
              active: currentIndex == i,
              onTap: () => onTap(i),
            ),
          ],
        ],
      ),
    );
  }
}

class _NavTab extends StatelessWidget {
  final HtiNavItem item;
  final bool active;
  final VoidCallback onTap;

  const _NavTab({required this.item, required this.active, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: onTap,
      child: SizedBox(
        width: 60,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            active ? item.activeIcon : item.icon,
            const SizedBox(height: AppTokens.s4),
            Text(
              item.label,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: active ? AppTokens.blue600 : AppTokens.textSecondary,
                    fontWeight: FontWeight.w600,
                  ),
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}
