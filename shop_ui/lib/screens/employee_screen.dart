
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:shop_ui/db/db_helper.dart';
import 'package:shop_ui/widgets/app_drawer.dart';



class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  List<Map<String, dynamic>> sales = [];
  String paymentFilter = 'all';
  double _revenueThisMonth = 0.0;

  @override
  void initState() {
    super.initState();
    _loadSales();
    _loadRevenue();
  }

  Future<void> _loadSales() async {
    try {
      final allSales = await DBHelper.instance.getAllSales();
      setState(() => sales = allSales);
    } catch (e) {
      debugPrint('Failed to load sales: $e');
    }
  }

  Future<void> _loadRevenue() async {
    try {
      final user = await DBHelper.instance.getCurrentUser();
      final revenue = await DBHelper.instance.getRevenueThisMonth(user['id']);
      setState(() => _revenueThisMonth = revenue);
    } catch (e) {
      debugPrint('Failed to load revenue: $e');
    }
  }

  double get totalSales => sales
      .where((s) => paymentFilter == 'all' || s['payment_method'] == paymentFilter)
      .fold(0.0, (sum, s) => sum + (s['total_price'] ?? 0));

  void _toggleLanguage() {
    final current = context.locale;
    context.setLocale(current.languageCode == 'en' ? const Locale('ar') : const Locale('en'));
  }

  void _confirmEndShift() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text('confirm'.tr()),
        content: Text('confirm_end_shift'.tr()),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('cancel'.tr()),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _endShift();
            },
            child: Text('yes'.tr()),
          ),
        ],
      ),
    );
  }

  void _confirmEndDay() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text('confirm'.tr()),
        content: Text('confirm_end_day'.tr()),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('cancel'.tr()),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _endDay();
            },
            child: Text('yes'.tr()),
          ),
        ],
      ),
    );
  }

  void _endDay() async {
    try {
      await DBHelper.instance.resetInventoryToZero();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('inventory_reset'.tr())),
      );
    } catch (e) {
      debugPrint('End day error: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('inventory_reset_failed'.tr())),
      );
    }
  }

 

 void _endShift() async {
  try {
    if (!mounted) return;

    // ✅ Navigate *before* resetting
    await Navigator.pushNamed(context, '/shiftsummary');

    // 🧹 Now reset the line items AFTER coming back
    await DBHelper.instance.resetLineItems();

    // Optional confirmation
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('shift_ended_success'.tr())),
    );
  } catch (e) {
    debugPrint('❌ Shift end error: $e');

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('shift_end_failed'.tr())),
    );
  }
}


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: const AppDrawer(),
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        backgroundColor: Colors.pinkAccent,
        title: Text(
          'dashboard'.tr(),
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
      body: Stack(
        children: [
          SizedBox.expand(child: Image.asset('assets/images/background2.jpg', fit: BoxFit.cover)),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    ElevatedButton(
                      onPressed: _confirmEndShift,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFE91E63),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        elevation: 4,
                      ),
                      child: Text('end_shift'.tr(), style: const TextStyle(fontWeight: FontWeight.bold)),
                    ),
                    
                    ElevatedButton(
                      onPressed: _confirmEndDay,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFFF0000),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        elevation: 4,
                      ),
                      child: Text('end_day'.tr(), style: const TextStyle(fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Expanded(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        flex: 2,
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(16),
                          child: BackdropFilter(
                            filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                            child: Container(
                              decoration: BoxDecoration(
                                color: const Color(0x66FFFFFF),
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(color: Colors.white70),
                              ),
                              padding: const EdgeInsets.all(12),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('sold_items'.tr(), style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                                  const SizedBox(height: 8),
                                  Expanded(
                                    child: ListView.builder(
                                      itemCount: sales.length,
                                      itemBuilder: (context, index) {
                                        final item = sales[index];
                                        return Card(
                                          elevation: 2,
                                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                          child: ListTile(
                                            title: Text(item['name'] ?? '', style: const TextStyle(fontWeight: FontWeight.w500)),
                                            subtitle: Text('${'quantity'.tr()}: ${item['quantity'] ?? 0}'),
                                            trailing: Text('EGP ${item['total_price']?.toStringAsFixed(2) ?? '0.00'}'),
                                          ),
                                        );
                                      },
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        flex: 1,
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(16),
                          child: BackdropFilter(
                            filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                            child: Container(
                              decoration: BoxDecoration(
                                color: const Color(0x66FFFFFF),
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(color: Colors.white70),
                              ),
                              padding: const EdgeInsets.all(12),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  Text('sales_summary'.tr(), style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                                  const SizedBox(height: 8),
                                  Wrap(
                                    spacing: 8,
                                    runSpacing: 8,
                                    children: [
                                      ChoiceChip(
                                        label: Text('all'.tr()),
                                        selected: paymentFilter == 'all',
                                        onSelected: (_) => setState(() => paymentFilter = 'all'),
                                        selectedColor: Colors.greenAccent,
                                      ),
                                      ChoiceChip(
                                        label: Text('cash'.tr()),
                                        selected: paymentFilter == 'cash',
                                        onSelected: (_) => setState(() => paymentFilter = 'cash'),
                                        selectedColor: Colors.lightBlueAccent,
                                      ),
                                      ChoiceChip(
                                        label: Text('visa'.tr()),
                                        selected: paymentFilter == 'visa',
                                        onSelected: (_) => setState(() => paymentFilter = 'visa'),
                                        selectedColor: Colors.purpleAccent,
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 20),
                                  Text(
                                    '${'total_sales'.tr()}: EGP ${totalSales.toStringAsFixed(2)}',
                                    style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.green),
                                    textAlign: TextAlign.center,
                                  ),
                                  const SizedBox(height: 10),
                                  Text(
                                    '${'your_revenue'.tr()}: EGP ${_revenueThisMonth.toStringAsFixed(2)}',
                                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: Colors.blueGrey),
                                    textAlign: TextAlign.center,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

