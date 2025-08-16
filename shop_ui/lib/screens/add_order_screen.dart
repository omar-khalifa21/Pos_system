
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:shop_ui/db/db_helper.dart';
import 'package:shop_ui/models/order_model.dart';
import 'package:shop_ui/models/order_lineitem_model.dart';
import 'package:shop_ui/models/TourismCompany.dart';
import 'package:shop_ui/widgets/app_drawer.dart';
import 'package:shop_ui/db/session_manager.dart';
import 'package:esc_pos_bluetooth/esc_pos_bluetooth.dart';
import 'package:esc_pos_utils/esc_pos_utils.dart';



import 'package:shop_ui/widgets/reciept.dart';











class AddOrder extends StatefulWidget {
  const AddOrder({super.key});

  @override
  State<AddOrder> createState() => _AddOrderState();
}

class _AddOrderState extends State<AddOrder> {
  final List<Map<String, dynamic>> _orderItems = [];
  final Map<String, double> _itemPriceMap = {};
  final Map<String, int> _itemIdMap = {};
  final Map<String, int> _inventoryLineItemMap = {};
  final Map<String, int> _inventoryEndingQtyMap = {};
  final Map<String, String> _itemArabicNameMap = {};

  final PrinterBluetoothManager printerManager = PrinterBluetoothManager();

  List<TourismCompany> _tourismCompanies = [];
  List<PrinterBluetooth> _devicesList = [];
 PrinterBluetooth? _selectedPrinter;



  final ReceiptGenerator _receiptGenerator = ReceiptGenerator();
  ScaffoldMessengerState? _scaffoldMessenger;




  String? _selectedItem;
  String? _selectedCompanyName;
  double _percentage = 0;
  int _quantity = 1;
 String _paymentMethod = 'cash';

  final _session = SessionManager();

  String? _loadingError;
  bool _hasFetchedDevices = false;


  @override
  void initState() {
    super.initState();
    _loadItemsFromInventory();
    _loadTourismCompanies();

  }


@override
void didChangeDependencies() {
  super.didChangeDependencies();
  _scaffoldMessenger = ScaffoldMessenger.of(context);

  if (!_hasFetchedDevices) {
    _hasFetchedDevices = true;
    _getBluetoothDevices();
  }
}




  Future<void> _loadItemsFromInventory() async {
    try {
      final items = await DBHelper.instance.getInventoryWithItemDetails();
      setState(() {
        _itemPriceMap.clear();
        _itemIdMap.clear();
        _inventoryLineItemMap.clear();
        _inventoryEndingQtyMap.clear();
        _itemArabicNameMap.clear();
        for (var item in items) {
          _itemPriceMap[item['name']] = item['price'];
          _itemIdMap[item['name']] = item['itemId'];
          _inventoryLineItemMap[item['name']] = item['id'];
          _inventoryEndingQtyMap[item['name']] = item['endingQty'];
          _itemArabicNameMap[item['name']] = item['name_ar'] ?? 'تورته';
        }
        _loadingError = _itemPriceMap.isEmpty ? 'no_inventory_found'.tr() : null;
      });
    } catch (e) {
     
      setState(() {
        _loadingError = 'failed_to_load_inventory'.tr(args: [e.toString()]);
      });
    }
  }

  Future<void> _loadTourismCompanies() async {
    _tourismCompanies = await DBHelper.instance.getAllTourismCompanies();
    setState(() {});
  }

