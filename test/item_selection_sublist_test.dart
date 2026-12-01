import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shopliist_pro/features/shopping_lists/data/services/list_file_handler.dart';
import 'package:shopliist_pro/features/shopping_lists/domain/models/shopping_item.dart';
import 'package:shopliist_pro/features/shopping_lists/domain/models/shopping_list.dart';
import 'package:shopliist_pro/features/shopping_lists/domain/repositories/shopping_list_repository.dart';
import 'package:shopliist_pro/features/shopping_lists/presentation/controllers/shopping_lists_controller.dart';
import 'package:shopliist_pro/features/shopping_lists/presentation/views/list_detail_screen.dart';
import 'package:shopliist_pro/features/shopping_lists/presentation/widgets/selection_action_bar.dart';

class _InMemoryShoppingListRepository implements ShoppingListRepository {
  final Map<String, ShoppingList> _lists = <String, ShoppingList>{};
  final Map<String, ShoppingItem> _items = <String, ShoppingItem>{};

  @override
  Future<List<ShoppingList>> getAllLists({bool includeArchived = false}) async {
    return _lists.values
        .where((ShoppingList l) => includeArchived || !l.isArchived)
        .map((ShoppingList l) {
          final List<ShoppingItem> listItems = _items.values
              .where((ShoppingItem i) => i.listId == l.id)
              .toList()
            ..sort((ShoppingItem a, ShoppingItem b) {
              final int comp = (a.isCompleted ? 1 : 0).compareTo(
                b.isCompleted ? 1 : 0,
              );
              if (comp != 0) return comp;
              return a.sortOrder.compareTo(b.sortOrder);
            });
          return l.copyWith(items: listItems);
        })
        .toList();
  }

  @override
  Future<ShoppingList?> getListById(String id) async {
    final List<ShoppingList> all = await getAllLists(includeArchived: true);
    final int idx = all.indexWhere((ShoppingList l) => l.id == id);
    return idx == -1 ? null : all[idx];
  }

  @override
  Future<void> saveList(ShoppingList list) async {
    _lists[list.id] = list.copyWith(items: const <ShoppingItem>[]);
    for (final ShoppingItem item in list.items) {
      _items[item.id] = item;
    }
  }

  @override
  Future<void> deleteList(String id) async {
    _lists.remove(id);
    _items.removeWhere((_, ShoppingItem i) => i.listId == id);
  }

  @override
  Future<void> togglePinList(String id) async {
    final ShoppingList? list = _lists[id];
    if (list != null) {
      _lists[id] = list.copyWith(isPinned: !list.isPinned);
    }
  }

  @override
  Future<void> setArchived(String id, bool isArchived) async {
    final ShoppingList? list = _lists[id];
    if (list != null) {
      _lists[id] = list.copyWith(isArchived: isArchived);
    }
  }

  @override
  Future<void> updateListNotes(String id, String? notes) async {
    final ShoppingList? list = _lists[id];
    if (list != null) {
      _lists[id] = list.copyWith(notes: notes, clearNotes: notes == null);
    }
  }

  @override
  Future<void> saveItem(ShoppingItem item) async {
    _items[item.id] = item;
  }

  @override
  Future<void> deleteItem(String id) async {
    _items.remove(id);
  }

  @override
  Future<void> toggleItemCompleted(String id, bool isCompleted) async {
    final ShoppingItem? item = _items[id];
    if (item != null) {
      _items[id] = item.copyWith(isCompleted: isCompleted);
    }
  }

  @override
  Future<void> updateItemAmount(String id, int amount) async {
    final ShoppingItem? item = _items[id];
    if (item != null) {
      _items[id] = item.copyWith(amount: amount);
    }
  }

  @override
  Future<void> updateItemPrice(String id, double? price) async {
    final ShoppingItem? item = _items[id];
    if (item != null) {
      _items[id] = item.copyWith(price: price, clearPrice: price == null);
    }
  }

  @override
  Future<List<String>> getProductSuggestions(
    String query, {
    int limit = 10,
  }) async => <String>[];

  @override
  String exportToMarkdown(ShoppingList list, {bool includeNotes = false}) {
    return ListFileHandler.exportToMarkdown(list, includeNotes: includeNotes);
  }

  @override
  String exportToCsv(ShoppingList list, {bool includeNotes = false}) {
    return ListFileHandler.exportToCsv(list, includeNotes: includeNotes);
  }

  @override
  ShoppingList importFromContent({
    required String filename,
    required String content,
  }) {
    return ListFileHandler.importFromContent(
      filename: filename,
      content: content,
    );
  }
}

