import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:parkme/constant.dart';
import 'package:parkme/net/database.dart';

class AddVehicle extends StatefulWidget {
  @override
  State<AddVehicle> createState() => _AddVehicleState();
}

class _AddVehicleState extends State<AddVehicle> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _vehicleName = TextEditingController();
  final TextEditingController _vehicleNum = TextEditingController();
  final TextEditingController _ownerName = TextEditingController();
  
  
  @override
  void dispose() {
    _vehicleName.dispose();
    _vehicleNum.dispose();
    _ownerName.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: kprimaryColor,
        title: const Text('Add Vehicle'),
        centerTitle: true,
      ),
      body: Form(
        key: _formKey,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: Column(
            children: [
              const SizedBox(height: 20),

              TextFormField(
                controller: _vehicleName,
                validator: (v) =>
                    v == null || v.isEmpty ? "This field must not be empty" : null,
                decoration: const InputDecoration(labelText: "Vehicle Name"),
              ),

              const SizedBox(height: 20),

              TextFormField(
                controller: _ownerName,
                validator: (v) =>
                    v == null || v.isEmpty ? "This field must not be empty" : null,
                decoration: const InputDecoration(labelText: "Owner Name"),
              ),

              const SizedBox(height: 20),

              TextFormField(
                controller: _vehicleNum,
                validator: (v) =>
                    v == null || v.isEmpty ? "This field must not be empty" : null,
                decoration: const InputDecoration(labelText: "Vehicle Number"),
              ),

              const SizedBox(height: 20),

              SizedBox(
                height: 50,
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: kprimaryColor),
                  onPressed: () {
                    if (_formKey.currentState!.validate()) {
                      addVehicleToDatabase(
                        _vehicleName.text.trim(),
                        _ownerName.text.trim(),
                        _vehicleNum.text.trim(),
                      );
                    }
                  },
                  child: const Text("ADD"),
                ),
              )
            ],
          ),
        ),
      ),
    );
  }

  void addVehicleToDatabase(vehicle, owner, number) async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) return;

    await DatabaseService(uid: user.uid)
        .updateUserData(vehicle, owner, number)
        .then((_) => Navigator.pop(context));
  }
}
