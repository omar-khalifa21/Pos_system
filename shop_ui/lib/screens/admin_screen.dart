import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'manage_employees.dart';
import 'manage_items.dart';
import 'manage_companies.dart'; // 👈 Make sure this exists
import 'package:shop_ui/widgets/app_drawer.dart';

class AdminScreen extends StatefulWidget {
  const AdminScreen({super.key});

  @override
  State<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends State<AdminScreen> {
  void _toggleLanguage() {
    final current = context.locale;
    context.setLocale(current.languageCode == 'en' ? const Locale('ar') : const Locale('en'));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      drawer: const AppDrawer(),
      appBar: AppBar(
        backgroundColor: Colors.pinkAccent,
        title: Text(
          'admin_panel'.tr(),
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
          SizedBox.expand(
            child: Image.asset('assets/images/background2.jpg', fit: BoxFit.cover),
          ),
          Center(
            child: Container(
              width: MediaQuery.of(context).size.width * 0.9,
              height: MediaQuery.of(context).size.height * 0.65,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(30),
                gradient: LinearGradient(
                  colors: [
                    Colors.white.withAlpha(230),
                    Colors.pink.shade50.withAlpha(230),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.pinkAccent.withAlpha(77),
                    blurRadius: 20,
                    spreadRadius: 5,
                    offset: const Offset(0, 10),
                  ),
                ],
                border: Border.all(
                  color: Colors.white.withAlpha(153),
                  width: 1.5,
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'welcome_admin'.tr(),
                    style: const TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.w900,
                      color: Colors.black87,
                      letterSpacing: 1.2,
                    ),
                  ),
                  const SizedBox(height: 32),

                  // Manage Employees
                  _buildAdminButton(
                    icon: Icons.group,
                    labelKey: 'manage_employees',
                    onPressed: () {
                      Navigator.push(context, MaterialPageRoute(builder: (_) => const Manageemps()));
                    },
                  ),

                  const SizedBox(height: 20),

                  // Manage Items
                  _buildAdminButton(
                    icon: Icons.inventory_2,
                    labelKey: 'manage_items',
                    onPressed: () {
                      Navigator.push(context, MaterialPageRoute(builder: (_) => const ManageItems()));
                    },
                  ),

                  const SizedBox(height: 20),

                  // 🚨 Manage Tourism Companies (New)
                  _buildAdminButton(
                    icon: Icons.business,
                    labelKey: 'manage_tourism_companies',
                    onPressed: () {
                      Navigator.push(context, MaterialPageRoute(builder: (_) => const ManageTourismCompaniesScreen()));
                    },
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAdminButton({required IconData icon, required String labelKey, required VoidCallback onPressed}) {
    return ElevatedButton.icon(
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.pinkAccent.shade100,
        padding: const EdgeInsets.symmetric(horizontal: 36, vertical: 18),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        elevation: 8,
        shadowColor: Colors.pink.withAlpha(102),
      ),
      icon: Icon(icon, color: Colors.white),
      label: Text(
        labelKey.tr(),
        style: const TextStyle(color: Colors.white, fontSize: 16),
      ),
      onPressed: onPressed,
    );
  }
}
