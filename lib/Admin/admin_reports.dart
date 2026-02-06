import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../constant.dart';

class AdminReports extends StatelessWidget {
  const AdminReports({super.key});

  Future<int> count(String name) async {
    final snap =
        await FirebaseFirestore.instance.collection(name).get();
    return snap.docs.length;
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
      future: Future.wait([
        count("Users"),
        count("vehicles"),
        count("parkingCenters"),
        count("reservations"),
      ]),
      builder: (context, snapshot) {

        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        final data = snapshot.data as List<int>;

        return GridView.count(
          padding: const EdgeInsets.all(16),
          crossAxisCount: 2,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          children: [
            card("Users", data[0], Icons.people),
            card("Vehicles", data[1], Icons.directions_car),
            card("Centers", data[2], Icons.local_parking),
            card("Bookings", data[3], Icons.book_online),
          ],
        );
      },
    );
  }

  Widget card(String title, int value, IconData icon) {
    return Card(
      color: Colors.white,
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16)),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 40, color: kprimaryColor),
          const SizedBox(height: 10),
          Text(value.toString(),
              style: const TextStyle(
                  fontSize: 24, fontWeight: FontWeight.bold)),
          Text(title),
        ],
      ),
    );
  }
}
