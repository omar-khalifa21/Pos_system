import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import '../db/db_helper.dart';
import '../models/reservation_model.dart';
import '../models/order_model.dart';
import '../models/order_lineitem_model.dart';
import '../widgets/app_drawer.dart';
import '../db/session_manager.dart';

class ReserveScreen extends StatefulWidget {
  const ReserveScreen({super.key});

  @override
  State<ReserveScreen> createState() => _ReserveScreenState();
}

class _ReserveScreenState extends State<ReserveScreen> {
  List<Reservation> _reservations = [];
  bool _loading = true;
  String? _loadError;

  @override
  void initState() {
    super.initState();
    _loadReservations();
  }

  Future<void> _loadReservations() async {
    try {
      final res = await DBHelper.instance.getAllReservations();
      setState(() {
        _reservations = res;
        _loading = false;
        _loadError = null;
      });
    } catch (e) {
      setState(() {
        _loading = false;
        _loadError = 'failed_to_load_reservations'.tr(args: [e.toString()]);
      });
    }
  }

  void _showForm({Reservation? reservation}) {
    final formKey = GlobalKey<FormState>();
    final nameController = TextEditingController(text: reservation?.customerName ?? '');
    final phoneController = TextEditingController(text: reservation?.phoneNumber ?? '');
    final orderController = TextEditingController(text: reservation?.orderDetails ?? '');
    final totalController = TextEditingController(text: reservation?.totalPrice.toString() ?? '');
    final paidController = TextEditingController(text: reservation?.paidAmount.toString() ?? '');
    String paymentMethod = 'cash';
    DateTime? selectedDate = reservation != null ? DateTime.parse(reservation.pickupTime) : null;

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(reservation == null ? 'add_reservation'.tr() : 'edit_reservation'.tr()),
        content: SingleChildScrollView(
          child: Form(
            key: formKey,
            child: Column(
              children: [
                _field(nameController, 'name'.tr()),
                _field(phoneController, 'phone'.tr()),
                _field(orderController, 'order'.tr()),
                _field(totalController, 'total_price'.tr(), isNumber: true),
                _field(paidController, 'paid_amount'.tr(), isNumber: true),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  decoration: InputDecoration(
                    labelText: 'payment_method'.tr(),
                    border: const OutlineInputBorder(),
                  ),
                  value: paymentMethod,
                  items: [
                    DropdownMenuItem(value: 'cash', child: Text('cash'.tr())),
                    DropdownMenuItem(value: 'visa', child: Text('visa'.tr())),
                  ],
                  onChanged: (val) => paymentMethod = val!,
                ),
                const SizedBox(height: 12),
                ElevatedButton.icon(
                  onPressed: () async {
                    final date = await showDatePicker(
                      context: context,
                      initialDate: DateTime.now(),
                      firstDate: DateTime.now(),
                      lastDate: DateTime(2100),
                    );
                    if (!mounted || date == null) return;

                    final time = await showTimePicker(
                      context: context,
                      initialTime: TimeOfDay.now(),
                    );
                    if (!mounted || time == null) return;

                    selectedDate = DateTime(date.year, date.month, date.day, time.hour, time.minute);
                    setState(() {});
                  },
                  icon: const Icon(Icons.calendar_month),
                  label: Text(selectedDate == null
                      ? 'pick_date_time'.tr()
                      : DateFormat('yyyy-MM-dd – kk:mm').format(selectedDate!)),
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text('cancel'.tr())),
          TextButton(
            onPressed: () async {
              if (!formKey.currentState!.validate() || selectedDate == null) return;

              final total = double.tryParse(totalController.text);
              final paid = double.tryParse(paidController.text);
              if (total == null || paid == null) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('invalid_price'.tr())),
                );
                return;
              }
              if (paid > total) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('paid_cannot_exceed_total'.tr())),
                );
                return;
              }

