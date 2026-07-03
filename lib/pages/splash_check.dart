import 'package:flutter/material.dart';
import '../services/session_service.dart';
import '../cubit/obat_cubit.dart';
import 'home_page.dart';
import 'login_page.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class SplashCheck extends StatefulWidget {
  const SplashCheck({super.key});

  @override
  State<SplashCheck> createState() => _SplashCheckState();
}

class _SplashCheckState extends State<SplashCheck> {
  @override
  void initState() {
    super.initState();
    checkLogin();
  }

  void checkLogin() async {
    final userId = await SessionService.getUserId();

    await Future.delayed(const Duration(seconds: 1));

    if (!mounted) return;

    if (userId != null) {
      context.read<ObatCubit>().setUser(userId);

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const HomePage()),
      );
    } else {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const LoginPage()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.medication, size: 80, color: Colors.deepPurple),
            SizedBox(height: 10),
            Text(
              "MedReminder",
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 20),
            CircularProgressIndicator(),
          ],
        ),
      ),
    );
  }
}