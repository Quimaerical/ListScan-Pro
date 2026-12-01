import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/glass_card.dart';
import '../../domain/models/shopping_list.dart';

/// Modal bottom sheet allowing the user to pick an existing active shopping list
/// to receive a copy of the selected items.
class CopyToListSheet extends StatelessWidget {
  final List<ShoppingList> availableLists;
  final int selectedCount;
  final VoidCallback onCreateSublistFallback;

  const CopyToListSheet({
    super.key,
    required this.availableLists,
    required this.selectedCount,
    required this.onCreateSublistFallback,
  });

  static Future<ShoppingList?> show({
    required BuildContext context,
    required List<ShoppingList> availableLists,
    required int selectedCount,
    required VoidCallback onCreateSublistFallback,
  }) {
    return showModalBottomSheet<ShoppingList>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (BuildContext ctx) => CopyToListSheet(
        availableLists: availableLists,
        selectedCount: selectedCount,
        onCreateSublistFallback: onCreateSublistFallback,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color textColor = isDark
        ? AppColors.textPrimaryDark
        : AppColors.textPrimaryLight;
    final Color secColor = isDark
        ? AppColors.textSecondaryDark
        : AppColors.textSecondaryLight;
    final double maxSheetHeight = MediaQuery.sizeOf(context).height * 0.65;

    return Padding(
      padding: EdgeInsets.only(
        left: 16.0,
        right: 16.0,
        bottom: MediaQuery.viewInsetsOf(context).bottom + 24.0,
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: maxSheetHeight),
        child: GlassCard(
          borderRadius: 24.0,
          padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 20.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Center(
                child: Container(
                  width: 40.0,
                  height: 4.5,
                  decoration: BoxDecoration(
                    color: (isDark ? Colors.white : Colors.black).withValues(
                      alpha: 0.2,
                    ),
                    borderRadius: BorderRadius.circular(10.0),
                  ),
                ),
              ),
              const SizedBox(height: 16.0),
              Text(
                'Enviar a otra lista',
                style: TextStyle(
                  fontSize: 18.0,
                  fontWeight: FontWeight.w700,
                  color: textColor,
                ),
              ),
              const SizedBox(height: 4.0),
              Text(
                'Se copiarán $selectedCount ${selectedCount == 1 ? 'elemento' : 'elementos'} sin modificar la lista original.',
                style: TextStyle(fontSize: 13.0, color: secColor),
              ),
              const SizedBox(height: 16.0),
              if (availableLists.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 16.0),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Icon(
                        Icons.playlist_add_rounded,
                        size: 40.0,
                        color: secColor.withValues(alpha: 0.6),
                      ),
                      const SizedBox(height: 10.0),
                      Text(
                        'No tienes otras listas activas.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w600,
                          color: textColor,
                        ),
                      ),
                      const SizedBox(height: 14.0),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton.icon(
                          style: FilledButton.styleFrom(
                            backgroundColor: AppColors.primaryMint,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14.0),
                            ),
                            padding: const EdgeInsets.symmetric(vertical: 12.0),
                          ),
                          onPressed: () {
                            Navigator.of(context).pop(null);
                            onCreateSublistFallback();
                          },
                          icon: const Icon(Icons.library_add_rounded, size: 18),
                          label: const Text(
                            'Crear nueva sublista en su lugar',
                            style: TextStyle(fontWeight: FontWeight.w700),
                          ),
                        ),
                      ),
                    ],
                  ),
                )
              else
                Flexible(
                  child: ListView.separated(
                    shrinkWrap: true,
                    itemCount: availableLists.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 8.0),
                    itemBuilder: (BuildContext ctx, int index) {
                      final ShoppingList target = availableLists[index];
                      final PastelPalette targetPalette = AppColors.getPalette(
                        target.colorIndex,
                      );
                      final Color targetAccent = targetPalette.accentColor(
                        isDark,
                      );

                      return Material(
                        color: Colors.transparent,
                        child: InkWell(
                          onTap: () => Navigator.of(ctx).pop(target),
                          borderRadius: BorderRadius.circular(14.0),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14.0,
                              vertical: 12.0,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(
                                alpha: isDark ? 0.05 : 0.50,
                              ),
                              borderRadius: BorderRadius.circular(14.0),
                              border: Border.all(
                                color: Colors.white.withValues(
                                  alpha: isDark ? 0.08 : 0.40,
                                ),
                              ),
                            ),
                            child: Row(
                              children: <Widget>[
                                Container(
                                  width: 14.0,
                                  height: 14.0,
                                  decoration: BoxDecoration(
                                    color: targetAccent,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                const SizedBox(width: 12.0),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: <Widget>[
                                      Text(
                                        target.title,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: 15.0,
                                          fontWeight: FontWeight.w600,
                                          color: textColor,
                                        ),
                                      ),
                                      Text(
                                        '${target.totalCount} ${target.totalCount == 1 ? 'producto' : 'productos'}',
                                        style: TextStyle(
                                          fontSize: 12.0,
                                          color: secColor,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Icon(
                                  Icons.chevron_right_rounded,
                                  color: secColor.withValues(alpha: 0.6),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
