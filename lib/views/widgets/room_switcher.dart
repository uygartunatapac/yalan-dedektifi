import 'package:flutter/material.dart';

import '../../core/constants/app_theme.dart';

class RoomTab {
  final String emoji;
  final String label;
  final int? stress;
  final bool hasNotification;

  const RoomTab({
    required this.emoji,
    required this.label,
    this.stress,
    this.hasNotification = false,
  });
}

class RoomSwitcher extends StatelessWidget {
  final List<RoomTab> tabs;
  final int activeIndex;
  final ValueChanged<int> onTap;

  const RoomSwitcher({
    super.key,
    required this.tabs,
    required this.activeIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 48,
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFF161B22),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF2D333B)),
      ),
      child: Row(
        children: List.generate(tabs.length, (i) {
          final tab = tabs[i];
          final isActive = i == activeIndex;
          return Expanded(
            child: Semantics(
              label: '${tab.label}${tab.stress != null ? " ${tab.stress}%" : ""}',
              selected: isActive,
              button: true,
              child: GestureDetector(
              onTap: () => onTap(i),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                margin: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: isActive
                      ? AppTheme.policeBlue.withValues(alpha: 0.2)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(8),
                  border: isActive
                      ? Border.all(
                          color: AppTheme.policeBlue.withValues(alpha: 0.4),
                        )
                      : null,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(tab.emoji, style: const TextStyle(fontSize: 16)),
                    const SizedBox(width: 4),
                    Flexible(
                      child: Text(
                        tab.label,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight:
                              isActive ? FontWeight.w700 : FontWeight.w500,
                          color: isActive
                              ? Colors.white
                              : Colors.grey.shade500,
                        ),
                      ),
                    ),
                    if (tab.stress != null) ...[
                      const SizedBox(width: 4),
                      _stressIndicator(tab.stress!),
                    ],
                  ],
                ),
              ),
            ),
            ),
          );
        }),
      ),
    );
  }

  Widget _stressIndicator(int stress) {
    final color = stress > 60
        ? AppTheme.warningRed
        : stress > 30
            ? AppTheme.stressOrange
            : AppTheme.successGreen;
    return Container(
      width: 8,
      height: 8,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
      ),
    );
  }
}
