import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';

import 'firebase_options.dart';
import 'providers/cart_provider.dart';

import 'screens/login_screen.dart';
import 'customer/customer_home.dart';
import 'admin/admin_home.dart';
import 'screens/cart_screen.dart';
import 'screens/change_password_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => CartProvider()),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'FitGym',
      theme: ThemeData(
        primarySwatch: Colors.green,
        scaffoldBackgroundColor: const Color(0xFF131312),
      ),

      // ⬇️ ENTRY POINT
      home: LoginScreen(),

      // ⬇️ ROUTES (PENTING)
      routes: {
        '/customer-home': (_) => const CustomerHome(),
        '/admin-home': (_) => const AdminHome(),
        '/cart': (_) => const CartScreen(),

        // ✅ ROUTE YANG TADI HILANG
        '/change-password': (_) => const ChangePasswordScreen(),
      },
    );
  }
}
