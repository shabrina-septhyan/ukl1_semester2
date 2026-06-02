import 'package:flutter/material.dart';
import 'screens/auth/splash_screen.dart';

void main() {
  runApp(const HydroPay());
}

class HydroPay extends StatelessWidget {
  const HydroPay({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'HydroPay',
      home: const SplashScreen(),
    );
  }
}