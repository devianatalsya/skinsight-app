import 'dart:ui';

import 'package:flutter/material.dart';
<<<<<<< HEAD
=======

>>>>>>> 8e6333fa1c3dab72e23dd3cec77534c16d2e5999
import '../../core/constants/app_colors.dart';

class BottomNavItem {
  final IconData icon;
  final IconData activeIcon;

  const BottomNavItem({required this.icon, required this.activeIcon});
}

class FloatingNavBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;

  const FloatingNavBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  static const _items = [
    BottomNavItem(icon: Icons.home_outlined, activeIcon: Icons.home_rounded),
    BottomNavItem(
      icon: Icons.document_scanner_outlined,
      activeIcon: Icons.document_scanner_rounded,
    ),
    BottomNavItem(
      icon: Icons.history_outlined,
      activeIcon: Icons.history_rounded,
    ),
    BottomNavItem(
      icon: Icons.help_outline_rounded,
      activeIcon: Icons.help_rounded,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
          child: Container(
            height: 64,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: AppColors.white.withValues(alpha: 0.7),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: AppColors.stone200.withValues(alpha: 0.6),
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.06),
                  blurRadius: 24,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Row(
<<<<<<< HEAD
              children: [
                ...List.generate(_items.length, (index) {
                  final item = _items[index];
                  final isActive = index == currentIndex;
                  return Expanded(
                    child: Semantics(
                      label: item.label,
                      button: true,
                      selected: isActive,
                      child: GestureDetector(
                        onTap: () => onTap(index),
                        behavior: HitTestBehavior.opaque,
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          margin: const EdgeInsets.symmetric(
                              horizontal: 4, vertical: 8),
                          decoration: BoxDecoration(
                            color: isActive
                                ? AppColors.darkText
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Center(
                            child: Icon(
                              isActive ? item.activeIcon : item.icon,
                              color: isActive
                                  ? AppColors.white
                                  : AppColors.mutedText,
                              size: 20,
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                }),
              ],
=======
              children: List.generate(_items.length, (index) {
                final item = _items[index];
                final isActive = index == currentIndex;
                return Expanded(
                  child: GestureDetector(
                    onTap: () => onTap(index),
                    behavior: HitTestBehavior.opaque,
                    child: Container(
                      margin: const EdgeInsets.symmetric(
                        horizontal: 2,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: isActive
                            ? AppColors.darkText
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Center(
                        child: Icon(
                          isActive ? item.activeIcon : item.icon,
                          color: isActive
                              ? AppColors.white
                              : AppColors.mutedText,
                          size: 20,
                        ),
                      ),
                    ),
                  ),
                );
              }),
>>>>>>> 8e6333fa1c3dab72e23dd3cec77534c16d2e5999
            ),
          ),
        ),
      ),
    );
  }
}
