import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'routes.dart';

final navigatorKey = GlobalKey<NavigatorState>();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await EasyLocalization.ensureInitialized();
  runApp(
    EasyLocalization(
      supportedLocales: const [Locale('en'), Locale('ar')],
      path: 'assets/lang',
      fallbackLocale: const Locale('en'),
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext ctx) {
    return MaterialApp(
      navigatorKey: navigatorKey,
      title: 'Dessert Shop Sugar',
      debugShowCheckedModeBanner: false,
      localizationsDelegates: ctx.localizationDelegates,
      supportedLocales: ctx.supportedLocales,
      locale: ctx.locale,
      initialRoute: '/login',
      routes: appRoutes,
    );
  }
}
