import 'package:flutter/material.dart';
import '../models/user.dart';
import '../services/auth_service.dart';
import '../widgets/brand.dart';
import 'loading_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key, this.register = false});
  final bool register; // true = يفتح على إنشاء حساب
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _email = TextEditingController(),
      _password = TextEditingController(),
      _name = TextEditingController();
  final _auth = AuthService();
  late bool _register = widget.register;
  bool _busy = false;
  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    _name.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() => _busy = true);
    try {
      if (_register) {
        await _auth.register(_name.text, _email.text, _password.text);
        if (!mounted) return;
        setState(() => _register = false);
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content: Text('تم إنشاء الحساب. يمكنك تسجيل الدخول الآن.')));
      } else {
        final user = await _auth.login(_email.text, _password.text);
        if (!mounted) return;
        Navigator.pushReplacement(context,
            MaterialPageRoute(builder: (_) => LoadingScreen(user: user)));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text(e.toString().replaceFirst('Exception: ', ''))));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
      body: Center(
          child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 430),
                  child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const BrandTitle(),
                        const SizedBox(height: 12),
                        Text(
                            _register
                                ? 'إنشاء حساب جديد'
                                : 'مرحباً بك في متجر العطور',
                            style: const TextStyle(
                                fontSize: 22, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 8),
                        Text(
                            _register
                                ? 'سجل بياناتك للبدء بالتسوق'
                                : 'سجّل الدخول لمتابعة مجموعتك المفضلة',
                            style: const TextStyle(color: muted)),
                        const SizedBox(height: 28),
                        if (_register) ...[
                          AppField(
                              controller: _name,
                              label: 'الاسم الكامل',
                              icon: Icons.person),
                          const SizedBox(height: 14)
                        ],
                        AppField(
                            controller: _email,
                            label: 'البريد الإلكتروني',
                            icon: Icons.email,
                            keyboardType: TextInputType.emailAddress),
                        const SizedBox(height: 14),
                        AppField(
                            controller: _password,
                            label: 'كلمة المرور',
                            icon: Icons.lock,
                            obscure: true),
                        const SizedBox(height: 20),
                        GoldButton(
                            text: _busy
                                ? 'يرجى الانتظار...'
                                : (_register ? 'إنشاء الحساب' : 'تسجيل الدخول'),
                            onPressed: _busy ? null : _submit,
                            icon: _register ? Icons.person_add : Icons.login),
                        TextButton(
                            onPressed: () =>
                                setState(() => _register = !_register),
                            child: Text(_register
                                ? 'لديك حساب؟ تسجيل الدخول'
                                : 'ليس لديك حساب؟ إنشاء حساب')),
                        TextButton.icon(
                            icon: const Icon(Icons.person_outline),
                            label: const Text('الدخول كزائر'),
                            onPressed: _busy
                                ? null
                                : () => Navigator.pushReplacement(
                                    context,
                                    MaterialPageRoute(
                                        builder: (_) => const LoadingScreen(
                                            user: AppUser.guest)))),
                      ])))));
}