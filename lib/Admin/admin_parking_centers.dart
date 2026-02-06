import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AdminParkingCenters extends StatelessWidget {
  const AdminParkingCenters({super.key});

  @override
  Widget build(BuildContext context) {

    return StreamBuilder<QuerySnapshot>(

      /// ✅ Correct collection
      stream: FirebaseFirestore.instance
          .collection("parkingCenters")
          .snapshots(),

      builder: (context, snapshot) {

        if (!snapshot.hasData) {
          return const Center(
              child: CircularProgressIndicator());
        }

        final docs = snapshot.data!.docs;

        if (docs.isEmpty) {
          return const Center(
              child: Text("No parking centers found"));
        }

        return ListView.builder(
          padding: const EdgeInsets.all(12),
          itemCount: docs.length,
          itemBuilder: (_, i) {

            final data =
                docs[i].data() as Map<String, dynamic>? ?? {};

            /// ✅ Safe reads
            final name =
                data["name"] ?? "Unknown";

            final address =
                data["address"] ?? "";

            final total =
                data["totalSpots"] ?? 0;

            final occupied =
                data["occupiedSpots"] ?? 0;

            return Card(
              elevation: 3,
              margin:
                  const EdgeInsets.only(bottom: 12),

              child: ListTile(

                leading: const CircleAvatar(
                  backgroundColor: Colors.green,
                  child: Icon(Icons.local_parking,
                      color: Colors.white),
                ),

                title: Text(name),

                subtitle: Text(
                  "$address\n"
                  "Occupied: $occupied / $total",
                ),

                trailing: IconButton(
                  icon: const Icon(
                      Icons.delete,
                      color: Colors.red),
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
