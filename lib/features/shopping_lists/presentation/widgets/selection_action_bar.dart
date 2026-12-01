import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/glass_card.dart';

/// Glassmorphic contextual action bar displayed at the bottom of [ListDetailScreen]
/// while multi-selection mode is active.
class SelectionActionBar extends StatelessWidget {
  final PastelPalette palette;
  final int selectedCount;
  final VoidCallback onCreateSublist;
  final VoidCallback onCopyToList;
  final VoidCallback onShareSelected;

  const SelectionActionBar({
    super.key,
    required this.palette,
    required this.selectedCount,
    required this.onCreateSublist,
    required this.onCopyToList,
    required this.onShareSelected,
  });

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color accentColor = palette.accentColor(isDark);
    final Color textColor = isDark
        ? AppColors.textPrimaryDark
        : AppColors.textPrimaryLight;
    final bool hasSelection = selectedCount > 0;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 8.0),
      child: GlassCard(
        padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 8.0),
        borderRadius: 22.0,
        backgroundColor: palette.backgroundColor(isDark),
        borderColor: palette.borderColor(isDark),
        child: Row(
          children: <Widget>[
            Expanded(
              child: _SelectionActionButton(
                icon: Icons.library_add_rounded,
                label: 'Sublista',
                accentColor: accentColor,
                textColor: textColor,
                enabled: hasSelection,
                onTap: onCreateSublist,
              ),
            ),
            const SizedBox(width: 6.0),
            Expanded(
              child: _SelectionActionButton(
                icon: Icons.playlist_add_rounded,
                label: 'A otra lista',
                accentColor: accentColor,
                textColor: textColor,
                enabled: hasSelection,
                onTap: onCopyToList,
              ),
            ),
            const SizedBox(width: 6.0),
            Expanded(
              child: _SelectionActionButton(
                icon: Icons.ios_share_rounded,
                label: 'Enviar',
                accentColor: accentColor,
                textColor: textColor,
                enabled: hasSelection,
                onTap: onShareSelected,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SelectionActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color accentColor;
  final Color textColor;
  final bool enabled;
  final VoidCallback onTap;

  const _SelectionActionButton({
    required this.icon,
    required this.label,
    required this.accentColor,
    required this.textColor,
    required this.enabled,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: enabled ? onTap : null,
        borderRadius: BorderRadius.circular(14.0),
        child: AnimatedOpacity(
          duration: const Duration(milliseconds: 150),
          opacity: enabled ? 1.0 : 0.40,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 9.0),
            decoration: BoxDecoration(
              color: enabled
                  ? accentColor.withValues(alpha: isDark ? 0.18 : 0.12)
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(14.0),
              border: Border.all(
                color: enabled
                    ? accentColor.withValues(alpha: isDark ? 0.35 : 0.24)
                    : Colors.transparent,
                width: 0.8,
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Icon(icon, size: 20.0, color: accentColor),
                const SizedBox(height: 3.0),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: textColor,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
