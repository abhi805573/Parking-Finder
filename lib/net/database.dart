import 'package:cloud_firestore/cloud_firestore.dart';

class DatabaseService {
  final String uid;

  DatabaseService({required this.uid});

  final CollectionReference vehiclesCollection =
      FirebaseFirestore.instance.collection('vehicles');

  Future<void> updateUserData(
      String title, String owner, String vehicleNumber) async {
    await vehiclesCollection.doc().set({
      'title': title,
      'owner': owner,
      'vehicleNumber': vehicleNumber,
      'uid': uid,
    });
  }
}
