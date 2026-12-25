import 'package:flutter/material.dart';

// ألوان التطبيق كلها هنا
const night = Color(0xff1f2322); // خلفية الصفحات (فحمي)
const emerald = Color(0xff2b5a4a); // أخضر البطاقات
const emeraldDark = Color(0xff22392f); // نهاية تدرج البطاقات
const mint = Color(0xff2f7d62); // الأزرار
const surface = Color(0xff2a312e); // الحقول
const softGreen = Color(0xff34463f);
const gold = Color(0xffe3c1a0); // ذهبي وردي: العناوين والحدود
const lightGold = gold;
const ivory = Color(0xfff5efe6); // النص الأساسي
const muted = Color(0xffb5beb9); // النص الثانوي

/// تدرج البطاقات الأخضر
const cardGradient = LinearGradient(
  begin: Alignment.topRight,
  end: Alignment.bottomLeft,
  colors: [emerald, emeraldDark],
);

/// شعار المتجر: نفس صورة أيقونة التطبيق
class BrandLogo extends StatelessWidget {
  const BrandLogo({super.key, required this.size});
  final double size;

  @override
  Widget build(BuildContext context) => ClipOval(
        child: Image.asset(
          'assets/images/icon.png',
          width: size,
          height: size,
          errorBuilder: (_, __, ___) => Icon(Icons.auto_awesome, color: gold, size: size),
        ),
      );
}

/// اسم المتجر بخط مائل فخم
class BrandTitle extends StatelessWidget {
  const BrandTitle({super.key, this.size = 40});
  final double size;

  @override
  Widget build(BuildContext context) => FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          'Royal Scents',
          textDirection: TextDirection.ltr,
          style: TextStyle(fontFamily: 'Playfair', fontSize: size, color: gold),
        ),
      );
}

class GoldButton extends StatelessWidget {
  const GoldButton({super.key, required this.text, required this.onPressed, this.icon});
  final String text;
  final VoidCallback? onPressed;
  final IconData? icon;

  @override
  Widget build(BuildContext context) => SizedBox(
        width: double.infinity,
        child: FilledButton.icon(
          onPressed: onPressed,
          icon: Icon(icon ?? Icons.arrow_forward),
          label: Text(text),
          style: FilledButton.styleFrom(
            backgroundColor: mint,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 15),
            textStyle: const TextStyle(fontFamily: 'Tajawal', fontSize: 16, fontWeight: FontWeight.w700),
          ),
        ),
      );
}

class AppField extends StatelessWidget {
  const AppField({
    super.key,
    required this.controller,
    required this.label,
    this.icon,
    this.obscure = false,
    this.keyboardType,
  });

  final TextEditingController controller;
  final String label;
  final IconData? icon;
  final bool obscure;
  final TextInputType? keyboardType;

  @override
  Widget build(BuildContext context) => TextField(
        controller: controller,
        obscureText: obscure,
        keyboardType: keyboardType,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: icon == null ? null : Icon(icon, color: gold),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          filled: true,
          fillColor: surface,
        ),
      );
}
