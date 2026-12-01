import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../domain/models/shopping_item.dart';
import '../../domain/models/shopping_list.dart';

/// User configuration returned by [CreateSublistDialog].
class CreateSublistConfig {
  final String title;
  final bool includeNotes;

  const CreateSublistConfig({
    required this.title,
    required this.includeNotes,
  });
}

/// Dialog allowing the user to name a new sublist copied from selected items
/// and optionally include the source list's recipe/notes.
class CreateSublistDialog extends StatefulWidget {
  final ShoppingList sourceList;
  final List<ShoppingItem> selectedItems;
  final PastelPalette palette;

  const CreateSublistDialog({
    super.key,
    required this.sourceList,
    required this.selectedItems,
    required this.palette,
  });

  static Future<CreateSublistConfig?> show({
    required BuildContext context,
    required ShoppingList sourceList,
    required List<ShoppingItem> selectedItems,
    required PastelPalette palette,
  }) {
    return showDialog<CreateSublistConfig>(
      context: context,
      builder: (BuildContext ctx) => CreateSublistDialog(
        sourceList: sourceList,
        selectedItems: selectedItems,
        palette: palette,
      ),
    );
  }

  @override
  State<CreateSublistDialog> createState() => _CreateSublistDialogState();
}

class _CreateSublistDialogState extends State<CreateSublistDialog> {
  late final TextEditingController _titleController;
  bool _includeNotes = false;

  @override
  void initState() {
    super.initState();
    final String suggested = '${widget.sourceList.title} (Sublista)';
    _titleController = TextEditingController(text: suggested);
  }

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  void _submit() {
    final String title = _titleController.text.trim();
    Navigator.of(context).pop(
      CreateSublistConfig(
        title: title.isEmpty ? '${widget.sourceList.title} (Sublista)' : title,
        includeNotes: _includeNotes,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color accentColor = widget.palette.accentColor(isDark);
    final Color secColor = isDark
        ? AppColors.textSecondaryDark
        : AppColors.textSecondaryLight;

    final List<ShoppingItem> products = widget.selectedItems
        .where((ShoppingItem item) => !item.isSeparator)
        .toList();
    final double subtotal = products.fold<double>(
      0.0,
      (double acc, ShoppingItem item) => acc + (item.totalLinePrice ?? 0.0),
    );
    final bool hasPrices = products.any((ShoppingItem item) => item.price != null);

    return AlertDialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20.0),
      ),
      title: const Text(
        'Crear Sublista',
        style: TextStyle(fontSize: 18.0, fontWeight: FontWeight.w700),
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            // Summary pill
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 10.0,
                vertical: 6.0,
              ),
              decoration: BoxDecoration(
                color: accentColor.withValues(alpha: isDark ? 0.18 : 0.12),
                borderRadius: BorderRadius.circular(10.0),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Icon(
                    Icons.library_add_check_rounded,
                    size: 16.0,
                    color: accentColor,
                  ),
                  const SizedBox(width: 6.0),
                  Flexible(
                    child: Text(
                      hasPrices
                          ? '${products.length} productos • \$${subtotal.toStringAsFixed(2)}'
                          : '${products.length} ${products.length == 1 ? 'producto seleccionado' : 'productos seleccionados'}',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: accentColor,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14.0),

            // Editable title field
            TextField(
              controller: _titleController,
              autofocus: true,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                labelText: 'Nombre de la sublista',
                hintText: 'Ej: Súper Express',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12.0),
                ),
                suffixIcon: IconButton(
                  tooltip: 'Limpiar',
                  icon: const Icon(Icons.clear_rounded, size: 18.0),
                  onPressed: () => _titleController.clear(),
                ),
              ),
              onSubmitted: (_) => _submit(),
            ),
            const SizedBox(height: 8.0),
            Text(
              'Se copiará el color de la lista original con los elementos seleccionados como pendientes.',
              style: TextStyle(fontSize: 12.0, color: secColor, height: 1.35),
            ),

            // Optional recipe/notes switch
            if (widget.sourceList.hasNotes) ...<Widget>[
              const SizedBox(height: 10.0),
              SwitchListTile.adaptive(
                contentPadding: EdgeInsets.zero,
                value: _includeNotes,
                activeTrackColor: accentColor,
                onChanged: (bool value) {
                  setState(() {
                    _includeNotes = value;
                  });
                },
                title: const Text(
                  'Incluir receta y notas',
                  style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600),
                ),
                subtitle: Text(
                  'Copiar también las instrucciones de la lista original.',
                  style: TextStyle(fontSize: 11.5, color: secColor),
                ),
              ),
            ],
          ],
        ),
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(context).pop(null),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: accentColor,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12.0),
            ),
          ),
          onPressed: _submit,
          child: const Text('Crear sublista'),
        ),
      ],
    );
  }
}
