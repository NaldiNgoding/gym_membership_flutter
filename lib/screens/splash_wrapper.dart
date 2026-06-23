import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';

import '../screens/login_screen.dart';
import '../admin/admin_home.dart';
import '../customer/customer_home.dart';
import '../screens/splash_screen.dart';

class SplashWrapper extends StatelessWidget {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final DatabaseReference _db = FirebaseDatabase.instance.ref();

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<User?>(
      future: _auth.authStateChanges().first,
      builder: (context, authSnap) {
        if (authSnap.connectionState == ConnectionState.waiting) {
          return SplashScreen(); // UI splash kamu
        }


        if (!authSnap.hasData || authSnap.data == null) {
          return LoginScreen();
        }

        final uid = authSnap.data!.uid;

        return FutureBuilder<DataSnapshot>(
          future: _db.child('users').child(uid).get(),
          builder: (context, roleSnap) {
            if (!roleSnap.hasData) {
              return SplashScreen();
            }

            if (!roleSnap.data!.exists) {
              return LoginScreen();
            }

            final data =
                Map<String, dynamic>.from(roleSnap.data!.value as Map);
            final role = data['role'];

            if (role == 'admin') return AdminHome();
            if (role == 'customer') return CustomerHome();

            return LoginScreen();
          },
        );
      },
    );
  }
}
