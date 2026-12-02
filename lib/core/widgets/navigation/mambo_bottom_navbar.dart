//lib/core/widgets/navigation/mambo_bottom_navbar.dart
import 'package:flutter/material.dart';
import '../../theme/app_colors.dart';

class MamboBottomNavbar extends StatelessWidget {
  final int currentIndex; // 0 = Rekap, 1 = Home, 2 = Detail
  final ValueChanged<int> onTap;

  const MamboBottomNavbar({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final barBg = isDark ? const Color(0xFF26170D) : AppColors.brownDarkBase;
    final circleColor = AppColors.creamSurface;
    final iconColor = AppColors.brownPrimary;

    return Container(
      width: double.infinity,
      color: barBg,
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 68,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _NavCircleItem(
                icon: Icons.bar_chart_rounded,
                isActive: currentIndex == 0,
                circleColor: circleColor,
                iconColor: iconColor,
                onTap: () => onTap(0),
              ),
              _NavCircleItem(
                icon: Icons.home_rounded,
                isActive: currentIndex == 1,
                circleColor: circleColor,
                iconColor: iconColor,
                onTap: () => onTap(1),
              ),
              _NavCircleItem(
                icon: Icons.article_rounded,
                isActive: currentIndex == 2,
                circleColor: circleColor,
                iconColor: iconColor,
                onTap: () => onTap(2),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavCircleItem extends StatelessWidget {
  final IconData icon;
  final bool isActive;
  final Color circleColor;
  final Color iconColor;
  final VoidCallback onTap;

  const _NavCircleItem({
    required this.icon,
    required this.isActive,
    required this.circleColor,
    required this.iconColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final double outerSize = isActive ? 54.0 : 38.0;
    final double innerSize = isActive ? 42.0 : 38.0;
    final double iconSize = isActive ? 25.0 : 20.0;

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: SizedBox(
        width: 64,
        height: 64,
        child: Center(
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOutBack,
            width: outerSize,
            height: outerSize,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: isActive
                  ? Border.all(color: circleColor, width: 2.0)
                  : Border.all(color: Colors.transparent, width: 0),
            ),
            child: Center(
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                curve: Curves.easeOutBack,
                width: innerSize,
                height: innerSize,
                decoration: BoxDecoration(
                  color: circleColor,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  icon,
                  color: iconColor,
                  size: iconSize,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}