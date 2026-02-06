import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AdminUsers extends StatelessWidget {
  const AdminUsers({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection("Users")
          .snapshots(),
      builder: (context, snapshot) {

        if (!snapshot.hasData) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }

        final users = snapshot.data!.docs;

        if (users.isEmpty) {
          return const Center(
            child: Text("No users found"),
          );
        }

        return ListView.builder(
          itemCount: users.length,
          itemBuilder: (_, i) {

            final data =
                users[i].data() as Map<String, dynamic>? ?? {};

            final name =
                data["displayName"] ?? "Unknown";

            final email =
                data["email"] ?? "No email";

            final role =
                data["role"] ?? "user";

            final isAdmin = role == "admin";

            return Card(
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor:
                      isAdmin ? Colors.red : Colors.blue,
                  child: Icon(
                    isAdmin
                        ? Icons.admin_panel_settings
                        : Icons.person,
                    color: Colors.white,
                  ),
                ),

                title: Text(name),

                subtitle: Text("$role • $email"),

                trailing: isAdmin
                    ? const Text(
                        "ADMIN",
                        style: TextStyle(
                          color: Colors.red,
                          fontWeight: FontWeight.bold,
                        ),
                      )
                    : IconButton(
                        icon: const Icon(
                          Icons.delete,
                          color: Colors.red,
                        ),
                        onPressed: () =>
                            users[i].reference.delete(),
                      ),
              ),
            );
          },
        );
      },
    );
  }
}
