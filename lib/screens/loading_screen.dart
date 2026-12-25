import 'package:flutter/material.dart';
import '../data/database.dart';
import '../models/user.dart';
import '../widgets/brand.dart';
import 'store_screen.dart';

/// تظهر بعد تسجيل الدخول ثم تفتح المتجر
class LoadingScreen extends StatefulWidget {
  const LoadingScreen({super.key, required this.user});
  final AppUser user;
  @override
  State<LoadingScreen> createState() => _LoadingScreenState();
}

class _LoadingScreenState extends State<LoadingScreen> {
  static const _duration = Duration(milliseconds: 2500);

  @override
  void initState() {
    super.initState();
    _openStore();
  }

  Future<void> _openStore() async {
    final wait = Future<void>.delayed(_duration);
    try {
      await AppDatabase.instance.getPerfumes();
    } catch (_) {
      // شاشة المتجر تعرض رسالة الخطأ إن وجد
    }
    await wait;
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => StoreScreen(user: widget.user)),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        body: Container(
          alignment: Alignment.center,
          decoration: const BoxDecoration(
            gradient: RadialGradient(colors: [emerald, night], radius: 0.8),
          ),
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: 1),
            duration: _duration,
            builder: (_, value, __) => Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Transform.scale(
                  scale: 0.8 + 0.2 * Curves.easeOut.transform(value),
                  child: const BrandLogo(size: 130),
                ),
                const SizedBox(height: 22),
                const BrandTitle(size: 38),
                const SizedBox(height: 8),
                Text('أهلاً ${widget.user.name}، نجهّز لك المتجر...',
                    style: const TextStyle(color: Colors.white70)),
                const SizedBox(height: 28),
                SizedBox(
                  width: 200,
                  child: LinearProgressIndicator(
                    value: value,
                    minHeight: 6,
                    color: lightGold,
                    backgroundColor: Colors.white24,
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
}