  Future<void> _getBluetoothDevices() async {
  try {
    final locationGranted = await Permission.location.request().isGranted;
    if (!locationGranted) {
      _scaffoldMessenger?.showSnackBar(
        SnackBar(
          content: Text('bluetooth_permission_denied'.tr()),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    printerManager.startScan(Duration(seconds: 2));

    printerManager.scanResults.listen((devices) {
      setState(() {
        _devicesList = devices;
      });
    });
  } catch (e) {
    _scaffoldMessenger?.showSnackBar(
      SnackBar(
        content: Text('${'couldnt_load_devices'.tr()}\n${e.toString()}'),
        backgroundColor: Colors.red,
      ),
    );
  }
}





  void _addItemToOrder() {
    if (_selectedItem == null) {
      _showAlert('oops'.tr(), 'please_select_item'.tr());
      return;
    }

    final stockQty = _inventoryEndingQtyMap[_selectedItem!];
    if (stockQty == null || stockQty <= 0) {
      _showAlert('oops'.tr(), 'item_out_of_stock'.tr());
      return;
    }

    if (_quantity > stockQty) {
      _showAlert('oops'.tr(), 'not_enough_inventory'.tr());
      return;
    }

    setState(() {
      final price = _itemPriceMap[_selectedItem!]!;
      final markup = (_percentage > 0) ? price + (price * _percentage / 100) : price;
      final totalPrice = markup * _quantity;
      _orderItems.add({
        'item': _selectedItem,
        'quantity': _quantity,
        'price': totalPrice,
      });
    });
  }

  void _showAlert(String title, String content) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(content),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('got_it'.tr()),
          ),
        ],
      ),
    );
  }

  Future<void> _submitOrder() async {
    final db = DBHelper.instance;
    final now = DateTime.now();
    double total = _orderItems.fold(0, (sum, item) => sum + item['price']);

    final userId = _session.userId ?? 0;

    final order = Order(
      userId: userId,
      timestamp: now.toIso8601String(),
      totalAmount: total,
      paidAmount: total,
      paymentMethod: _paymentMethod,
    );

    final orderId = await db.insertOrder(order);

    for (var item in _orderItems) {
      final itemName = item['item'];
      final itemId = _itemIdMap[itemName]!;
      final qty = item['quantity'];
      final unitPrice = (item['price'] / qty);
      final totalPrice = item['price'];

      await db.insertOrderLineItem(OrderLineItem(
        orderId: orderId,
        itemId: itemId,
        quantity: qty,
        unitPrice: unitPrice,
        totalPrice: totalPrice,
      ));

      await db.updateInventoryAfterSale(itemId, qty);

      final inventoryLineItemId = _inventoryLineItemMap[itemName]!;
      await db.updateEndingQtyByItem(inventoryLineItemId, -qty);
    }

    await db.updateEmployeeRevenue(userId, total);
  }







 
 
void _reviewOrder() {
  double total = _orderItems.fold(0, (sum, item) => sum + item['price']);
  final markupAmount = (total * _percentage / 100);
  final totalWithMarkup = total + markupAmount;

  if (!mounted) return; // safety first

  showDialog(
    context: context,
    builder: (context) => AlertDialog(
      title: Text('order_summary'.tr()),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ..._orderItems.map((item) {
            final englishName = item['item'];
            final arabicName = _itemArabicNameMap[englishName] ?? englishName;
            return ListTile(
              title: Text('$arabicName x${item['quantity']}'),
              trailing: Text('EGP ${item['price'].toStringAsFixed(2)}'),
            );
          }),
          const Divider(),
          if (_percentage > 0)
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('markup'.tr()),
                Text('+EGP ${markupAmount.toStringAsFixed(2)}'),
              ],
            ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('total'.tr()),
              Text('EGP ${totalWithMarkup.toStringAsFixed(2)}'),
            ],
          )
        ],
      ),
      actions: [
        TextButton(
          onPressed: () {
            if (mounted) Navigator.pop(context);
          },
          child: Text('cancel'.tr()),
        ),
        TextButton(
          onPressed: () async {
            await _submitOrder();
            if (!mounted) return;
            Navigator.pop(context);

            await Future.delayed(Duration(milliseconds: 100));
            if (!mounted) return;

            await _tryPrintReceipt();
            if (!mounted) return;

            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (!mounted) return;
              _scaffoldMessenger?.showSnackBar(
                SnackBar(
                  content: Text('order_placed_successfully'.tr()),
                  backgroundColor: Colors.green,
                ),
              );
            });

            setState(() => _orderItems.clear());
          },
          child: Text('confirm'.tr()),
        ),
      ],
    ),
  );
}






