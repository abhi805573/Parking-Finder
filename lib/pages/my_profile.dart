import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:parkme/authentication/signIn.dart';
import 'package:parkme/UserDashboard/ChangePassword.dart';
import 'package:parkme/booking/mybooking.dart';
import 'package:parkme/constant.dart';
import 'package:parkme/pages/faq.dart';

class MyProfile extends StatefulWidget {
  final User user;
  const MyProfile({Key? key, required this.user}) : super(key: key);

  @override
  State<MyProfile> createState() => _MyProfileState();
}

class _MyProfileState extends State<MyProfile> {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kprimaryBgColor,
      body: SingleChildScrollView(
        child: Column(
          children: [
            const SizedBox(height: 40),

            // ================= PROFILE IMAGE =================
            CircleAvatar(
              radius: 45,
              backgroundColor: kprimaryColor,
              child: Text(
                (widget.user.displayName != null &&
                        widget.user.displayName!.isNotEmpty)
                    ? widget.user.displayName![0].toUpperCase()
                    : "U",
                style: const TextStyle(
                  fontSize: 32,
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),

            const SizedBox(height: 10),

            // ================= NAME =================
            Text(
              widget.user.displayName ?? "User",
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 4),

            // ================= EMAIL =================
            Text(
              widget.user.email ?? "",
              style: const TextStyle(color: Colors.grey),
            ),

            const SizedBox(height: 30),

            // ================= OPTIONS CARD =================
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: const [
                  BoxShadow(
                    color: Colors.black12,
                    blurRadius: 8,
                  ),
                ],
              ),
              child: Column(
                children: [
                  _profileTile(
                    icon: Icons.lock,
                    title: "Change Password",
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              ChangePassword(user: widget.user),
                        ),
                      );
                    },
                  ),
                  _divider(),
                  _profileTile(
                    icon: Icons.history,
                    title: "My Bookings",
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const MyBooking(),
                        ),
                      );
                    },
                  ),
                  _divider(),
                  _profileTile(
                    icon: Icons.help_outline,
                    title: "Frequently Asked Questions",
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => FAQPage(),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),

            const SizedBox(height: 30),

            // ================= LOGOUT =================
            TextButton(
              onPressed: () async {
                await _auth.signOut();
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (_) => const SignIn()),
                  (route) => false,
                );
              },
              child: const Text(
                "Sign Out",
                style: TextStyle(color: Colors.red),
              ),
            ),

            const SizedBox(height: 10),
            const Text(
              "Park ME v1.0.0",
              style: TextStyle(color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }

  // ================= REUSABLE TILE =================
  Widget _profileTile({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: Icon(icon, color: kprimaryColor),
      title: Text(title),
      trailing: const Icon(Icons.arrow_forward_ios, size: 16),
      onTap: onTap,
    );
  }

  Widget _divider() {
    return const Divider(height: 1);
  }
}
