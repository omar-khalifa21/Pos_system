import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
// assuming this is your file with appRoutes

class AppDrawer extends StatelessWidget {
  const AppDrawer({super.key});

  void _logout(BuildContext context) {
    Navigator.of(context).pushNamedAndRemoveUntil('/login', (route) => false);
  }

  @override
  Widget build(BuildContext context) {
    return Drawer(
      backgroundColor: Colors.pink.shade50,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DrawerHeader(
            decoration: const BoxDecoration(color: Colors.pinkAccent),
            child: Center(
              child: Text(
                'app_menu'.tr(),
                style: const TextStyle(
                  fontSize: 26,
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.2,
                ),
              ),
            ),
          ),
          _buildTile(
            context,
            icon: Icons.history,
            labelKey: 'add_order',
            routeName: '/add_order',
          ),
          _buildTile(
            context,
            icon: Icons.inventory_2_rounded,
            labelKey: 'manage_inventory',
            routeName: '/inventory',
          ),
          _buildTile(
            context,
            icon: Icons.event_note,
            labelKey: 'manage_reservations',
            routeName: '/add_reservation',
          ),
          
          
          
          _buildTile(
            context,
            icon: Icons.dashboard,
            labelKey: 'dashboard',
            routeName: '/dashboard',
          ),
          
          
          const Divider(),
          _buildTile(
            context,
            icon: Icons.logout,
            labelKey: 'logout',
            routeName: '/login',
            color: Colors.redAccent,
            onTap: _logout,
          ),
        ],
      ),
    );
  }

  Widget _buildTile(
    BuildContext context, {
    required IconData icon,
    required String labelKey,
    required String routeName,
    Color color = Colors.pink,
    void Function(BuildContext)? onTap,
  }) {
    return ListTile(
      leading: Icon(icon, color: color),
      title: Text(
        labelKey.tr(),
        style: _tileStyle(color: color),
      ),
      onTap: () {
        Navigator.pop(context); // Close drawer
        if (onTap != null) {
          onTap(context);
        } else {
          Navigator.pushNamed(context, routeName);
        }
      },
    );
  }

  TextStyle _tileStyle({Color color = Colors.pink}) {
    return TextStyle(
      fontSize: 18,
      color: color,
      fontWeight: FontWeight.w500,
    );
  }
}