Future<void> _tryPrintReceipt() async {
  try {

   

    final bytes = await _receiptGenerator.buildReceiptAsEscPosBytes(
      orderItems: _orderItems,
      percentage: _percentage,
      paymentMethod: _paymentMethod,
      paperSize: PaperSize.mm80,
    );

    final selected = _selectedPrinter;
    if (selected == null) throw Exception("No printer selected");

    printerManager.selectPrinter(selected);
    final result = await printerManager.printTicket(bytes);

    if (result.msg != "Success") {
      throw Exception(result.msg);
    }

    _scaffoldMessenger?.showSnackBar(
      SnackBar(content: Text('receipt_printed_successfully'.tr()), backgroundColor: Colors.green),
    );
  } catch (e) {
    debugPrint("🧨 ESC/POS Print error: $e");
    _scaffoldMessenger?.showSnackBar(
      SnackBar(content: Text('${'couldnt_print_receipt'.tr()}\n$e'), backgroundColor: Colors.red),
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
            context.setLocale(
              currentLocale.languageCode == 'en' ? const Locale('ar') : const Locale('en'),
            );
          },
        ),
      ],
    ),
    drawer: const AppDrawer(),
    body: Stack(
      children: [
        Positioned.fill(
          child: Image.asset(
            'assets/images/background2.jpg',
            fit: BoxFit.cover,
          ),
        ),
        SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Container(
              decoration: BoxDecoration(
                color: const Color.fromRGBO(255, 255, 255, 0.9),
                borderRadius: BorderRadius.circular(16),
                boxShadow: const [
                  BoxShadow(
                    color: Colors.black12,
                    blurRadius: 6,
                    offset: Offset(0, 3),
                  ),
                ],
              ),
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  if (_loadingError != null)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12.0),
                      child: Text(
                        _loadingError!,
                        style: const TextStyle(color: Colors.red),
                      ),
                    ),
                  DropdownButtonFormField<String>(
                    decoration: InputDecoration(
                      labelText: 'select_item'.tr(),
                      border: const OutlineInputBorder(),
                    ),
                    value: _selectedItem,
                    items: _itemPriceMap.keys.map((engName) {
                      final display = _itemArabicNameMap[engName] ?? engName;
                      return DropdownMenuItem<String>(
                        value: engName,
                        child: Text(display),
                      );
                    }).toList(),
                    onChanged: (value) => setState(() => _selectedItem = value),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    initialValue: '1',
                    decoration: InputDecoration(
                      labelText: 'quantity'.tr(),
                      border: const OutlineInputBorder(),
                    ),
                    keyboardType: TextInputType.number,
                    onChanged: (val) => setState(() => _quantity = int.tryParse(val) ?? 1),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    decoration: InputDecoration(
                      labelText: 'tourism_company_optional'.tr(),
                      border: const OutlineInputBorder(),
                    ),
                    value: _selectedCompanyName,
                    items: _tourismCompanies.map((e) {
                      return DropdownMenuItem<String>(
                        value: e.name,
                        child: Text(e.name),
                      );
                    }).toList(),
                    onChanged: (value) async {
                      _selectedCompanyName = value;
                      final company = _tourismCompanies.firstWhere((e) => e.name == value);
                      _percentage = company.percentage;
                      setState(() {});
                    },
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    decoration: InputDecoration(
                      labelText: 'payment_method'.tr(),
                      border: const OutlineInputBorder(),
                    ),
                    value: _paymentMethod,
                    items: [
                      DropdownMenuItem(value: 'cash', child: Text('cash'.tr())),
                      DropdownMenuItem(value: 'visa', child: Text('visa'.tr())),
                    ],
                    onChanged: (val) {
                      setState(() => _paymentMethod = val!);
                    },
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<PrinterBluetooth>(
                    decoration: InputDecoration(
                      labelText: 'select_printer'.tr(),
                      border: const OutlineInputBorder(),
                    ),
                    value: _selectedPrinter,
                    items: _devicesList.map((device) {
                      return DropdownMenuItem(
                        value: device,
                        child: Text(device.name ?? device.address ?? 'Unknown Device'),
                      );
                    }).toList(),
                    onChanged: (device) => setState(() => _selectedPrinter = device),
                  ),
                  const SizedBox(height: 12),
                  ElevatedButton.icon(
                    onPressed: _addItemToOrder,
                    icon: const Icon(Icons.add_shopping_cart),
                    label: Text('add_item'.tr()),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.pinkAccent,
                      foregroundColor: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Expanded(
                    child: ListView.builder(
                      itemCount: _orderItems.length,
                      itemBuilder: (context, index) {
                        final item = _orderItems[index];
                        final displayName = _itemArabicNameMap[item['item']] ?? item['item'];
                        return Card(
                          elevation: 2,
                          margin: const EdgeInsets.symmetric(vertical: 6),
                          child: ListTile(
                            leading: const Icon(Icons.fastfood),
                            title: Text('$displayName x${item['quantity']}'),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text('EGP ${item['price'].toStringAsFixed(2)}'),
                                const SizedBox(width: 8),
                                GestureDetector(
                                  onTap: () {
                                    setState(() {
                                      _orderItems.removeAt(index);
                                    });
                                  },
                                  child: const Icon(
                                    Icons.close,
                                    color: Colors.red,
                                    size: 20,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 12),
                  ElevatedButton.icon(
                    onPressed: _orderItems.isNotEmpty ? _reviewOrder : null,
                    icon: const Icon(Icons.receipt_long),
                    label: Text('finish_order'.tr()),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      foregroundColor: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    ),
  );
}
}