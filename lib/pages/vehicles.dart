import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:parkme/pages/add_vehicles.dart';
import '../constant.dart';

class GroupViewPage extends StatelessWidget {
  const GroupViewPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final width = MediaQuery.of(context).size.width;

    if (user == null) {
      return const Center(child: Text("User not logged in"));
    }

    return SafeArea(
      child: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('vehicles')
            .where('uid', isEqualTo: user.uid)
            .snapshots(),

        builder: (context, snapshot) {

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final docs = snapshot.data?.docs ?? [];

          return Column(
            children: [

              // ===== TITLE =====
              const SizedBox(height: 15),
              Text(
                "My Vehicles",
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: kprimaryColor,
                  fontSize: 20,
                ),
              ),

              const SizedBox(height: 16),

              // ===== ADD VEHICLE (ALWAYS VISIBLE) =====
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: SizedBox(
                  width: double.infinity,
                  height: 55,
                  child: OutlinedButton.icon(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => AddVehicle(),
                        ),
                      );
                    },
                    icon: const Icon(Icons.add),
                    label: const Text(
                      "Add new vehicle",
                      style: TextStyle(fontSize: 16),
                    ),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: kprimaryColor,
                      side: BorderSide(color: kprimaryColor, width: 2),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 10),

              // ===== CONTENT AREA =====
              Expanded(
                child: docs.isEmpty
                    // ---------- EMPTY STATE (CENTERED) ----------
                    ? Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: const [
                            Icon(
                              Icons.directions_car,
                              size: 80,
                              color: Colors.grey,
                            ),
                            SizedBox(height: 12),
                            Text(
                              "No Vehicles Added",
                              style: TextStyle(
                                fontSize: 16,
                                color: Colors.black54,
                              ),
                            ),
                          ],
                        ),
                      )

                    // ---------- VEHICLE LIST ----------
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 10),
                        itemCount: docs.length,
                        itemBuilder: (context, index) {
                          final data =
                              docs[index].data() as Map<String, dynamic>;

                          return Card(
                            elevation: 2,
                            margin: const EdgeInsets.symmetric(vertical: 8),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: ListTile(
                              leading: const Icon(
                                Icons.directions_car,
                                size: 40,
                                color: Colors.black54,
                              ),
                              title: Text(
                                data['title'] ?? '',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: kprimaryColor,
                                ),
                              ),
                              subtitle: Text(data['owner'] ?? ''),
                            ),
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}
