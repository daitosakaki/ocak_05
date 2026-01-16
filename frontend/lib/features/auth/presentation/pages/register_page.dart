import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:super_app/config/theme/app_text_styles.dart';
import 'package:super_app/core/constants/app_colors.dart';
import 'package:super_app/core/constants/app_icons.dart';
import 'package:super_app/core/localization/generated/strings.g.dart';
import 'package:super_app/shared/widgets/app_indicator.dart';

// Register mantığı için ayrı bir Cubit veya mevcut AuthBloc'a Register eventi eklenebilir.
// Basitlik adına burada Firebase Auth'u doğrudan veya Repository üzerinden çağırabiliriz.
// Ancak mimariye uygun olarak AuthBloc veya yeni bir RegisterCubit kullanılması önerilir.

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  bool _isLoading = false;

  Future<void> _onRegisterPressed() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);
      // Simülasyon: Repository üzerinden kayıt isteği atılmalı
      // await locator<AuthRepository>().registerWithEmail(...);

      // Başarılı olursa login sayfasına veya direkt home'a yönlendirilebilir
      await Future.delayed(const Duration(seconds: 2)); // Mock delay

      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Kayıt başarılı, lütfen giriş yapın.")));
        context.pop(); // Login sayfasına dön
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(t.strings.auth.register.title)),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(t.strings.auth.register.create_account, style: AppTextStyles.bodyLarge),
                const SizedBox(height: 32),

                TextFormField(
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  decoration: InputDecoration(labelText: t.strings.auth.register.email_hint, prefixIcon: Icon(AppIcons.email), border: OutlineInputBorder()),
                  validator: (value) {
                    if (value == null || !value.contains('@')) return 'Geçerli bir e-posta girin';
                    return null;
                  },
                ),
                const SizedBox(height: 16),

                TextFormField(
                  controller: _passwordController,
                  obscureText: true,
                  decoration:  InputDecoration(labelText: t.strings.auth.register.password_hint, prefixIcon: Icon(AppIcons.password), border: OutlineInputBorder()),
                  validator: (value) {
                    if (value == null || value.length < 6) return t.strings.auth.register.password_min_length;
                    return null;
                  },
                ),
                const SizedBox(height: 16),

                TextFormField(
                  controller: _confirmPasswordController,
                  obscureText: true,
                  decoration:  InputDecoration(labelText: t.strings.auth.register.password_again, prefixIcon: Icon(AppIcons.password), border: OutlineInputBorder()),
                  validator: (value) {
                    if (value != _passwordController.text) return t.strings.auth.register.passwords_do_not_match;
                    return null;
                  },
                ),
                const SizedBox(height: 32),

                ElevatedButton(
                  onPressed: _isLoading ? null : _onRegisterPressed,
                  style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16), backgroundColor: AppColors.primary),
                  child: _isLoading ? AppIndicator() :  Text(t.strings.auth.login.register, style: TextStyle(color: Colors.white)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
