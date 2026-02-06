import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../constant.dart';
import 'admin_reports.dart';
import 'AdminUsers.dart';
import 'admin_bookings.dart';
import 'admin_parking_centers.dart';

class AdminDashboard extends StatefulWidget {
  const AdminDashboard({super.key});

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {

  int _index = 0;
  bool _checkingRole = true;

  final pages = const [
    AdminReports(),
    AdminUsers(),
    AdminBookings(),
    AdminParkingCenters(),
  ];

  @override
  void initState() {
    super.initState();
    checkAdmin();
  }

  /// 🔥 ADMIN SECURITY CHECK
  Future<void> checkAdmin() async {

    final user = FirebaseAuth.instance.currentUser;

    if (user == null) return;

    try {

      final doc = await FirebaseFirestore.instance
          .collection("Users")
          .doc(user.uid)
          .get();

      /// ❌ NOT ADMIN → exit safely
      if (doc.data()?['role'] != "admin") {

        if (mounted) Navigator.of(context).maybePop();
        return;
      }

    } catch (_) {
      if (mounted) Navigator.of(context).maybePop();
      return;
    }

    if (mounted) {
      setState(() => _checkingRole = false);
    }
  }

  @override
  Widget build(BuildContext context) {

    /// 🔄 loading while checking role
    if (_checkingRole) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final admin = FirebaseAuth.instance.currentUser;

    return Scaffold(
      backgroundColor: const Color(0xFF0F172A),

      /// ===== APP BAR =====
      appBar: AppBar(
        backgroundColor: Colors.black,
        title: const Text("ADMIN CONTROL"),
        actions: [

          /// LOGOUT
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {

              await FirebaseAuth.instance.signOut();

              if (mounted) Navigator.of(context).maybePop();
            },
          )
        ],
      ),

      /// ===== BODY =====
      body: Column(
        children: [

          /// ADMIN HEADER
          Container(
            padding: const EdgeInsets.all(16),
            color: Colors.black,
            child: Row(
              children: [

                const CircleAvatar(
                  backgroundColor: Colors.red,
                  child: Icon(Icons.admin_panel_settings,
                      color: Colors.white),
                ),

                const SizedBox(width: 12),

                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [

                    Text(
                      admin?.email ?? "Admin",
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    Container(
                      margin: const EdgeInsets.only(top: 5),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 3),
                      decoration: BoxDecoration(
                        color: Colors.red,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Text(
                        "ADMIN",
                        style: TextStyle(color: Colors.white),
                      ),
                    )
                  ],
                )
              ],
            ),
          ),

          /// PAGE CONTENT
          Expanded(child: pages[_index]),
        ],
      ),

      /// ===== NAVIGATION =====
      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: Colors.black,
        selectedItemColor: kprimaryColor,
        unselectedItemColor: Colors.grey,
        currentIndex: _index,
        type: BottomNavigationBarType.fixed,
        onTap: (val) => setState(() => _index = val),
        items: const [
          BottomNavigationBarItem(
              icon: Icon(Icons.dashboard), label: "Reports"),
          BottomNavigationBarItem(
              icon: Icon(Icons.people), label: "Users"),
          BottomNavigationBarItem(
              icon: Icon(Icons.book_online), label: "Bookings"),
          BottomNavigationBarItem(
              icon: Icon(Icons.local_parking), label: "Centers"),
        ],
      ),
    );
  }
}
