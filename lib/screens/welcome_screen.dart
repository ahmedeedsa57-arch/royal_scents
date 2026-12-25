import 'package:flutter/material.dart';
import '../widgets/brand.dart';
import '../models/user.dart';
import 'loading_screen.dart';
import 'login_screen.dart';

/// أول شاشة في التطبيق
class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  void _open(BuildContext context, Widget page) => Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => page),
      );

  @override
  Widget build(BuildContext context) => Scaffold(
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 48, vertical: 24),
            child: Column(
              children: [
                const SizedBox(height: 24),
                const BrandTitle(size: 46),
                const SizedBox(height: 4),
                const Text(
                  'جوهر الفخامة',
                  style: TextStyle(color: ivory, fontSize: 18),
                ),
                Expanded(child: Image.asset('assets/images/welcome.png')),
                GoldButton(
                  text: 'اكتشف العطور',
                  icon: Icons.auto_awesome_outlined,
                  onPressed: () => _open(context, const LoginScreen()),
                ),
                TextButton(
                  onPressed: () => _open(context, const LoadingScreen(user: AppUser.guest)),
                  child: const Text(
                    'الدخول كزائر',
                    style: TextStyle(decoration: TextDecoration.underline),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
}
