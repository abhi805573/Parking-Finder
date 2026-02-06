import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';

import 'package:parkme/authentication/signUp.dart';
import 'package:parkme/constant.dart';
import 'package:parkme/appLanding/splashscreen.dart';
import 'reset_password.dart';

import 'package:google_sign_in/google_sign_in.dart';

class SignIn extends StatefulWidget {
  const SignIn({Key? key}) : super(key: key);

  @override
  State<SignIn> createState() => _SignInState();
}

class _SignInState extends State<SignIn> {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  bool _showPassword = false;
  bool _isLoading = false;

  GoogleSignIn? _googleSignIn;

  @override
  void initState() {
    super.initState();

    if (!kIsWeb) {
      _googleSignIn = GoogleSignIn(scopes: ['email']);
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  /// ================= EMAIL LOGIN =================
  Future<void> _signInWithEmailAndPassword() async {
    if (_emailController.text.isEmpty ||
        _passwordController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Enter email & password")),
      );
      return;
    }

    try {
      setState(() => _isLoading = true);

      await _auth.signInWithEmailAndPassword(
        email: _emailController.text.trim(),
        password: _passwordController.text.trim(),
      );

      /// 🔥 ALWAYS go to Splash → role router
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const Splash()),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Invalid credentials")),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  /// ================= GOOGLE LOGIN =================
  Future<void> signInWithGoogle() async {
    if (kIsWeb) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Google Sign-In disabled on Web")),
      );
      return;
    }

    try {
      final googleUser = await _googleSignIn!.signIn();
      if (googleUser == null) return;

      final googleAuth = await googleUser.authentication;

      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      await _auth.signInWithCredential(credential);

      /// 🔥 Go to Splash → role router
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const Splash()),
      );
    } catch (_) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Google Sign-In failed")),
      );
    }
  }

  /// ================= UI =================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kprimaryBgColor,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            const SizedBox(height: 60),

            Image.asset("assets/images/parkmeLogo.png", height: 120),

            const SizedBox(height: 40),

            TextField(
              controller: _emailController,
              decoration: const InputDecoration(labelText: "Email"),
            ),

            const SizedBox(height: 16),

            TextField(
              controller: _passwordController,
              obscureText: !_showPassword,
              decoration: InputDecoration(
                labelText: "Password",
                suffixIcon: IconButton(
                  icon: Icon(_showPassword
                      ? Icons.visibility_off
                      : Icons.visibility),
                  onPressed: () =>
                      setState(() => _showPassword = !_showPassword),
                ),
              ),
            ),

            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => ResetPassword()),
                  );
                },
                child: Text(
                  "Forgot Password?",
                  style: TextStyle(color: kprimaryColor),
                ),
              ),
            ),

            const SizedBox(height: 10),

            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                    backgroundColor: kprimaryColor),
                onPressed:
                    _isLoading ? null : _signInWithEmailAndPassword,
                child: _isLoading
                    ? const CircularProgressIndicator(
                        color: Colors.white)
                    : const Text("SIGN IN"),
              ),
            ),

            const SizedBox(height: 20),

            if (!kIsWeb)
              GestureDetector(
                onTap: signInWithGoogle,
                child: Image.asset(
                  "assets/images/google.png",
                  width: 40,
                ),
              ),

            const SizedBox(height: 20),

            TextButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const SignUp()),
                );
              },
              child: Text(
                "Don't have an account? SIGN UP",
                style: TextStyle(color: kprimaryColor),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
