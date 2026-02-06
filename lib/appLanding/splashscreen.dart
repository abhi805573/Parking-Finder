import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:parkme/constant.dart';
import 'landingScreen.dart';

import 'package:parkme/UserDashboard/dashboard.dart';
import 'package:parkme/Admin/admin_dashboard.dart';

class Splash extends StatefulWidget {
  const Splash({Key? key}) : super(key: key);

  @override
  State<Splash> createState() => _SplashState();
}

class _SplashState extends State<Splash> {

  @override
  void initState() {
    super.initState();
    _next();
  }

  /// 🔥 ROLE BASED ROUTER
  Future<void> _next() async {

    await Future.delayed(const Duration(seconds: 2));

    if (!mounted) return;

    final user = FirebaseAuth.instance.currentUser;

    /// ❌ Not logged in → Landing
    if (user == null) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => const LandingScreen(),
        ),
      );
      return;
    }

    try {

      /// 🔥 Read role from Firestore
      final doc = await FirebaseFirestore.instance
          .collection("Users")
          .doc(user.uid)
          .get();

      String role = "user";

      if (doc.exists && doc.data() != null) {
        role = doc["role"].toString().toLowerCase();
      }

      /// 👑 Admin login
      if (role == "admin") {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => const AdminDashboard(),
          ),
        );
        return;
      }

      /// 👤 Normal user
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => Dashboard(user: user),
        ),
      );

    } catch (_) {

      /// Fail safe
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => const LandingScreen(),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,

      body: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [

          Center(
            child: Image.asset(
              "assets/images/parkmeLogo.png",
              height: 100,
            ),
          ),

          const SizedBox(height: 20),

          const Text("Loading..."),

          const SizedBox(height: 10),

          CircularProgressIndicator(
            color: kprimaryColor,
          ),
        ],
      ),
    );
  }
}
