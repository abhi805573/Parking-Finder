import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../constant.dart';

class ResetPassword extends StatelessWidget {
  ResetPassword({Key? key}) : super(key: key);

  final TextEditingController _emailController = TextEditingController();
  final FirebaseAuth _auth = FirebaseAuth.instance;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[

              const SizedBox(height: 50),

              Center(
                child: Image.asset("assets/images/parkmeLogo.png"),
              ),

              const SizedBox(height: 50),

              const Center(
                child: Text(
                  "Forgot Password?",
                  style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold),
                ),
              ),

              const SizedBox(height: 6),

              const Center(
                child: Text(
                  "Enter your email address below and we’ll send you instruction on how to change your password.",
                  style: TextStyle(
                      fontSize: 16,
                      color: Colors.grey),
                ),
              ),

              const SizedBox(height: 40),

              TextField(
                controller: _emailController,
                decoration: InputDecoration(
                  labelText: "Email ID",
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(5),
                    borderSide:
                        BorderSide(color: Colors.grey.shade300),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(5),
                    borderSide:
                        BorderSide(color: kprimaryColor),
                  ),
                ),
              ),

              const SizedBox(height: 20),

              SizedBox(
                height: 50,
                width: double.infinity,

                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: kprimaryColor,
                  ),

                  onPressed: () async {
                    await _auth.sendPasswordResetEmail(
                        email: _emailController.text.trim());

                    Navigator.of(context).pop();
                  },

                  child: const Text(
                    "SUBMIT",
                    style: TextStyle(color: Colors.white),
                  ),
                ),
              ),

              const SizedBox(height: 30),

              Align(
                alignment: Alignment.center,

                child: TextButton(
                  child: const Text(
                    'Back to Sign-in',
                    style: TextStyle(color: Colors.grey),
                  ),

                  onPressed: () {
                    Navigator.of(context).pop();
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
