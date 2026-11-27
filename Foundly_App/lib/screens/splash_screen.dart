import 'package:flutter/material.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();

    // Wait 2 seconds, then navigate to Profile.
    Future.delayed(const Duration(seconds: 2), () {
      if (!mounted) return;

      Navigator.pushReplacementNamed(context, '/home');
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            center: Alignment.topLeft,
            radius: 1.1,
            colors: [Color(0xFFEAF3FF), Colors.white, Colors.white],
            stops: [0.0, 0.45, 1.0],
          ),
        ),
        child: SafeArea(
          child: Stack(
            children: [
              Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Image.asset(
                      'assets/images/foundly_logo.png',
                      width: 300,
                      fit: BoxFit.contain,
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Scan. Report. Reunite.',
                      style: TextStyle(
                        fontSize: 16,
                        color: Color(0xFF536A99),
                        letterSpacing: 0.2,
                      ),
                    ),
                  ],
                ),
              ),
              Positioned(
                bottom: 35,
                left: 0,
                right: 0,
                child: Center(
                  child: SizedBox(
                    width: 85,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(20),
                      child: const LinearProgressIndicator(
                        value: 0.65,
                        minHeight: 4,
                        backgroundColor: Color(0xFFE1EAF8),
                        valueColor: AlwaysStoppedAnimation<Color>(
                          Color(0xFF1265FF),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
