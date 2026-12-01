import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../core/theme/app_colors.dart';
import '../../domain/models/shopping_item.dart';

/// Interactive tile representing a single shopping item with instant checkbox toggling,
/// animated strike-through styling, integer quantity stepper with up/down arrows and manual input,
/// detail chip, multi-selection support, and swipe-to-delete dismissal.
class ShoppingItemTile extends StatelessWidget {
  final ShoppingItem item;
  final PastelPalette palette;
  final ValueChanged<bool> onToggleCompleted;
  final ValueChanged<int>? onAmountChanged;
  final ValueChanged<double?>? onPriceChanged;
  final VoidCallback onDelete;
  final bool isSelectionMode;
  final bool isSelected;
  final VoidCallback? onToggleSelect;
  final VoidCallback? onLongPress;

  const ShoppingItemTile({
    super.key,
    required this.item,
    required this.palette,
    required this.onToggleCompleted,
    this.onAmountChanged,
    this.onPriceChanged,
    required this.onDelete,
    this.isSelectionMode = false,
    this.isSelected = false,
    this.onToggleSelect,
    this.onLongPress,
  });

  Future<void> _showPriceInputDialog(
    BuildContext context,
    Color accentColor,
  ) async {
    final TextEditingController textController = TextEditingController(
      text: item.price != null ? item.price!.toStringAsFixed(2) : '',
    );

    final double? result = await showDialog<double?>(
      context: context,
      builder: (BuildContext ctx) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20.0),
          ),
          title: Text(
            'Precio unitario de "${item.name}"',
            style: const TextStyle(fontSize: 16.5, fontWeight: FontWeight.w700),
          ),
          content: SingleChildScrollView(
            child: TextField(
              controller: textController,
              autofocus: true,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(
                labelText: 'Precio unitario (\$)',
                hintText: 'Ej: 2.50',
                prefixText: '\$ ',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12.0),
                ),
              ),
              onSubmitted: (String val) {
                final String clean = val.trim().replaceAll(',', '.');
                if (clean.isEmpty) {
                  Navigator.of(ctx).pop(-1.0);
                } else {
                  final double? parsed = double.tryParse(clean);
                  Navigator.of(ctx).pop(parsed);
                }
              },
            ),
          ),
          actions: <Widget>[
            if (item.price != null)
              TextButton(
                style: TextButton.styleFrom(
                  foregroundColor: const Color(0xFFEF4444),
                ),
                onPressed: () => Navigator.of(ctx).pop(-1.0),
                child: const Text('Quitar precio'),
              ),
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(item.price),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: accentColor,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12.0),
                ),
              ),
              onPressed: () {
                final String clean =
                    textController.text.trim().replaceAll(',', '.');
                if (clean.isEmpty) {
                  Navigator.of(ctx).pop(-1.0);
                } else {
                  final double? parsed = double.tryParse(clean);
                  Navigator.of(ctx).pop(parsed);
                }
              },
              child: const Text('Guardar'),
            ),
          ],
        );
      },
    );

    if (result != null) {
      if (result == -1.0) {
        onPriceChanged?.call(null);
      } else if (result != item.price) {
        onPriceChanged?.call(result);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color accentColor = palette.accentColor(isDark);
    final Color textColor = isDark
        ? AppColors.textPrimaryDark
        : AppColors.textPrimaryLight;

    return Dismissible(
      key: Key('item_${item.id}'),
      direction: isSelectionMode
          ? DismissDirection.none
          : DismissDirection.endToStart,
      onDismissed: (_) => onDelete(),
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.symmetric(horizontal: 20.0),
        decoration: BoxDecoration(
          color: const Color(0xFFEF4444).withValues(alpha: 0.85),
          borderRadius: BorderRadius.circular(14.0),
        ),
        child: const Icon(
          Icons.delete_outline_rounded,
          color: Colors.white,
          size: 24,
        ),
      ),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: isSelectionMode ? onToggleSelect : null,
        onLongPress: !isSelectionMode && onLongPress != null
            ? () {
                HapticFeedback.mediumImpact();
                onLongPress!();
              }
            : null,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          margin: const EdgeInsets.symmetric(vertical: 3.5),
          padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 9.0),
          decoration: BoxDecoration(
            color: isSelectionMode && isSelected
                ? accentColor.withValues(alpha: isDark ? 0.22 : 0.14)
                : Colors.white.withValues(alpha: isDark ? 0.05 : 0.40),
            borderRadius: BorderRadius.circular(14.0),
            border: Border.all(
              color: isSelectionMode && isSelected
                  ? accentColor
                  : Colors.white.withValues(alpha: isDark ? 0.08 : 0.40),
              width: isSelectionMode && isSelected ? 1.5 : 0.8,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              // Top Row: Selection indicator or Checkbox, Name, and Delete Button
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: <Widget>[
                  if (isSelectionMode)
                    Padding(
                      padding: const EdgeInsets.all(6.0),
                      child: Icon(
                        isSelected
                            ? Icons.check_circle_rounded
                            : Icons.radio_button_unchecked_rounded,
                        size: 26.0,
                        color: isSelected
                            ? accentColor
                            : (isDark
                                      ? AppColors.textSecondaryDark
                                      : AppColors.textSecondaryLight)
                                  .withValues(alpha: 0.55),
                      ),
                    )
                  else
                    // Smooth custom Checkbox
                    Transform.scale(
                      scale: 1.15,
                      child: Checkbox(
                        value: item.isCompleted,
                        activeColor: accentColor,
                        checkColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(6.0),
                        ),
                        side: BorderSide(
                          color: item.isCompleted
                              ? accentColor
                              : (isDark
                                        ? AppColors.textSecondaryDark
                                        : AppColors.textSecondaryLight)
                                    .withValues(alpha: 0.5),
                          width: 1.5,
                        ),
                        onChanged: (bool? value) {
                          if (value != null) {
                            onToggleCompleted(value);
                          }
                        },
                      ),
                    ),
                  const SizedBox(width: 8.0),

                  // Item Name (expands across full remaining width)
                  Expanded(
                    child: Text(
                      item.name,
                      style: TextStyle(
                        fontSize: 16.0,
                        fontWeight: item.isCompleted
                            ? FontWeight.w500
                            : FontWeight.w700,
                        color: item.isCompleted
                            ? textColor.withValues(alpha: 0.45)
                            : textColor,
                        decoration: item.isCompleted
                            ? TextDecoration.lineThrough
                            : null,
                        decorationColor: textColor.withValues(alpha: 0.45),
                      ),
                    ),
                  ),

                  // Direct delete item button at top right (hidden while selecting)
                  if (!isSelectionMode)
                    IconButton(
                      icon: Icon(
                        Icons.close_rounded,
                        size: 17.0,
                        color: textColor.withValues(alpha: 0.35),
                      ),
                      visualDensity: VisualDensity.compact,
                      padding: const EdgeInsets.only(left: 4.0),
                      constraints: const BoxConstraints(
                        minWidth: 26.0,
                        minHeight: 26.0,
                      ),
                      tooltip: 'Eliminar producto',
                      onPressed: onDelete,
                    ),
                ],
              ),

              // Bottom Section: Stepper, Quantity/Unit, Price, and Subtotal in responsive Wrap
              AbsorbPointer(
                absorbing: isSelectionMode,
                child: Padding(
                  padding: const EdgeInsets.only(
                    left: 48.0,
                    top: 2.0,
                    bottom: 2.0,
                  ),
                  child: Wrap(
                    spacing: 8.0,
                    runSpacing: 6.0,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: <Widget>[
                      // Integer Stepper Counter
                      _ItemAmountStepper(
                        item: item,
                        accentColor: accentColor,
                        isDark: isDark,
                        onAmountChanged: onAmountChanged,
                      ),

                      // Free-text Detail / Unit Chip if available (e.g. "kg", "paquetes")
                      if (item.quantity != null && item.quantity!.isNotEmpty)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7.0,
                            vertical: 3.0,
                          ),
                          decoration: BoxDecoration(
                            color: accentColor.withValues(
                              alpha: isDark ? 0.20 : 0.12,
                            ),
                            borderRadius: BorderRadius.circular(8.0),
                            border: Border.all(
                              color: accentColor.withValues(
                                alpha: isDark ? 0.35 : 0.25,
                              ),
                              width: 0.8,
                            ),
                          ),
                          child: Text(
                            item.quantity!,
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                              color: accentColor,
                            ),
                          ),
                        ),

                      // Interactive Price Chip (Optional unit price)
                      InkWell(
                        onTap: !item.isCompleted
                            ? () => _showPriceInputDialog(context, accentColor)
                            : null,
                        borderRadius: BorderRadius.circular(8.0),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6.0,
                            vertical: 3.0,
                          ),
                          decoration: BoxDecoration(
                            color: item.price != null
                                ? accentColor.withValues(
                                    alpha: isDark ? 0.22 : 0.15,
                                  )
                                : Colors.white.withValues(
                                    alpha: isDark ? 0.08 : 0.40,
                                  ),
                            borderRadius: BorderRadius.circular(8.0),
                            border: Border.all(
                              color: item.price != null
                                  ? accentColor.withValues(
                                      alpha: isDark ? 0.45 : 0.35,
                                    )
                                  : (isDark
                                      ? AppColors.borderDark
                                      : AppColors.borderLight),
                              width: 0.8,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: <Widget>[
                              Icon(
                                Icons.attach_money_rounded,
                                size: 13.0,
                                color: item.price != null
                                    ? accentColor
                                    : textColor.withValues(alpha: 0.45),
                              ),
                              if (item.price != null)
                                Text(
                                  item.price!.toStringAsFixed(2),
                                  style: TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w800,
                                    color: accentColor,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),

                      // Subtotal calculation if amount > 1 and price != null
                      if (item.price != null && item.amount > 1)
                        Text(
                          '(\$${(item.price! * item.amount).toStringAsFixed(2)})',
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                            color: textColor.withValues(alpha: 0.55),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Stepper widget displaying integer quantity with up/down arrows and tap-to-type input.
class _ItemAmountStepper extends StatelessWidget {
  final ShoppingItem item;
  final Color accentColor;
  final bool isDark;
  final ValueChanged<int>? onAmountChanged;

  const _ItemAmountStepper({
    required this.item,
    required this.accentColor,
    required this.isDark,
    required this.onAmountChanged,
  });

  Future<void> _showManualInputDialog(BuildContext context) async {
    final TextEditingController textController = TextEditingController(
      text: '${item.amount}',
    );

    final int? result = await showDialog<int>(
      context: context,
      builder: (BuildContext ctx) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20.0),
          ),
          title: Text(
            'Cantidad para "${item.name}"',
            style: const TextStyle(fontSize: 16.5, fontWeight: FontWeight.w700),
          ),
          content: SingleChildScrollView(
            child: TextField(
              controller: textController,
              autofocus: true,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: 'Cantidad entera',
                hintText: 'Ej: 1, 3, 12',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12.0),
                ),
              ),
              onSubmitted: (String val) {
                final int? parsed = int.tryParse(val.trim());
                Navigator.of(
                  ctx,
                ).pop(parsed != null ? ShoppingItem.clampAmount(parsed) : null);
              },
            ),
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(null),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: accentColor,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12.0),
                ),
              ),
              onPressed: () {
                final int? parsed = int.tryParse(textController.text.trim());
                Navigator.of(
                  ctx,
                ).pop(parsed != null ? ShoppingItem.clampAmount(parsed) : null);
              },
              child: const Text('Guardar'),
            ),
          ],
        );
      },
    );

    if (result != null && result != item.amount) {
      onAmountChanged?.call(result);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool canDecrease =
        item.amount > ShoppingItem.minAmount && !item.isCompleted;
    final bool canIncrease =
        item.amount < ShoppingItem.maxAmount && !item.isCompleted;

    return Container(
      decoration: BoxDecoration(
        color: accentColor.withValues(alpha: isDark ? 0.15 : 0.09),
        borderRadius: BorderRadius.circular(12.0),
        border: Border.all(
          color: accentColor.withValues(alpha: isDark ? 0.28 : 0.20),
          width: 0.8,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          // Down arrow (decrease amount)
          InkWell(
            onTap: canDecrease
                ? () => onAmountChanged?.call(item.amount - 1)
                : null,
            borderRadius: const BorderRadius.horizontal(
              left: Radius.circular(12.0),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 7.0,
                vertical: 5.0,
              ),
              child: Icon(
                Icons.keyboard_arrow_down_rounded,
                size: 22.0,
                color: canDecrease
                    ? accentColor
                    : accentColor.withValues(alpha: 0.25),
              ),
            ),
          ),

          // Tappable count (opens direct number keyboard input)
          InkWell(
            onTap: !item.isCompleted
                ? () => _showManualInputDialog(context)
                : null,
            borderRadius: BorderRadius.circular(6.0),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 6.0,
                vertical: 4.0,
              ),
              child: Text(
                '${item.amount}',
                style: TextStyle(
                  fontSize: 15.0,
                  fontWeight: FontWeight.w800,
                  color: item.isCompleted
                      ? accentColor.withValues(alpha: 0.45)
                      : accentColor,
                ),
              ),
            ),
          ),

          // Up arrow (increase amount)
          InkWell(
            onTap: canIncrease
                ? () => onAmountChanged?.call(item.amount + 1)
                : null,
            borderRadius: const BorderRadius.horizontal(
              right: Radius.circular(12.0),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 7.0,
                vertical: 5.0,
              ),
              child: Icon(
                Icons.keyboard_arrow_up_rounded,
                size: 22.0,
                color: canIncrease
                    ? accentColor
                    : accentColor.withValues(alpha: 0.25),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
