import 'package:flutter/material.dart' hide MenuController;
import 'package:get/get.dart';

import '../controllers/menu_controller.dart';
import '../utils/app_colors.dart';
import 'home_page.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final MenuController _controller = Get.find<MenuController>();
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  bool _obscurePassword = true;

  static const String _adminUsername = 'admin';
  static const String _adminPassword = 'admin123';
  static const String _userUsername = 'user';
  static const String _userPassword = 'user123';

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _loginAs(String role) {
    _controller.loginAs(role);
    Get.offAll(() => const HomePage());
  }

  void _submit() {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final username = _usernameController.text.trim();
    final password = _passwordController.text;

    if (username == _adminUsername && password == _adminPassword) {
      _loginAs('admin');
    } else if (username == _userUsername && password == _userPassword) {
      _loginAs('user');
    } else {
      Get.snackbar(
        'Login Gagal',
        'Username atau password salah.\n'
            'Gunakan admin/admin123 atau user/user123.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: AppColors.danger,
        colorText: Colors.white,
        margin: const EdgeInsets.all(16),
        borderRadius: 12,
        duration: const Duration(seconds: 3),
      );
    }
  }

  String? _validateUsername(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Username wajib diisi.';
    }
    return null;
  }

  String? _validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Password wajib diisi.';
    }
    if (value.length < 6) {
      return 'Password minimal 6 karakter.';
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(
            child: DecoratedBox(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  stops: [0, 0.52, 1],
                  colors: [
                    Color(0xFF2C1810),
                    Color(0xFF4E2A1A),
                    Color(0xFFF5EBE6),
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            top: -90,
            right: -85,
            child: _backgroundGlow(
              size: 260,
              color: const Color(0xFFD9A05B).withValues(alpha: 0.16),
            ),
          ),
          Positioned(
            bottom: -110,
            left: -100,
            child: _backgroundGlow(
              size: 300,
              color: const Color(0xFF6F4E37).withValues(alpha: 0.12),
            ),
          ),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: 380,
            child: Opacity(
              opacity: 0.18,
              child: Image.network(
                'https://images.unsplash.com/photo-1445116572660-236099ec97a0'
                '?auto=format&fit=crop&w=1400&q=80',
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => const _CoffeePatternFallback(),
              ),
            ),
          ),
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _buildHeader(),
                    const SizedBox(height: 28),
                    _buildLoginForm(),
                    const SizedBox(height: 24),
                    _buildQuickLoginSection(),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _backgroundGlow({required double size, required Color color}) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        boxShadow: [BoxShadow(color: color, blurRadius: 70, spreadRadius: 18)],
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      children: [
        Container(
          width: 92,
          height: 92,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [AppColors.darkCoffee, AppColors.coffee],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: AppColors.coffee,
                blurRadius: 18,
                offset: Offset(0, 6),
              ),
            ],
          ),
          child: const Icon(
            Icons.local_cafe_rounded,
            size: 46,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 18),
        const Text(
          'Warkop Nusantara',
          style: TextStyle(
            fontSize: 26,
            fontWeight: FontWeight.bold,
            color: Color(0xFFFFF8F0),
            letterSpacing: 0.3,
          ),
        ),
        const SizedBox(height: 6),
        const Text(
          'Aplikasi Kasir, Inventaris & Pemesanan Menu',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 13.5, color: Color(0xFFFFF8F0)),
        ),
      ],
    );
  }

  Widget _buildLoginForm() {
    return Card(
      elevation: 10,
      shadowColor: Colors.black.withValues(alpha: 0.24),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: const BorderSide(color: AppColors.softCream),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Masuk ke Akun',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textDark,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'Silakan login untuk melanjutkan.',
                style: TextStyle(fontSize: 13, color: AppColors.textMuted),
              ),
              const SizedBox(height: 18),
              TextFormField(
                controller: _usernameController,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.username],
                validator: _validateUsername,
                decoration: const InputDecoration(
                  labelText: 'Username',
                  hintText: 'Contoh: admin atau user',
                  prefixIcon: Icon(
                    Icons.person_outline_rounded,
                    color: AppColors.coffee,
                  ),
                ),
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _passwordController,
                textInputAction: TextInputAction.done,
                obscureText: _obscurePassword,
                autofillHints: const [AutofillHints.password],
                validator: _validatePassword,
                onFieldSubmitted: (_) => _submit(),
                decoration: InputDecoration(
                  labelText: 'Password',
                  hintText: 'Masukkan password Anda',
                  prefixIcon: const Icon(
                    Icons.lock_outline_rounded,
                    color: AppColors.coffee,
                  ),
                  suffixIcon: IconButton(
                    tooltip: _obscurePassword
                        ? 'Tampilkan password'
                        : 'Sembunyikan password',
                    onPressed: () {
                      setState(() => _obscurePassword = !_obscurePassword);
                    },
                    icon: Icon(
                      _obscurePassword
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                      color: AppColors.textMuted,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _submit,
                  icon: const Icon(Icons.login_rounded),
                  label: const Text('Masuk'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildQuickLoginSection() {
    return Column(
      children: [
        Row(
          children: [
            const Expanded(child: Divider()),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Text(
                'atau masuk cepat untuk demo',
                style: TextStyle(
                  fontSize: 12.5,
                  color: AppColors.textMuted,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            const Expanded(child: Divider()),
          ],
        ),
        const SizedBox(height: 16),
        _buildQuickLoginButton(
          role: 'admin',
          icon: Icons.shield_outlined,
          label: 'Masuk Cepat sebagai Admin',
        ),
        const SizedBox(height: 10),
        _buildQuickLoginButton(
          role: 'user',
          icon: Icons.person_outline_rounded,
          label: 'Masuk Cepat sebagai Pelanggan (User)',
        ),
        const SizedBox(height: 20),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.softCream,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Column(
            children: [
              const Row(
                children: [
                  Icon(
                    Icons.info_outline_rounded,
                    size: 18,
                    color: AppColors.coffee,
                  ),
                  SizedBox(width: 6),
                  Text(
                    'Akun Demo',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textDark,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                'Admin: $_adminUsername / $_adminPassword\n'
                'Pelanggan: $_userUsername / $_userPassword',
                style: const TextStyle(
                  fontSize: 12.5,
                  height: 1.6,
                  color: AppColors.textMuted,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildQuickLoginButton({
    required String role,
    required IconData icon,
    required String label,
  }) {
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.16),
            blurRadius: 14,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: SizedBox(
        width: double.infinity,
        child: OutlinedButton.icon(
          onPressed: () => _loginAs(role),
          icon: Icon(icon),
          label: Text(label),
        ),
      ),
    );
  }
}

class _CoffeePatternFallback extends StatelessWidget {
  const _CoffeePatternFallback();

  @override
  Widget build(BuildContext context) {
    final patternColor = Colors.white.withValues(alpha: 0.06);

    return Stack(
      fit: StackFit.expand,
      children: [
        Positioned(
          top: 28,
          left: 24,
          child: Icon(Icons.coffee_rounded, size: 118, color: patternColor),
        ),
        Positioned(
          top: 132,
          right: 38,
          child: Icon(
            Icons.coffee_maker_rounded,
            size: 94,
            color: patternColor,
          ),
        ),
        Positioned(
          top: 210,
          left: 166,
          child: Icon(Icons.local_cafe_rounded, size: 130, color: patternColor),
        ),
        Positioned(
          top: 20,
          right: 184,
          child: Icon(Icons.grain_rounded, size: 82, color: patternColor),
        ),
      ],
    );
  }
}
