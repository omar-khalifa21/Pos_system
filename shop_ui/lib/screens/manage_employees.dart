import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:shop_ui/models/user_model.dart';
import 'package:shop_ui/db/db_helper.dart';
import 'package:shop_ui/widgets/app_drawer.dart';

class Manageemps extends StatefulWidget {
  const Manageemps({super.key});

  @override
  State<Manageemps> createState() => _ManageempsState();
}

class _ManageempsState extends State<Manageemps> {
  List<User> employees = [];
  String? _loadingError;

  @override
  void initState() {
    super.initState();
    _loadEmployees();
  }

  Future<void> _loadEmployees() async {
    try {
      final users = await DBHelper.instance.getAllUsers();
      if (!mounted) return;
      setState(() {
        employees = users.where((u) => !u.isAdmin).toList();
        _loadingError = null;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _loadingError = 'Failed to load employees: $e');
    }
  }

  void _toggleLanguage() {
    final current = context.locale;
    context.setLocale(current.languageCode == 'en' ? const Locale('ar') : const Locale('en'));
  }

  void _editEmployee(int index) async {
    final updatedEmp = await showDialog<User>(
      context: context,
      builder: (context) => _EmployeeDialog(user: employees[index]),
    );
    if (updatedEmp != null) {
      await DBHelper.instance.updateUser(updatedEmp);
      if (!mounted) return;
      _loadEmployees();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('employee_updated_successfully'.tr())),
      );
    }
  }

  void _addEmployee() async {
    final newEmp = await showDialog<User>(
      context: context,
      builder: (context) => const _EmployeeDialog(),
    );
    if (newEmp != null) {
      try {
        await DBHelper.instance.insertUser(newEmp);
        if (!mounted) return;
        _loadEmployees();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('employee_added_successfully'.tr())),
        );
      } catch (e) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('failed_to_add_employee'.tr(args: [e.toString()]))),
        );
      }
    }
  }

  void _deleteEmployee(int index) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('confirm'.tr()),
        content: Text('confirm_delete_msg'.tr()),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text('cancel'.tr()),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text('delete'.tr(), style: const TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await DBHelper.instance.deleteUser(employees[index].id!);
      if (!mounted) return;
      _loadEmployees();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        backgroundColor: Colors.pinkAccent,
        title: Text(
          'manage_employees'.tr(),
          style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.add, color: Colors.white),
            onPressed: _addEmployee,
          ),
          IconButton(
            icon: const Icon(Icons.language, color: Colors.white),
            onPressed: _toggleLanguage,
          ),
        ],
      ),
      drawer: const AppDrawer(),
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
          else if (employees.isEmpty)
            Center(child: Text('no_employees_found'.tr(), style: const TextStyle(fontSize: 18)))
          else
            Center(
              child: Container(
                margin: const EdgeInsets.all(20),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color.fromRGBO(255, 255, 255, 0.95), // Replaces withOpacity
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: const [
                    BoxShadow(
                      color: Colors.black26,
                      blurRadius: 8,
                      offset: Offset(0, 4),
                    ),
                  ],
                ),
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: DataTable(
                    columns: [
                      DataColumn(label: Text('username'.tr())),
                      DataColumn(label: Text('password'.tr())),
                      DataColumn(label: Text('salary'.tr())),
                      DataColumn(label: Text('revenue'.tr())),
                      DataColumn(label: Text('bonus'.tr())),
                      DataColumn(label: Text('deduction'.tr())),
                      DataColumn(label: Text('total_pay'.tr())),
                      DataColumn(label: Text('')),
                    ],
                    rows: List.generate(employees.length, (index) {
                      final e = employees[index];
                      return DataRow(cells: [
                        DataCell(Text(e.username)),
                        DataCell(Text(e.password)),
                        DataCell(Text('EGP ${e.salary?.toStringAsFixed(2) ?? '0.00'}')),
                        DataCell(Text('EGP ${e.revenueThisMonth?.toStringAsFixed(2) ?? '0.00'}')),
                        DataCell(Text('EGP ${e.bonus?.toStringAsFixed(2) ?? '0.00'}')),
                        DataCell(Text('EGP ${e.deduction?.toStringAsFixed(2) ?? '0.00'}')),
                        DataCell(Text('EGP ${e.totalPay?.toStringAsFixed(2) ?? '0.00'}')),
                        DataCell(Row(
                          children: [
                            IconButton(icon: const Icon(Icons.edit, color: Colors.blue), onPressed: () => _editEmployee(index)),
                            IconButton(icon: const Icon(Icons.delete, color: Colors.red), onPressed: () => _deleteEmployee(index)),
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

class _EmployeeDialog extends StatefulWidget {
  final User? user;
  const _EmployeeDialog({this.user});

  @override
  State<_EmployeeDialog> createState() => _EmployeeDialogState();
}

class _EmployeeDialogState extends State<_EmployeeDialog> {
  late final TextEditingController usernameController;
  late final TextEditingController passwordController;
  late final TextEditingController salaryController;
  late final TextEditingController revenueController;
  late final TextEditingController deductionController;

  @override
  void initState() {
    usernameController = TextEditingController(text: widget.user?.username ?? '');
    passwordController = TextEditingController(text: widget.user?.password ?? '');
    salaryController = TextEditingController(text: widget.user?.salary?.toString() ?? '');
    revenueController = TextEditingController(text: widget.user?.revenueThisMonth?.toString() ?? '');
    deductionController = TextEditingController(text: widget.user?.deduction?.toString() ?? '');
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.user == null ? 'add_employee'.tr() : 'edit_employee'.tr()),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: usernameController, decoration: InputDecoration(labelText: 'username'.tr())),
            TextField(controller: passwordController, decoration: InputDecoration(labelText: 'password'.tr())),
            TextField(controller: salaryController, keyboardType: TextInputType.number, decoration: InputDecoration(labelText: 'salary'.tr())),
            TextField(controller: revenueController, keyboardType: TextInputType.number, decoration: InputDecoration(labelText: 'revenue'.tr())),
            TextField(controller: deductionController, keyboardType: TextInputType.number, decoration: InputDecoration(labelText: 'deduction'.tr())),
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
            final updatedUser = User(
              id: widget.user?.id,
              username: usernameController.text,
              password: passwordController.text,
              isAdmin: false,
              salary: double.tryParse(salaryController.text),
              revenueThisMonth: double.tryParse(revenueController.text),
              deduction: double.tryParse(deductionController.text),
            );
            Navigator.pop(context, updatedUser);
          },
        ),
      ],
    );
  }
}
