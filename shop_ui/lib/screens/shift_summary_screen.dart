import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:shop_ui/db/db_helper.dart';
import 'package:shop_ui/db/session_manager.dart';

class ShiftSummaryScreen extends StatefulWidget {
  const ShiftSummaryScreen({super.key});

  @override
  State<ShiftSummaryScreen> createState() => _ShiftSummaryScreenState();
}

class _ShiftSummaryScreenState extends State<ShiftSummaryScreen> {
  Map<String, dynamic>? _summaryData;
  List<Map<String, dynamic>> _topItems = [];

  @override
  void initState() {
    super.initState();
    _loadSummaryData();
  }

  Future<void> _loadSummaryData() async {
    final session = SessionManager();
    await session.loadSession();
    final username = session.username ?? 'Unknown';

    final sales = await DBHelper.instance.getAllSales();
    final topItems = await DBHelper.instance.getTopSoldItemsToday();

    double totalSales = 0;
    double cashSales = 0;
    double cardSales = 0;

    for (var sale in sales) {
      double price = double.tryParse('${sale['total_price']}') ?? 0;
      totalSales += price;

      if (sale['payment_method'] == 'cash') {
        cashSales += price;
      } else if (sale['payment_method'] == 'card') {
        cardSales += price;
      }
    }

    setState(() {
      _summaryData = {
        'employee': username,
        'date': DateFormat.yMd().format(DateTime.now()),
        'orders': sales.length,
        'totalSales': totalSales,
        'cashSales': cashSales,
        'cardSales': cardSales,
      };
      _topItems = topItems;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_summaryData == null) {
      return const Center(child: CircularProgressIndicator());
    }

    return Scaffold(
      appBar: AppBar(
        title: Text('shift_summary'.tr()),
        actions: [
          PopupMenuButton<Locale>(
            icon: const Icon(Icons.language),
            onSelected: (locale) async {
              await context.setLocale(locale);
              setState(() {}); // refresh the UI
            },
            itemBuilder: (context) => [
              PopupMenuItem(
                value: const Locale('en'),
                child: const Text('English'),
              ),
              PopupMenuItem(
                value: const Locale('ar'),
                child: const Text('العربية'),
              ),
            ],
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _infoRow('employee'.tr(), _summaryData!['employee']),
            _infoRow('date'.tr(), _summaryData!['date']),
            _infoRow('orders'.tr(), '${_summaryData!['orders']}'),
            _infoRow('total_sales'.tr(), '${_summaryData!['totalSales']}\n'),
            _infoRow('cash_sales'.tr(), '${_summaryData!['cashSales']}'),
            _infoRow('card_sales'.tr(), '${_summaryData!['cardSales']}\n'),
            Text('top_items'.tr(),
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 8),
            ..._topItems.map((item) => Text('- ${item['name']} (${item['total_quantity']})')),
            const SizedBox(height: 32),
            Center(
              child: ElevatedButton.icon(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('screenshot_and_send'.tr())),
                  );
                },
                icon: const Icon(Icons.camera_alt),
                label: Text('take_screenshot'.tr()),
              ),
            )
          ],
        ),
      ),
    );
  }

  Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(child: Text('$label:')),
          Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}
