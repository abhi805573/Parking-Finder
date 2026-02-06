import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:geolocator/geolocator.dart';

import 'package:parkme/booking/Booking_Confirmation.dart';

class MapView extends StatefulWidget {
  @override
  State<MapView> createState() => _MapViewState();
}

class _MapViewState extends State<MapView> {
  final FirebaseFirestore firestore = FirebaseFirestore.instance;

  LatLng? currentLocation;
  List<Marker> markers = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    initEverything();
  }

  Future<void> initEverything() async {
    await getLiveLocation();
    await loadMarkers();
    setState(() => loading = false);
  }

  // ✅ Get GPS location safely
  Future<void> getLiveLocation() async {
    try {
      bool serviceEnabled =
          await Geolocator.isLocationServiceEnabled();

      if (!serviceEnabled) return;

      LocationPermission permission =
          await Geolocator.checkPermission();

      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission ==
              LocationPermission.denied ||
          permission ==
              LocationPermission.deniedForever) {
        return;
      }

      Position pos =
          await Geolocator.getCurrentPosition(
              desiredAccuracy:
                  LocationAccuracy.high);

      currentLocation =
          LatLng(pos.latitude, pos.longitude);
    } catch (e) {
      print("GPS Error: $e");
    }
  }

  // ✅ Load markers safely (CRASH FIX)
  Future<void> loadMarkers() async {
    try {
      final snapshot = await firestore
          .collection('parkingCenters')
          .get();

      List<Marker> temp = [];

      for (var doc in snapshot.docs) {
        final data = doc.data();

        try {
          // 👉 Validate required fields
          if (!data.containsKey('latitude') ||
              !data.containsKey('longitude') ||
              !data.containsKey('totalSpots') ||
              !data.containsKey('occupiedSpots')) {
            print("⚠ Skipping bad doc: ${doc.id}");
            continue;
          }

          final lat = data['latitude'];
          final lng = data['longitude'];

          if (lat is! num || lng is! num) {
            print(
                "❌ Wrong lat/lng type: ${doc.id}");
            continue;
          }

          int total =
              (data['totalSpots'] as num)
                  .toInt();

          int occupied =
              (data['occupiedSpots'] as num)
                  .toInt();

          int slotsLeft =
              total - occupied;

          temp.add(
            Marker(
              point: LatLng(
                  lat.toDouble(),
                  lng.toDouble()),
              width: 90,
              height: 90,
              child: InkWell(
                onTap: () =>
                    showParkingPopup(
                        doc, slotsLeft),
                child: Container(
                  decoration:
                      BoxDecoration(
                    color: Colors.white,
                    shape:
                        BoxShape.circle,
                    boxShadow: const [
                      BoxShadow(
                          blurRadius: 8,
                          color: Colors
                              .black26)
                    ],
                  ),
                  padding:
                      const EdgeInsets
                          .all(12),
                  child: Icon(
                    Icons.local_parking,
                    color: slotsLeft == 0
                        ? Colors.red
                        : Colors.green,
                    size: 55,
                  ),
                ),
              ),
            ),
          );

          print(
              "✅ Loaded: ${data['name']}");
        } catch (e) {
          print(
              "🔥 Error loading ${doc.id}: $e");
        }
      }

      setState(() => markers = temp);
    } catch (e) {
      print("Marker Load Error: $e");
    }
  }

  // ✅ Bottom popup
  void showParkingPopup(
      QueryDocumentSnapshot spot,
      int slotsLeft) {
    final data = spot.data()
        as Map<String, dynamic>;

    showModalBottomSheet(
      context: context,
      shape:
          const RoundedRectangleBorder(
        borderRadius:
            BorderRadius.vertical(
                top:
                    Radius.circular(
                        20)),
      ),
      builder: (_) => Container(
        padding:
            const EdgeInsets.all(20),
        height: 280,
        child: Column(
          crossAxisAlignment:
              CrossAxisAlignment
                  .start,
          children: [
            Text(
              data['name'] ??
                  "Parking",
              style:
                  const TextStyle(
                fontSize: 22,
                fontWeight:
                    FontWeight.bold,
              ),
            ),
            const SizedBox(
                height: 6),
            Text(
              data['address'] ??
                  "",
              style: const TextStyle(
                  color:
                      Colors.grey),
            ),
            const SizedBox(
                height: 20),

            Row(
              mainAxisAlignment:
                  MainAxisAlignment
                      .spaceAround,
              children: [
                Column(
                  children: [
                    const Text(
                        "₹ Per Hour",
                        style:
                            TextStyle(
                          fontWeight:
                              FontWeight
                                  .bold,
                        )),
                    Text(
                        "₹${data['costPerHour']}"),
                  ],
                ),
                Column(
                  children: [
                    const Text(
                        "Slots Left",
                        style:
                            TextStyle(
                          fontWeight:
                              FontWeight
                                  .bold,
                        )),
                    Text(
                        "$slotsLeft"),
                  ],
                ),
              ],
            ),

            const Spacer(),

            SizedBox(
              width:
                  double.infinity,
              height: 50,
              child:
                  ElevatedButton(
                style: ElevatedButton
                    .styleFrom(
                        backgroundColor:
                            Colors
                                .green),
                onPressed: () {
                  Navigator.pop(
                      context);

                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          BookingConfirmation(
                              spot:
                                  spot),
                    ),
                  );
                },
                child: const Text(
                  "RESERVE SLOT",
                  style: TextStyle(
                      fontSize: 16,
                      fontWeight:
                          FontWeight
                              .bold),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(
      BuildContext context) {
    if (loading ||
        currentLocation ==
            null) {
      return const Center(
          child:
              CircularProgressIndicator());
    }

    return FlutterMap(
      options: MapOptions(
        initialCenter:
            currentLocation!,
        initialZoom: 14,
      ),
      children: [
        TileLayer(
          urlTemplate:
              "https://a.tile.openstreetmap.de/{z}/{x}/{y}.png",
          userAgentPackageName:
              "com.example.parkme",
        ),

        MarkerLayer(
            markers: markers),

        MarkerLayer(
          markers: [
            Marker(
              point:
                  currentLocation!,
              width: 90,
              height: 90,
              child: const Icon(
                Icons
                    .person_pin_circle,
                color:
                    Colors.red,
                size: 65,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