              final reservationData = Reservation(
                id: reservation?.id,
                customerName: nameController.text.trim(),
                phoneNumber: phoneController.text.trim(),
                orderDetails: orderController.text.trim(),
                totalPrice: total,
                paidAmount: paid,
                pickupTime: selectedDate!.toIso8601String(),
                createdBy: SessionManager().username ?? 'Unknown User',
              );

              try {
                if (reservation == null) {
                  await DBHelper.instance.insertReservation(reservationData);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('reservation_added'.tr())),
                  );
                } else {
                  await DBHelper.instance.updateReservation(reservationData);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('reservation_updated'.tr())),
                  );
                }
                Navigator.pop(context);
                _loadReservations();
              } catch (e) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('failed_to_save_reservation'.tr(args: [e.toString()]))),
                );
              }
            },
            child: Text('save'.tr()),
          )
        ],
      ),
    );
  }

  Widget _field(TextEditingController controller, String label, {bool isNumber = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: TextFormField(
        controller: controller,
        keyboardType: isNumber ? TextInputType.number : TextInputType.text,
        decoration: InputDecoration(
          labelText: label,
          filled: true,
          fillColor: Colors.pink.shade50.withAlpha(240),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        ),
        validator: (v) => v == null || v.trim().isEmpty ? 'required'.tr() : null,
      ),
    );
  }
Future<void> _convertReservationToOrder(Reservation r) async {
  final userId = SessionManager().userId;
  if (userId == null) return;

  try {
    final db = DBHelper.instance;

    final order = Order(
      userId: userId,
      timestamp: DateTime.now().toIso8601String(),
      totalAmount: r.totalPrice,
      paidAmount: r.paidAmount,
      paymentMethod: "cash", // or pull from reservation if stored
    );
    final orderId = await db.insertOrder(order);

    await db.insertOrderLineItem(OrderLineItem(
      orderId: orderId,
      itemId: 0, // reserved ID for custom reservation item
      quantity: 1,
      unitPrice: r.totalPrice,
      totalPrice: r.totalPrice,
    ));

    await db.increvenue(r.totalPrice.toInt(), userId);

    // ✅ Delete the reservation after conversion
    await db.deleteReservation(r.id!);

    // ✅ Refresh the UI list
    _loadReservations();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('reservation_converted_to_order'.tr())),
    );
  } catch (e) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('error_converting_reservation'.tr(args: [e.toString()]))),
    );
  }
}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.pink.shade50,
      drawer: const AppDrawer(),
      appBar: AppBar(
        backgroundColor: Colors.pinkAccent,
        elevation: 4,
        title: Text(
          'reservations'.tr(),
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
              context.setLocale(currentLocale.languageCode == 'en' ? const Locale('ar') : const Locale('en'));
            },
          ),
          IconButton(
            icon: const Icon(Icons.add, color: Colors.white),
            onPressed: () => _showForm(),
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _loadError != null
              ? Center(child: Text(_loadError!, style: const TextStyle(color: Colors.red)))
              : _reservations.isEmpty
                  ? Center(child: Text('no_reservations'.tr(), style: const TextStyle(fontSize: 18)))
                  : ListView.builder(
                      itemCount: _reservations.length,
                      itemBuilder: (ctx, i) {
                        final r = _reservations[i];
                        return Card(
                          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          child: ListTile(
                            title: Text(r.customerName),
                            subtitle: Text('${r.phoneNumber}\n${r.orderDetails}\nEGP ${r.totalPrice} | Paid: ${r.paidAmount}'),
                            isThreeLine: true,
                            trailing: Wrap(
                              spacing: 6,
                              children: [
                                IconButton(
                                  icon: const Icon(Icons.edit, color: Colors.blue),
                                  onPressed: () => _showForm(reservation: r),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.attach_money, color: Colors.green),
                                  onPressed: () => _convertReservationToOrder(r),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.delete, color: Colors.red),
                                  onPressed: () async {
                                    await DBHelper.instance.deleteReservation(r.id!);
                                    _loadReservations();
                                  },
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
    );
  }
}
