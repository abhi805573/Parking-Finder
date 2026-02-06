import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:parkme/Booking/razorpay_webview.dart';
import 'package:parkme/booking/BookingSuccessful.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import 'package:twilio_flutter/twilio_flutter.dart';

class BookingConfirmation extends StatefulWidget {
  final QueryDocumentSnapshot spot;

  const BookingConfirmation({super.key, required this.spot});

  @override
  State<BookingConfirmation> createState() =>
      _BookingConfirmationState();
}

class _BookingConfirmationState
    extends State<BookingConfirmation> {

  late TimeOfDay checkIn;
  late TimeOfDay checkOut;
  late DateTime date;

  String? selectedVehicle;
  List<String> vehicles = [];

  final formatter = DateFormat('dd-MM-yyyy');

  late TwilioFlutter twilio;

  @override
  void initState() {
    super.initState();

    checkIn = TimeOfDay.now();
    checkOut = TimeOfDay(
        hour: (TimeOfDay.now().hour + 1) % 24,
        minute: TimeOfDay.now().minute);

    date = DateTime.now();

    loadVehicles();

    twilio = TwilioFlutter(
      accountSid: "XXXX",
      authToken: "XXXX",
      twilioNumber: "XXXX",
    );
  }

  // ================= VEHICLES =================

  void loadVehicles() async {
    final data = await FirebaseFirestore.instance
        .collection('vehicles')
        .where("uid",
            isEqualTo:
                FirebaseAuth.instance.currentUser?.uid)
        .get();

    vehicles =
        data.docs.map((e) => e['vehicleNumber'] as String).toList();

    setState(() {});
  }

  // ================= TIME PICKER =================

  Future pickTime(bool isCheckIn) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: isCheckIn ? checkIn : checkOut,
    );

    if (picked == null) return;

    setState(() {
      if (isCheckIn) {
        checkIn = picked;
      } else {
        checkOut = picked;
      }
    });
  }

  // ================= PRICE CALC =================

  int calculatePrice() {
    int inMin =
        checkIn.hour * 60 + checkIn.minute;

    int outMin =
        checkOut.hour * 60 + checkOut.minute;

    // midnight support
    if (outMin <= inMin) {
      outMin += 24 * 60;
    }

    int mins = outMin - inMin;

    return ((mins / 60) *
            widget.spot['costPerHour'])
        .round();
  }

  String durationText() {
    int inMin =
        checkIn.hour * 60 + checkIn.minute;

    int outMin =
        checkOut.hour * 60 + checkOut.minute;

    if (outMin <= inMin) {
      outMin += 24 * 60;
    }

    int mins = outMin - inMin;

    int hr = mins ~/ 60;
    int m = mins % 60;

    return "${hr}h ${m}m";
  }

  // ================= VALIDATION =================

  bool validate() {
    if (selectedVehicle == null) {
      showSnack("Select vehicle");
      return false;
    }

    if (calculatePrice() == 0) {
      showSnack("Invalid time");
      return false;
    }

    return true;
  }

  // ================= PAYMENT =================

  void openPayment() {
    if (!validate()) return;

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => RazorpayWebView(
          amount: calculatePrice(),
          onPaymentSuccess: (id) =>
              saveBooking(true, id),
          onPaymentFailure: () =>
              showSnack("Payment Failed"),
        ),
      ),
    );
  }

  void showSnack(String msg) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(msg)));
  }

  // ================= SAVE =================

  void saveBooking(bool paid, String? txn) async {
    if (!validate()) return;

    final reservations =
        FirebaseFirestore.instance.collection(
            'reservations');

    final centre =
        FirebaseFirestore.instance.collection(
            'parkingCenters');

    final doc = await reservations.add({
      'centre': widget.spot['name'],
      'vehicleNumber': selectedVehicle,
      'date': formatter.format(date),
      'checkin': checkIn.format(context),
      'checkout': checkOut.format(context),
      'cost': calculatePrice(),
      'paymentMethod':
          paid ? 'Online' : 'Arrival',
      'transactionID': txn,
      'uid':
          FirebaseAuth.instance.currentUser?.uid,
    });

    centre.doc(widget.spot.id).update({
      'occupiedSpots':
          widget.spot['occupiedSpots'] + 1
    });

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => BookingSuccessful(
          data: {
            'ticketID': doc.id,
            'centre': widget.spot['name'],
            'vehicleNumber':
                selectedVehicle,
            'date':
                formatter.format(date),
            'transactionID':
                txn ?? "",
            'checkin':
                checkIn.format(context),
            'checkout':
                checkOut.format(context),
            'cost':
                calculatePrice()
                    .toString(),
          },
        ),
      ),
    );
  }

  // ================= UI =================

  @override
  Widget build(BuildContext context) {

    int slotsLeft =
        widget.spot['totalSpots'] -
            widget.spot['occupiedSpots'];

    return Scaffold(
      appBar: AppBar(
          title: const Text(
              "Booking Confirmation")),

      body: SingleChildScrollView(
        padding:
            const EdgeInsets.all(16),
        child: Column(
          children: [

            // ===== HEADER CARD =====

            Card(
              elevation: 6,
              shape:
                  RoundedRectangleBorder(
                borderRadius:
                    BorderRadius.circular(
                        16),
              ),
              child: Column(
                children: [

                  ClipRRect(
                    borderRadius:
                        const BorderRadius
                            .vertical(
                      top:
                          Radius.circular(
                              16),
                    ),
                    child: widget.spot[
                                'name'] ==
                            "City Mall Parking"
                        ? Image.asset(
                            "assets/images/slots_car.png",
                            height: 150,
                            width:
                                double.infinity,
                            fit:
                                BoxFit.cover,
                          )
                        : Container(
                            height: 150,
                            color: Colors
                                .grey.shade300,
                            child:
                                const Center(
                              child: Icon(
                                  Icons
                                      .local_parking,
                                  size: 50,
                                  color: Colors
                                      .grey),
                            ),
                          ),
                  ),

                  Padding(
                    padding:
                        const EdgeInsets
                            .all(12),
                    child: Column(
                      children: [

                        Text(
                            widget.spot[
                                'name'],
                            style: const TextStyle(
                                fontSize:
                                    20,
                                fontWeight:
                                    FontWeight
                                        .bold)),

                        Text(widget.spot[
                            'address']),

                        const SizedBox(
                            height: 6),

                        Row(
                          mainAxisAlignment:
                              MainAxisAlignment
                                  .spaceBetween,
                          children: [

                            Chip(
                              label: Text(
                                  "$slotsLeft slots"),
                              backgroundColor:
                                  Colors
                                      .orange,
                            ),

                            Chip(
                              label: Text(
                                  "₹ ${widget.spot['costPerHour']}/hr"),
                              backgroundColor:
                                  Colors
                                      .green,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // ===== TIME =====

            Row(
              mainAxisAlignment:
                  MainAxisAlignment
                      .spaceBetween,
              children: [

                timeCard(
                    "Check-in",
                    checkIn,
                    () =>
                        pickTime(true)),

                timeCard(
                    "Check-out",
                    checkOut,
                    () =>
                        pickTime(false)),
              ],
            ),

            const SizedBox(height: 16),

            // ===== VEHICLE =====

            Card(
              child: Padding(
                padding:
                    const EdgeInsets
                        .all(12),
                child:
                    DropdownButtonFormField(
                  hint: const Text(
                      "Choose Vehicle"),
                  value:
                      selectedVehicle,
                  items: vehicles
                      .map((v) =>
                          DropdownMenuItem(
                            value: v,
                            child:
                                Text(v),
                          ))
                      .toList(),
                  onChanged: (v) =>
                      setState(() =>
                          selectedVehicle =
                              v),
                ),
              ),
            ),

            const SizedBox(height: 16),

            // ===== SUMMARY =====

            Card(
              child: Padding(
                padding:
                    const EdgeInsets
                        .all(16),
                child: Column(
                  children: [

                    Text(
                        "Duration: ${durationText()}"),

                    const SizedBox(
                        height: 6),

                    Text(
                        "Rate: ₹ ${widget.spot['costPerHour']}/hr"),

                    const Divider(),

                    Text(
                      "TOTAL ₹ ${calculatePrice()}",
                      style:
                          const TextStyle(
                        fontSize: 22,
                        fontWeight:
                            FontWeight
                                .bold,
                        color: Colors
                            .green,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),

            // ===== BUTTONS =====

            Row(
              children: [

                Expanded(
                  child:
                      ElevatedButton(
                    onPressed: () =>
                        saveBooking(
                            false, null),
                    child: const Text(
                        "PAY AT LOCATION"),
                  ),
                ),

                const SizedBox(
                    width: 8),

                Expanded(
                  child:
                      ElevatedButton(
                    style:
                        ElevatedButton
                            .styleFrom(
                      backgroundColor:
                          Colors.green,
                    ),
                    onPressed:
                        openPayment,
                    child: const Text(
                        "PAY NOW"),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget timeCard(
      String label,
      TimeOfDay time,
      VoidCallback tap) {
    return GestureDetector(
      onTap: tap,
      child: Card(
        child: Padding(
          padding:
              const EdgeInsets.all(
                  12),
          child: Column(
            children: [

              Text(label),

              const SizedBox(
                  height: 6),

              Text(
                time.format(context),
                style:
                    const TextStyle(
                  fontSize: 18,
                  fontWeight:
                      FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
