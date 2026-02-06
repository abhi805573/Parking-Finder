import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../constant.dart';

class ChangePassword extends StatefulWidget {
  final User user;

  const ChangePassword({Key? key, required this.user}) : super(key: key);

  @override
  _ChangePasswordState createState() => _ChangePasswordState();
}

class _ChangePasswordState extends State<ChangePassword> {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  bool _showNewPassword = false;
  bool _showRepeatPassword = false;

  final TextEditingController _currentPasswordController =
      TextEditingController();
  final TextEditingController _newPasswordController =
      TextEditingController();
  final TextEditingController _repeatPasswordController =
      TextEditingController();

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _currentPasswordController.dispose();
    _newPasswordController.dispose();
    _repeatPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    bool checkCurrentPasswordValid = true;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: kprimaryColor,
        title: const Text('Update Password'),
        elevation: 0,
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: SafeArea(
          child: Form(
            key: _formKey,
            child: Column(
              children: <Widget>[
                const SizedBox(height: 20),

                // CURRENT PASSWORD
                TextFormField(
                  controller: _currentPasswordController,
                  validator: (value) {
                    return checkCurrentPasswordValid
                        ? null
                        : "Incorrect password";
                  },
                  decoration: _inputDecoration("Current Password"),
                ),

                const SizedBox(height: 20),

                // NEW PASSWORD
                TextFormField(
                  controller: _newPasswordController,
                  obscureText: !_showNewPassword,
                  decoration: _inputDecoration("New Password").copyWith(
                    suffixIcon: IconButton(
                      icon: Icon(
                        _showNewPassword
                            ? Icons.visibility_off
                            : Icons.visibility,
                        color: Colors.grey.shade400,
                      ),
                      onPressed: () {
                        setState(() {
                          _showNewPassword = !_showNewPassword;
                        });
                      },
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                // REPEAT PASSWORD
                TextFormField(
                  controller: _repeatPasswordController,
                  obscureText: !_showRepeatPassword,
                  validator: (value) {
                    return _newPasswordController.text.trim() ==
                            value!.trim()
                        ? null
                        : "Your password doesn't match";
                  },
                  decoration: _inputDecoration("Repeat New Password").copyWith(
                    suffixIcon: IconButton(
                      icon: Icon(
                        _showRepeatPassword
                            ? Icons.visibility_off
                            : Icons.visibility,
                        color: Colors.grey.shade400,
                      ),
                      onPressed: () {
                        setState(() {
                          _showRepeatPassword = !_showRepeatPassword;
                        });
                      },
                    ),
                  ),
                ),

                const SizedBox(height: 40),

                SizedBox(
                  height: 50,
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: kprimaryColor,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(5),
                      ),
                    ),
                    onPressed: () async {
                      checkCurrentPasswordValid =
                          await validatePassword(
                              _currentPasswordController.text.trim());

                      if (_formKey.currentState!.validate()) {
                        await widget.user.updatePassword(
                            _newPasswordController.text.trim());

                        Navigator.pop(context);
                      }
                    },
                    child: const Text(
                      "SAVE",
                      style:
                          TextStyle(color: kBtnTextColor, fontSize: 18),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  InputDecoration _inputDecoration(String label) {
    return InputDecoration(
      labelText: label,
      labelStyle: TextStyle(
          fontSize: 14,
          color: Colors.grey.shade400,
          fontWeight: FontWeight.w600),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(5),
        borderSide: BorderSide(color: Colors.grey.shade300),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(5),
        borderSide: const BorderSide(color: kprimaryColor),
      ),
    );
  }

  Future<bool> validatePassword(String password) async {
    User? firebaseUser = _auth.currentUser;

    if (firebaseUser == null) return false;

    AuthCredential authCredentials =
        EmailAuthProvider.credential(
      email: firebaseUser.email!,
      password: password,
    );

    try {
      UserCredential result =
          await firebaseUser.reauthenticateWithCredential(
              authCredentials);

      return result.user != null;
    } catch (e) {
      return false;
    }
  }
}
