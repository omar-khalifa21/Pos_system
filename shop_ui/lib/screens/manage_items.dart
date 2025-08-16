import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:shop_ui/models/item_model.dart';
import 'package:shop_ui/widgets/app_drawer.dart';
import 'package:shop_ui/db/db_helper.dart';

class ManageItems extends StatefulWidget {
  const ManageItems({super.key});

  @override
  State<ManageItems> createState() => _ManageItemsState();
}

class _ManageItemsState extends State<ManageItems> {
  List<Item> items = [];
  String? _loadingError;

  @override
  void initState() {
    super.initState();
    _loadItems();
  }

  Future<void> _loadItems() async {
    try {
      final loadedItems = await DBHelper.instance.getAllItems();
      setState(() {
        items = loadedItems;
        _loadingError = null;
      });
    } catch (e) {
      setState(() => _loadingError = 'failed_to_load_items'.tr(args: [e.toString()]));
    }
  }

  void _toggleLanguage() {
    final current = context.locale;
    context.setLocale(current.languageCode == 'en' ? const Locale('ar') : const Locale('en'));
  }

  void _addItem() async {
    final newItem = await showDialog<Item>(
      context: context,
      builder: (context) => const _ItemDialog(),
    );
    if (newItem != null) {
      final exists = items.any((i) => i.name == newItem.name);
      if (exists) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('item_already_exists'.tr())),
        );
        return;
      }
      try {
        await DBHelper.instance.insertItem(newItem);
        _loadItems();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('item_added_successfully'.tr())),
        );
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('failed_to_add_item'.tr(args: [e.toString()]))),
        );
      }
    }
  }

  void _editItem(int index) async {
    final updatedItem = await showDialog<Item>(
      context: context,
      builder: (context) => _ItemDialog(item: items[index]),
    );
    if (updatedItem != null) {
      await DBHelper.instance.updateItem(updatedItem);
      _loadItems();
    }
  }

  void _deleteItem(int index) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('delete_item'.tr()),
        content: Text('confirm_delete_item'.tr()),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text('cancel'.tr())),
          TextButton(onPressed: () => Navigator.pop(context, true), child: Text('delete'.tr())),
        ],
      ),
    );

    if (confirmed == true) {
      await DBHelper.instance.deleteItem(items[index].id);
      _loadItems();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        backgroundColor: Colors.pinkAccent,
        title: Text(
          'manage_items'.tr(),
          style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.language, color: Colors.white),
            onPressed: _toggleLanguage,
          ),
        ],
      ),
      drawer: const AppDrawer(),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.pinkAccent,
        onPressed: _addItem,
        child: const Icon(Icons.add),
      ),
      body: Stack(
        children: [
          SizedBox.expand(
            child: Image.asset('assets/images/background2.jpg', fit: BoxFit.cover),
          ),
          if (_loadingError != null)
            Center(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.red.shade100,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.error, color: Colors.red),
                      const SizedBox(width: 8),
                      Expanded(child: Text(_loadingError!)),
                    ],
                  ),
                ),
              ),
            )
          else if (items.isEmpty)
            Center(child: Text('no_items_found'.tr(), style: const TextStyle(fontSize: 18)))
          else
            Center(
              child: Container(
                margin: const EdgeInsets.all(20),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.95),
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black26,
                      blurRadius: 8,
                      offset: Offset(0, 4),
                    ),
                  ],
                ),
                child: SingleChildScrollView(
                  scrollDirection: Axis.vertical,
                  child: DataTable(
                    columns: [
                      DataColumn(label: Row(children: [Icon(Icons.inventory, color: Colors.pinkAccent), SizedBox(width: 6), Text('item_name'.tr())])),
                      DataColumn(label: Row(children: [Icon(Icons.code, color: Colors.pinkAccent), SizedBox(width: 6), Text('id'.tr())])),
                      DataColumn(label: Row(children: [Icon(Icons.attach_money, color: Colors.pinkAccent), SizedBox(width: 6), Text('price'.tr())])),
                      DataColumn(label: Text('')),
                    ],
                    rows: List.generate(items.length, (index) {
                      final item = items[index];
                      return DataRow(cells: [
                        DataCell(Text(item.name)),
                        DataCell(Text(item.id.toString())),
                        DataCell(Text('EGP ${item.price.toStringAsFixed(2)}')),
                        DataCell(Row(
                          children: [
                            IconButton(icon: Icon(Icons.edit, color: Colors.blue), onPressed: () => _editItem(index)),
                            IconButton(icon: Icon(Icons.delete, color: Colors.red), onPressed: () => _deleteItem(index)),
                          ],
                        )),
                      ]);
                    }),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _ItemDialog extends StatefulWidget {
  final Item? item;
  const _ItemDialog({this.item});

  @override
  State<_ItemDialog> createState() => _ItemDialogState();
}

class _ItemDialogState extends State<_ItemDialog> {
  late final TextEditingController nameController;
  late final TextEditingController priceController;
  late final TextEditingController nameArController;

  @override
  void initState() {
    nameController = TextEditingController(text: widget.item?.name ?? '');
    nameArController = TextEditingController(text: widget.item?.nameAr ?? ''); 
    priceController = TextEditingController(text: widget.item?.price.toString() ?? '');
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.item == null ? 'add_item'.tr() : 'edit_item'.tr()),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: nameController, decoration: InputDecoration(labelText: 'item_name'.tr())),
            TextField(controller: nameArController, decoration: InputDecoration(labelText: 'item_name_arabic'.tr())),
            TextField(controller: priceController, keyboardType: TextInputType.number, decoration: InputDecoration(labelText: 'price'.tr())),
          ],
        ),
      ),
      actions: [
        TextButton(
          child: Text('cancel'.tr()),
          onPressed: () => Navigator.pop(context),
        ),
        TextButton(
          child: Text('save'.tr()),
          onPressed: () {
            final name = nameController.text.trim();
            final price = double.tryParse(priceController.text);
            if (name.isEmpty || price == null) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('invalid_item_data'.tr())),
              );
              return;
            }
            final newItem = Item(
              name: name,
              nameAr: nameArController.text.trim().isNotEmpty ? nameArController.text.trim() : null,
              id: widget.item?.id ?? DateTime.now().millisecondsSinceEpoch,
              price: price,
            );
            Navigator.pop(context, newItem);
          },
        ),
      ],
    );
  }
}