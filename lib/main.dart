import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';        // 👈 YE MOST IMPORTANT
import 'appLanding/splashscreen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // ✅ CORRECT INITIALIZATION
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Park ME',

      theme: ThemeData(
        useMaterial3: true,
        primarySwatch: Colors.blue,
      ),

      home: const Splash(),

      debugShowCheckedModeBanner: false,
    );
  }
}
