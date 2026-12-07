
import 'package:flutter/material.dart';
import '../theme/appColors.dart';
import '../theme/appTextStyles.dart';
import '../widgets/customTextField.dart';
import '../service/api.dart';

class Register extends StatefulWidget {
  const Register({super.key});

  @override
  State<Register> createState() => _RegisterState();
}

class _RegisterState extends State<Register> {
  final usernameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  bool isLoading = false;

  // Proses Register
  Future<void> register() async {
    final username = usernameController.text.trim();
    final email = emailController.text.trim();
    final password = passwordController.text;
    final confirmPassword = confirmPasswordController.text;

    if (username.isEmpty ||
        email.isEmpty ||
        password.isEmpty ||
        confirmPassword.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Semua field harus diisi'),
        ),
      );
      return;
    }

    if (password != confirmPassword) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Password tidak cocok'),
        ),
      );
      return;
    }

    setState(() {
      isLoading = true;
    });

    try {
      // Register akun baru
      final response = await ApiService.register(
        username,
        email,
        password,
        confirmPassword,
      );

      if (!mounted) return;

      // Login otomatis menggunakan akun yang baru didaftarkan
      await ApiService.login(email, password);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(response['message'] ?? 'Registrasi berhasil'),
        ),
      );

      // Langsung masuk ke Home Customer
      Navigator.pushReplacementNamed(
        context,
        '/customer-home',
      );
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            error.toString().replaceFirst('Exception: ', ''),
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  @override
  void dispose() {
    usernameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primary,
      body: SafeArea(
        child: Column(
          children: [
            // HEADER BURGUNDY
            Expanded(
              flex: 5,
              child: Container(
                width: double.infinity,
                color: AppColors.primary,
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 16,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Image.asset(
                        'assets/rupana_logo_putih.png',
                        height: 150,
                        fit: BoxFit.contain,
                      ),
                    ),
                    const SizedBox(height: 24),
                    Text(
                      'Create Your Account',
                      style: AppTextStyles.heading.copyWith(
                        color: AppColors.white,
                        fontSize: 24,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Sign up and design your dream furniture.',
                      style: AppTextStyles.body.copyWith(
                        color: AppColors.white,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // WHITE FORM PANEL
            Expanded(
              flex: 7,
              child: Theme(
                data: Theme.of(context).copyWith(
                  inputDecorationTheme:
                      Theme.of(context).inputDecorationTheme.copyWith(
                    fillColor: const Color(0xFFF5F5F5),
                  ),
                ),
                child: Container(
                  width: double.infinity,
                  decoration: const BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(32),
                    ),
                  ),
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(
                      34,
                      24,
                      34,
                      20,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // USERNAME
                        Text(
                          'Username',
                          style: AppTextStyles.body.copyWith(
                            fontSize: 13,
                          ),
                        ),
                        const SizedBox(height: 6),
                        CustomTextField(
                          hintText: 'Enter your username',
                          controller: usernameController,
                        ),

                        const SizedBox(height: 10),

                        // EMAIL
                        Text(
                          'Email',
                          style: AppTextStyles.body.copyWith(
                            fontSize: 13,
                          ),
                        ),
                        const SizedBox(height: 6),
                        CustomTextField(
                          hintText: 'Enter your email',
                          controller: emailController,
                        ),

                        const SizedBox(height: 10),

                        // PASSWORD
                        Text(
                          'Password',
                          style: AppTextStyles.body.copyWith(
                            fontSize: 13,
                          ),
                        ),
                        const SizedBox(height: 6),
                        CustomTextField(
                          hintText: 'Create your password',
                          controller: passwordController,
                          isPassword: true,
                        ),

                        const SizedBox(height: 10),

                        // CONFIRM PASSWORD
                        Text(
                          'Confirm Password',
                          style: AppTextStyles.body.copyWith(
                            fontSize: 13,
                          ),
                        ),
                        const SizedBox(height: 6),
                        CustomTextField(
                          hintText: 'Confirm your password',
                          controller: confirmPasswordController,
                          isPassword: true,
                        ),

                        const SizedBox(height: 16),

                        // REGISTER BUTTON
                        SizedBox(
                          height: 48,
                          child: ElevatedButton(
                            onPressed: isLoading ? null : register,
                            child: isLoading
                                ? const SizedBox(
                                    width: 22,
                                    height: 22,
                                    child: CircularProgressIndicator(
                                      color: AppColors.white,
                                      strokeWidth: 2,
                                    ),
                                  )
                                : const Text(
                                    'Create Account',
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                          ),
                        ),

                        const SizedBox(height: 12),

                        // LOGIN LINK
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              'Already have an account? ',
                              style: AppTextStyles.body.copyWith(
                                fontSize: 12,
                              ),
                            ),
                            GestureDetector(
                              onTap: () {
                                Navigator.pushNamed(
                                  context,
                                  '/login',
                                );
                              },
                              child: Text(
                                'Sign In',
                                style: AppTextStyles.body.copyWith(
                                  fontSize: 12,
                                  color: AppColors.primary,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
