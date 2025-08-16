import 'package:flutter/material.dart';
import 'package:shop_ui/db/db_helper.dart';
import 'package:shop_ui/models/item_model.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:shop_ui/widgets/app_drawer.dart';

class InventoryScreen extends StatefulWidget {
  const InventoryScreen({super.key});

  @override
  State<InventoryScreen> createState() => _InventoryScreenState();
}

class _InventoryScreenState extends State<InventoryScreen> {
  List<Item> itemList = [];
  Map<int, int> inventoryQuantities = {}; // itemId -> endingQty
  final TextEditingController customNameController = TextEditingController();
  final TextEditingController customNameArController = TextEditingController(); // Arabic name
  final TextEditingController customPriceController = TextEditingController();
  final TextEditingController quantityController =
      TextEditingController(text: '1');
  Item? selectedItem;
  bool isCustom = false;

  @override
  void initState() {
    super.initState();
    _initInventory();
  }

  Future<void> _initInventory() async {
    await DBHelper.instance.ensureTodayInventoryExists();
    await loadInventory();
  }

  Future<void> loadInventory() async {
    final items = await DBHelper.instance.getAllItems();
    final inventory = await DBHelper.instance.getLatestInventoryQuantities();
    setState(() {
      itemList = items;
      inventoryQuantities = inventory;
    });
  }

  Future<void> addInventory() async {
    try {
      int qty = int.tryParse(quantityController.text.trim()) ?? 1;
      if (qty <= 0) throw 'invalid_quantity'.tr();

      await DBHelper.instance.ensureTodayInventoryExists();

      if (isCustom) {
        String name = customNameController.text.trim();
        String nameAr = customNameArController.text.trim();
        double? price =
            double.tryParse(customPriceController.text.trim());
        if (name.isEmpty || nameAr.isEmpty || price == null) {
          throw 'invalid_custom_item'.tr();
        }

        final customItem = Item(
          name: name,
          nameAr: nameAr,
          price: price,
          id: 2000 + DateTime.now().millisecondsSinceEpoch,
        );

        int itemId = await DBHelper.instance.insertItem(customItem);
        await DBHelper.instance.addInventoryQty(itemId, qty);
      } else if (selectedItem != null) {
        await DBHelper.instance.addInventoryQty(selectedItem!.id, qty);
      } else {
        throw 'select_item_first'.tr();
      }

      customNameController.clear();
      customNameArController.clear();
      customPriceController.clear();
      quantityController.text = '1';
      selectedItem = null;
      isCustom = false;
      await loadInventory();

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('added_successfully'.tr()),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString()),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.pinkAccent,
        elevation: 4,
        title: Text(
          'sugar'.tr(),
          style: const TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.bold,
            color: Colors.white,
            letterSpacing: 1.2,
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.language, color: Colors.white),
            tooltip: 'change_language'.tr(),
            onPressed: () {
              final currentLocale = context.locale;
              context.setLocale(currentLocale.languageCode == 'en'
                  ? const Locale('ar')
                  : const Locale('en'));
            },
          ),
        ],
      ),
      drawer: const AppDrawer(),
      body: Stack(
        children: [
          SizedBox.expand(
            child: Image.asset(
                'assets/images/background2.jpg', fit: BoxFit.cover),
          ),
          SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Card(
                  elevation: 6,
                  color: const Color.fromARGB(230, 255, 255, 255),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Checkbox(
                              value: isCustom,
                              onChanged: (val) =>
                                  setState(() => isCustom = val ?? false),
                            ),
                            Text("add_custom_item".tr()),
                          ],
                        ),
                        if (isCustom)
                          Column(
                            children: [
                              TextField(
                                controller: customNameController,
                                decoration: InputDecoration(
                                    labelText: 'custom_item_name'.tr()),
                              ),
                              const SizedBox(height: 8),
                              TextField(
                                controller: customNameArController,
                                decoration: InputDecoration(
                                    labelText:
                                        'custom_item_name_ar'.tr()), // Arabic name field
                              ),
                              const SizedBox(height: 8),
                              TextField(
                                controller: customPriceController,
                                keyboardType: TextInputType.number,
                                decoration: InputDecoration(
                                    labelText: 'custom_item_price'.tr()),
                              ),
                            ],
                          )
                        else
                          DropdownButtonFormField<Item>(
                            value: selectedItem,
                            hint: Text('select_item'.tr()),
                            items: itemList.map((item) {
                              return DropdownMenuItem(
                                value: item,
                                child:
                                    Text(item.nameAr ?? item.name),
                              );
                            }).toList(),
                            onChanged: (item) =>
                                setState(() => selectedItem = item),
                          ),
                        const SizedBox(height: 12),
                        TextField(
                          controller: quantityController,
                          keyboardType: TextInputType.number,
                          decoration: InputDecoration(
                              labelText: 'quantity_to_add'.tr()),
                        ),
                        const SizedBox(height: 12),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.pinkAccent,
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8)),
                              padding:
                                  const EdgeInsets.symmetric(vertical: 14),
                            ),
                            onPressed: addInventory,
                            child: Text('add_to_inventory'.tr(),
                                style: const TextStyle(fontSize: 16)),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 30),
                Text(
                  'current_inventory'.tr(),
                  style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.black),
                ),
                const SizedBox(height: 10),
                ...itemList.map((item) {
                  int qty = inventoryQuantities[item.id] ?? 0;
                  return Card(
                    margin:
                        const EdgeInsets.symmetric(vertical: 6),
                    elevation: 3,
                    child: ListTile(
                      title: Text(item.nameAr ?? item.name),
                      trailing: Text('${'qty'.tr()}: $qty'),
                    ),
                  );
                }),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
