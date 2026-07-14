import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import '../utils/page_transitions.dart';
import 'register_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>
    with SingleTickerProviderStateMixin {
  final _nameController = TextEditingController();
  final _passwordController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _loading = false;
  bool _obscure = true;

  int _bgIndex = 0;
  Timer? _bgTimer;
  final List<String> _bgImages = const [
    'assets/images/login/bg1.jpg',
    'assets/images/login/bg2.jpg',
    'assets/images/login/bg3.jpg',
    'assets/images/login/bg4.jpg',
    'assets/images/login/bg5.jpg',
  ];

  late AnimationController _fadeCtrl;
  late Animation<double> _logoFade;
  late Animation<Offset> _formSlide;
  late Animation<double> _formFade;

  double _shakeOffset = 0;

  @override
  void initState() {
    super.initState();
    _bgTimer = Timer.periodic(const Duration(seconds: 5), (_) {
      setState(() => _bgIndex = (_bgIndex + 1) % _bgImages.length);
    });

    _fadeCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );
    _logoFade = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _fadeCtrl, curve: const Interval(0, 0.3, curve: Curves.easeOut)),
    );
    _formFade = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _fadeCtrl, curve: const Interval(0.3, 0.7, curve: Curves.easeOut)),
    );
    _formSlide = Tween<Offset>(begin: const Offset(0, 0.15), end: Offset.zero).animate(
      CurvedAnimation(parent: _fadeCtrl, curve: const Interval(0.3, 0.7, curve: Curves.easeOutCubic)),
    );
    _fadeCtrl.forward();
  }

  @override
  void dispose() {
    _bgTimer?.cancel();
    _nameController.dispose();
    _passwordController.dispose();
    _fadeCtrl.dispose();
    super.dispose();
  }

  void _shake() {
    setState(() => _shakeOffset = 8);
    Future.delayed(const Duration(milliseconds: 50), () {
      if (mounted) setState(() => _shakeOffset = -8);
    });
    Future.delayed(const Duration(milliseconds: 100), () {
      if (mounted) setState(() => _shakeOffset = 6);
    });
    Future.delayed(const Duration(milliseconds: 150), () {
      if (mounted) setState(() => _shakeOffset = -6);
    });
    Future.delayed(const Duration(milliseconds: 200), () {
      if (mounted) setState(() => _shakeOffset = 4);
    });
    Future.delayed(const Duration(milliseconds: 250), () {
      if (mounted) setState(() => _shakeOffset = -4);
    });
    Future.delayed(const Duration(milliseconds: 300), () {
      if (mounted) setState(() => _shakeOffset = 2);
    });
    Future.delayed(const Duration(milliseconds: 350), () {
      if (mounted) setState(() => _shakeOffset = -2);
    });
    Future.delayed(const Duration(milliseconds: 400), () {
      if (mounted) setState(() => _shakeOffset = 0);
    });
  }

  void _login() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      final auth = context.read<AuthProvider>();
      final user = await auth.login(
        _nameController.text.trim(),
        _passwordController.text,
      );
      if (user == null && mounted) {
        _shake();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Nama atau password salah'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      } else if (user != null && user.status.value != 'approved' && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Akun Anda belum disetujui oleh RT/RW'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        _shake();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal masuk: $e'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
    if (mounted) setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      body: Stack(
        children: [
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 1000),
            switchInCurve: Curves.easeInOut,
            switchOutCurve: Curves.easeInOut,
            child: Container(
              key: ValueKey(_bgIndex),
              width: double.infinity,
              height: double.infinity,
              decoration: BoxDecoration(
                image: DecorationImage(
                  image: AssetImage(_bgImages[_bgIndex]),
                  fit: BoxFit.cover,
                ),
              ),
            ),
          ),
          Container(
            width: double.infinity,
            height: double.infinity,
            color: Colors.black.withValues(alpha: 0.45),
          ),
          Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Form(
                key: _formKey,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    FadeTransition(
                      opacity: _logoFade,
                      child: Column(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: theme.colorScheme.primaryContainer.withValues(alpha: 0.9),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(Icons.home_rounded,
                                size: 64, color: theme.colorScheme.primary),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'SiWarga',
                            style: theme.textTheme.headlineLarge?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                              shadows: [
                                Shadow(
                                  blurRadius: 8,
                                  color: Colors.black.withValues(alpha: 0.5),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Aplikasi Warga Perumahan',
                            style: theme.textTheme.bodyLarge?.copyWith(
                              color: Colors.white.withValues(alpha: 0.9),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 32),
                    FadeTransition(
                      opacity: _formFade,
                      child: SlideTransition(
                        position: _formSlide,
                        child: Transform.translate(
                          offset: Offset(_shakeOffset, 0),
                          child: Card(
                            elevation: 8,
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16)),
                            child: Padding(
                              padding: const EdgeInsets.all(20),
                              child: Column(
                                children: [
                                  TextFormField(
                                    controller: _nameController,
                                    decoration: const InputDecoration(
                                      labelText: 'Nama Lengkap',
                                      prefixIcon: Icon(Icons.person),
                                      border: OutlineInputBorder(),
                                    ),
                                    validator: (v) => v == null || v.trim().isEmpty
                                        ? 'Masukkan nama'
                                        : null,
                                  ),
                                  const SizedBox(height: 16),
                                  TextFormField(
                                    controller: _passwordController,
                                    obscureText: _obscure,
                                    decoration: InputDecoration(
                                      labelText: 'Password',
                                      prefixIcon: const Icon(Icons.lock),
                                      border: const OutlineInputBorder(),
                                      suffixIcon: IconButton(
                                        icon: Icon(_obscure
                                            ? Icons.visibility_off
                                            : Icons.visibility),
                                        onPressed: () => setState(() => _obscure = !_obscure),
                                      ),
                                    ),
                                    validator: (v) => v == null || v.trim().isEmpty
                                        ? 'Masukkan password'
                                        : null,
                                    onFieldSubmitted: (_) => _login(),
                                  ),
                                  const SizedBox(height: 20),
                                  SizedBox(
                                    width: double.infinity,
                                    height: 48,
                                    child: FilledButton(
                                      onPressed: _loading ? null : _login,
                                      child: _loading
                                          ? const SizedBox(
                                              height: 20,
                                              width: 20,
                                              child: CircularProgressIndicator(
                                                strokeWidth: 2,
                                                color: Colors.white,
                                              ),
                                            )
                                          : const Text('Masuk'),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    FadeTransition(
                      opacity: _formFade,
                      child:                     TextButton(
                        onPressed: () {
                          Navigator.push(context,
                              slideInRoute(const RegisterScreen()));
                        },
                        child: Text(
                          'Belum punya akun? Daftar',
                          style: TextStyle(color: Colors.white.withValues(alpha: 0.9)),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