void main() {
  late _InMemoryShoppingListRepository repository;
  late ShoppingListsController controller;
  late ShoppingList sourceList;

  setUp(() async {
    repository = _InMemoryShoppingListRepository();
    controller = ShoppingListsController(repository: repository);

    final DateTime now = DateTime(2026, 12, 1, 10, 0);
    sourceList = ShoppingList(
      id: 'list-source',
      title: 'Supermercado',
      colorIndex: 3,
      notes: 'Instrucciones de receta',
      createdAt: now,
      updatedAt: now,
      items: <ShoppingItem>[
        ShoppingItem(
          id: 'item-1',
          listId: 'list-source',
          name: 'Leche',
          quantity: '1 L',
          amount: 2,
          price: 1.50,
          isCompleted: false,
          sortOrder: 0,
          createdAt: now,
        ),
        ShoppingItem(
          id: 'item-2',
          listId: 'list-source',
          name: 'Pan Integral',
          amount: 1,
          price: 2.25,
          isCompleted: true,
          sortOrder: 1,
          createdAt: now,
        ),
        ShoppingItem(
          id: 'item-3',
          listId: 'list-source',
          name: 'Huevos',
          quantity: '12 uds',
          amount: 1,
          price: 4.00,
          isCompleted: false,
          sortOrder: 2,
          createdAt: now,
        ),
      ],
    );

    await repository.saveList(sourceList);
    await controller.loadLists();
  });

  group('ShoppingListsController Sublist & Copy Logic', () {
    test(
      'createSublistFromSelection creates independent copy with fresh UUIDs and preserves source list',
      () async {
        final ShoppingList sublist = await controller.createSublistFromSelection(
          sourceList: sourceList,
          selectedItemIds: <String>{'item-1', 'item-2'},
          title: 'Súper Express',
          includeNotes: true,
        );

        expect(sublist.id, isNot(equals(sourceList.id)));
        expect(sublist.title, equals('Súper Express'));
        expect(sublist.colorIndex, equals(sourceList.colorIndex));
        expect(sublist.notes, equals('Instrucciones de receta'));
        expect(sublist.items.length, equals(2));

        // Fresh UUIDs & reset completed state
        expect(sublist.items[0].id, isNot(equals('item-1')));
        expect(sublist.items[0].name, equals('Leche'));
        expect(sublist.items[0].amount, equals(2));
        expect(sublist.items[0].price, equals(1.50));
        expect(sublist.items[0].isCompleted, isFalse);

        expect(sublist.items[1].id, isNot(equals('item-2')));
        expect(sublist.items[1].name, equals('Pan Integral'));
        expect(sublist.items[1].isCompleted, isFalse);

        // Source list remains completely intact
        final ShoppingList reloadedSource = controller.lists.firstWhere(
          (ShoppingList l) => l.id == sourceList.id,
        );
        expect(reloadedSource.items.length, equals(3));
        expect(
          reloadedSource.items.any((ShoppingItem i) => i.id == 'item-1'),
          isTrue,
        );
        expect(
          reloadedSource.items.any(
            (ShoppingItem i) => i.id == 'item-2' && i.isCompleted,
          ),
          isTrue,
        );
      },
    );

    test(
      'createSublistFromSelection omits notes when includeNotes is false',
      () async {
        final ShoppingList sublist = await controller.createSublistFromSelection(
          sourceList: sourceList,
          selectedItemIds: <String>{'item-3'},
          title: '',
          includeNotes: false,
        );

        expect(sublist.title, equals('Supermercado (Sublista)'));
        expect(sublist.notes, isNull);
        expect(sublist.items.length, equals(1));
        expect(sublist.items.first.name, equals('Huevos'));
      },
    );

    test(
      'copyItemsToList appends cloned items to target list without altering source',
      () async {
        final ShoppingList target = await controller.createList(
          title: 'Lista Destino',
          colorIndex: 1,
        );
        await controller.addItem(target.id, 'Café');

        final int copied = await controller.copyItemsToList(
          sourceList: sourceList,
          selectedItemIds: <String>{'item-1', 'item-3'},
          targetListId: target.id,
        );

        expect(copied, equals(2));

        final ShoppingList updatedTarget = controller.lists.firstWhere(
          (ShoppingList l) => l.id == target.id,
        );
        expect(updatedTarget.items.length, equals(3));
        expect(
          updatedTarget.items.map((ShoppingItem i) => i.name).toList(),
          equals(<String>['Café', 'Leche', 'Huevos']),
        );
        // Ensure IDs do not collide with source IDs
        expect(
          updatedTarget.items.any((ShoppingItem i) => i.id == 'item-1'),
          isFalse,
        );
      },
    );

    test(
      'buildTransientSelectionList builds accurate subset and markdown total',
      () {
        final ShoppingList subset = controller.buildTransientSelectionList(
          sourceList: sourceList,
          selectedItemIds: <String>{'item-1', 'item-3'},
        );

        expect(subset.items.length, equals(2));
        // 2 * 1.50 + 1 * 4.00 = 7.00
        expect(subset.totalPrice, closeTo(7.00, 0.001));

        final String md = controller.exportToMarkdown(subset);
        expect(md, contains('Leche'));
        expect(md, contains('Huevos'));
        expect(md, isNot(contains('Pan Integral')));
        expect(md, contains('7.00'));
      },
    );
  });

  group('ListDetailScreen Multi-Selection UI', () {
    testWidgets(
      'long-press enters selection mode, toggles items, and creates sublist via dialog',
      (WidgetTester tester) async {
        await tester.pumpWidget(
          MaterialApp(
            home: ListDetailScreen(
              listId: sourceList.id,
              controller: controller,
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byType(SelectionActionBar), findsNothing);

        // Long-press on "Leche" to enter selection mode
        await tester.longPress(find.text('Leche'));
        await tester.pumpAndSettle();

        expect(find.text('1 seleccionado'), findsOneWidget);
        expect(find.byType(SelectionActionBar), findsOneWidget);

        // Tap on "Huevos" to add it to selection
        await tester.tap(find.text('Huevos'));
        await tester.pumpAndSettle();

        expect(find.text('2 seleccionados'), findsOneWidget);

        // Tap "Sublista" button
        await tester.tap(find.text('Sublista'));
        await tester.pumpAndSettle();

        expect(find.text('Crear Sublista'), findsOneWidget);
        expect(find.text('Incluir receta y notas'), findsOneWidget);

        // Confirm creating sublist
        await tester.tap(find.text('Crear sublista'));
        await tester.pumpAndSettle();

        // Exits selection mode and adds the new sublist
        expect(find.byType(SelectionActionBar), findsNothing);
        expect(controller.lists.length, equals(2));
        expect(
          controller.lists.any(
            (ShoppingList l) => l.title == 'Supermercado (Sublista)',
          ),
          isTrue,
        );
      },
    );
  });
}
