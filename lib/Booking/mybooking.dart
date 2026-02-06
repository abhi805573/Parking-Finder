import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../constant.dart';
import 'BookingSuccessful.dart';
import 'package:intl/intl.dart';

class MyBooking extends StatefulWidget {
  const MyBooking({super.key});

  @override
  State<MyBooking> createState() => _MyBookingState();
}

class _MyBookingState extends State<MyBooking> {

  /// 🔥 check expired booking
  bool isExpired(String checkout) {
    try {
      final now = DateTime.now();

      final parsed =
          DateFormat("hh:mm a").parse(checkout);

      final end = DateTime(
        now.year,
        now.month,
        now.day,
        parsed.hour,
        parsed.minute,
      );

      return now.isAfter(end);
    } catch (_) {
      return false;
    }
  }

  @override
  Widget build(BuildContext context) {

    final uid =
        FirebaseAuth.instance.currentUser?.uid;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: kprimaryColor,
        title: const Text("My Bookings"),
      ),

      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('reservations')
            .where("uid", isEqualTo: uid)
            .snapshots(),

        builder: (context, snapshot) {

          if (!snapshot.hasData) {
            return const Center(
                child:
                    CircularProgressIndicator());
          }

          final docs = snapshot.data!.docs;

          if (docs.isEmpty) {
            return const Center(
                child: Text("No bookings yet"));
          }

          return ListView.builder(
            itemCount: docs.length,
            itemBuilder: (context, i) {

              final doc = docs[i];
              final data =
                  doc.data() as Map<String, dynamic>;

              final expired =
                  isExpired(data['checkout'] ?? "");

              return Card(
                margin:
                    const EdgeInsets.all(12),

                elevation: 5,

                color: expired
                    ? Colors.grey[300]
                    : Colors.white,

                shape: RoundedRectangleBorder(
                    borderRadius:
                        BorderRadius.circular(16)),

                child: Padding(
                  padding:
                      const EdgeInsets.all(14),

                  child: Column(
                    crossAxisAlignment:
                        CrossAxisAlignment.start,
                    children: [

                      /// 🔥 parking name
                      Text(
                        data['centre'],
                        style: const TextStyle(
                            fontSize: 18,
                            fontWeight:
                                FontWeight.bold),
                      ),

                      const SizedBox(height: 6),

                      /// 👤 user
                      Text(
                          "User: ${FirebaseAuth.instance.currentUser?.displayName ?? "Guest"}"),

                      /// 🚗 vehicle
                      Text(
                          "Vehicle: ${data['vehicleNumber']}"),

                      /// ⏰ time
                      Text(
                          "Time: ${data['checkin']} → ${data['checkout']}"),

                      /// 📅 date
                      Text(
                          "Date: ${data['date']}"),

                      /// 💰 charges
                      Text(
                          "Charges: ₹${data['cost']}"),

                      const SizedBox(height: 8),

                      /// 🔥 status badge
                      Chip(
                        label: Text(
                          expired
                              ? "Expired"
                              : "Active",
                        ),
                        backgroundColor:
                            expired
                                ? Colors.red
                                : Colors.green,
                        labelStyle:
                            const TextStyle(
                                color:
                                    Colors.white),
                      ),

                      const SizedBox(height: 10),

                      Row(
                        children: [

                          /// 🗑 delete button
                          if (!expired)
                            Expanded(
                              child:
                                  ElevatedButton.icon(
                                icon: const Icon(
                                    Icons.delete),
                                label: const Text(
                                    "Delete"),
                                style: ElevatedButton
                                    .styleFrom(
                                  backgroundColor:
                                      Colors.red,
                                ),
                                onPressed: () async {

                                  await FirebaseFirestore
                                      .instance
                                      .collection(
                                          'reservations')
                                      .doc(doc.id)
                                      .delete();
                                },
                              ),
                            ),

                          const SizedBox(width: 8),

                          /// 🎟 ticket button
                          Expanded(
                            child:
                                ElevatedButton.icon(
                              icon: const Icon(
                                  Icons.receipt),
                              label:
                                  const Text(
                                      "Ticket"),
                              style:
                                  ElevatedButton
                                      .styleFrom(
                                backgroundColor:
                                    kprimaryColor,
                              ),
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) =>
                                        BookingSuccessful(
                                      data: {
                                        'ticketID':
                                            doc.id,
                                        ...data
                                      },
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
