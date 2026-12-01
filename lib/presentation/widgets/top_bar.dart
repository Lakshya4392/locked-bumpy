import 'package:flutter/material.dart';
import '../../core/theme/palette.dart';
import '../../domain/models/app_state.dart';
import '../sheets/care_sheets.dart';
import 'halloween_stickers.dart';
import 'spring_tap.dart';

/// Editorial, minimal Top Bar:
/// Left: Tinted Week/Age badge + 2-line milestone pill (no duplicate mini baby).
/// Right: Borderless frosted action capsule (Lamp, Pause, Menu) with clean spacing.
class TopBar extends StatelessWidget implements PreferredSizeWidget {
  const TopBar({super.key, required this.state});

  final AppState state;

  @override
  Size get preferredSize => const Size.fromHeight(64);

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final growth = state.currentGrowth;
    final topLabel = state.isNewMom
        ? growth.sizeLabel.toUpperCase()
        : 'WEEK ${state.currentWeek}';
    final bottomTitle = state.isNewMom ? state.babyDisplayName : growth.title;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
      child: Row(
        children: [
          // Left: Sleek Milestone Pill
          Expanded(
            child: Align(
              alignment: Alignment.centerLeft,
              child: SpringTap(
                pressedScale: 0.96,
                onTap: () => GrowthSheet.show(context, state),
                child: Container(
                  padding: const EdgeInsets.fromLTRB(16, 7, 16, 7),
                  decoration: BoxDecoration(
                    color: palette.paper.withValues(alpha: 0.94),
                    borderRadius: BorderRadius.circular(100),
                    border: palette.isHalloween
                        ? Border.all(
                            color: const Color(0xFFFFA85C).withValues(
                              alpha: 0.42,
                            ),
                            width: 1.2,
                          )
                        : null,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(
                          alpha: palette.isHalloween ? 0.24 : 0.06,
                        ),
                        blurRadius: 12,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Flexible(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              topLabel,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 9.5,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 0.6,
                                color: palette.inkSoft,
                                height: 1.1,
                              ),
                            ),
                            Text(
                              bottomTitle,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w800,
                                color: palette.ink,
                                height: 1.15,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (palette.isHalloween) ...[
                        const SizedBox(width: 8),
                        const CornerMiniPumpkin(size: 18),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),

          const SizedBox(width: 10),

          // Right: Clean Frosted Action Capsule (no harsh dividers)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 5),
            decoration: BoxDecoration(
              color: palette.paper.withValues(alpha: 0.94),
              borderRadius: BorderRadius.circular(100),
              border: palette.isHalloween
                  ? Border.all(
                      color: const Color(0xFFFFA85C).withValues(alpha: 0.42),
                      width: 1.2,
                    )
                  : null,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(
                    alpha: palette.isHalloween ? 0.24 : 0.06,
                  ),
                  blurRadius: 12,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _CapsuleIconButton(
                  label: state.isHalloween
                      ? 'Switch to Everyday mode'
                      : 'Switch to Halloween mode',
                  tooltip: state.isHalloween ? 'Everyday' : 'Halloween',
                  icon: state.isHalloween
                      ? Icons.wb_sunny_rounded
                      : Icons.nightlight_round,
                  iconColor: palette.moon,
                  bgTint: palette.moon.withValues(alpha: 0.14),
                  onTap: state.toggleMode,
                ),
                const SizedBox(width: 4),
                _CapsuleIconButton(
                  label: 'Pause app',
                  tooltip: 'Pause',
                  icon: Icons.pause_rounded,
                  iconColor: palette.inkSoft,
                  onTap: state.togglePause,
                ),
                const SizedBox(width: 2),
                _CapsuleIconButton(
                  label: 'Schedule and demo menu',
                  tooltip: 'Menu',
                  icon: Icons.more_horiz_rounded,
                  iconColor: palette.ink,
                  onTap: () => EditScheduleSheet.show(context, state),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CapsuleIconButton extends StatelessWidget {
  const _CapsuleIconButton({
    required this.label,
    required this.tooltip,
    required this.icon,
    required this.iconColor,
    required this.onTap,
    this.bgTint,
  });

  final String label;
  final String tooltip;
  final IconData icon;
  final Color iconColor;
  final VoidCallback onTap;
  final Color? bgTint;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      child: Tooltip(
        message: tooltip,
        child: SpringTap(
          onTap: onTap,
          child: Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: bgTint ?? Colors.transparent,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: iconColor, size: 18),
          ),
        ),
      ),
    );
  }
}
