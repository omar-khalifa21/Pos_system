import 'package:flutter/material.dart';
import 'package:shop_ui/screens/manage_companies.dart';
import 'screens/login_screen.dart';
import 'screens/signup.dart';
import 'screens/add_order_screen.dart';
import 'screens/reservation_screen.dart';
import 'screens/manage_employees.dart ';
import 'screens/manage_items.dart';
import 'screens/employee_screen.dart';
import 'screens/admin_screen.dart';
import 'screens/add_inventory.dart';
import 'screens/shift_summary_screen.dart';


// import more screens…

final Map<String, WidgetBuilder> appRoutes = {
  '/login': (_) => const LoginScreen(),
  '/signup': (_) => const SignupScreen(),
  '/add_order': (_) => const AddOrder(),
  '/add_reservation': (_) => const ReserveScreen(),
  '/manage_employees': (_) => const Manageemps(),
  '/manage_items': (_) => const ManageItems(),
  '/admin': (_) => const AdminScreen(),
  '/dashboard': (_) => const DashboardScreen(),
  '/Company': (_) => const ManageTourismCompaniesScreen(),
  '/inventory': (_) => const InventoryScreen(),
  '/shiftsummary': (_) => const ShiftSummaryScreen(),
  // …other routes
};
