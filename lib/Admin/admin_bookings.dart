import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../constant.dart';

class AdminBookings extends StatelessWidget {
  const AdminBookings({super.key});

  String formatDate(dynamic date) {
    if (date == null) return "No date";

    if (date is Timestamp) {
      final d = date.toDate();
      return "${d.day}/${d.month}/${d.year}";
    }

    return date.toString();
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection("reservations")
          .snapshots(),
      builder: (context, snapshot) {

        /// Loading
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }

        /// Error
        if (snapshot.hasError) {
          return const Center(
            child: Text("Failed to load bookings"),
          );
        }

        final docs = snapshot.data?.docs ?? [];

        /// Empty
        if (docs.isEmpty) {
          return const Center(
            child: Text("No bookings found"),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(12),
          itemCount: docs.length,
          itemBuilder: (_, i) {

            final data =
                docs[i].data() as Map<String, dynamic>? ?? {};

            /// SUPER SAFE READS
            final centre =
                data.containsKey("centre")
                    ? data["centre"].toString()
                    : "Unknown center";

            final userName =
                data.containsKey("userName")
                    ? data["userName"].toString()
                    : "Unknown user";

            final vehicle =
                data.containsKey("vehicleNumber")
                    ? data["vehicleNumber"].toString()
                    : "N/A";

            final date =
                formatDate(data["date"]);

            return Card(
              elevation: 2,
              child: ListTile(
                leading: Icon(
                  Icons.book_online,
                  color: kprimaryColor,
                ),

                title: Text(centre),

                subtitle: Text(
                  "User: $userName\n"
                  "Vehicle: $vehicle\n"
                  "Date: $date",
                ),

                trailing: IconButton(
                  icon: const Icon(
                    Icons.delete,
                    color: Colors.red,
                  ),
                  onPressed: () =>
                      docs[i].reference.delete(),
                ),
              ),
            );
          },
        );
      },
    );
  }
}
