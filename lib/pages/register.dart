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

  // Proses register
  Future<void> register() async {
    final username = usernameController.text.trim();
    final email = emailController.text.trim();
    final password = passwordController.text;
    final confirmPassword = confirmPasswordController.text;

    // Periksa input kosong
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

    // Periksa kesamaan password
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
      final response = await ApiService.register(
        username,
        email,
        password,
        confirmPassword,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(response['message']),
        ),
      );

      Navigator.pushReplacementNamed(context, '/login');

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
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Image.asset(
                  'assets/rupana_logo.png',
                  height: 120,
                ),

                const SizedBox(height: 12),

                Text(
                  'Create Account',
                  style: AppTextStyles.heading,
                  textAlign: TextAlign.center,
                ),

                const SizedBox(height: 8),

                Text(
                  'Sign up to get started',
                  style: AppTextStyles.body,
                  textAlign: TextAlign.center,
                ),

                const SizedBox(height: 32),

                Text(
                  'Username',
                  style: AppTextStyles.subHeading.copyWith(fontSize: 14),
                ),

                const SizedBox(height: 8),

                CustomTextField(
                  hintText: 'Enter your username',
                  controller: usernameController,
                ),

                const SizedBox(height: 20),

                Text(
                  'Email',
                  style: AppTextStyles.subHeading.copyWith(fontSize: 14),
                ),

                const SizedBox(height: 8),

                CustomTextField(
                  hintText: 'Enter your email',
                  controller: emailController,
                ),

                const SizedBox(height: 20),

                Text(
                  'Password',
                  style: AppTextStyles.subHeading.copyWith(fontSize: 14),
                ),

                const SizedBox(height: 8),

                CustomTextField(
                  hintText: 'Enter your password',
                  controller: passwordController,
                  isPassword: true,
                ),

                const SizedBox(height: 20),

                Text(
                  'Confirm Password',
                  style: AppTextStyles.subHeading.copyWith(fontSize: 14),
                ),

                const SizedBox(height: 8),

                CustomTextField(
                  hintText: 'Confirm your password',
                  controller: confirmPasswordController,
                  isPassword: true,
                ),

                const SizedBox(height: 28),

                SizedBox(
                  height: 50,
                  child: ElevatedButton(
                    onPressed: isLoading ? null : register,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: AppColors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: isLoading
                        ? const CircularProgressIndicator(
                            color: AppColors.white,
                          )
                        : const Text(
                            'Sign Up',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                  ),
                ),

                const SizedBox(height: 20),

                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text('Do you have account? '),

                    GestureDetector(
                      onTap: () {
                        Navigator.pushNamed(context, '/login');
                      },
                      child: const Text(
                        'Sign in',
                        style: TextStyle(
                          color: AppColors.primary,
                          fontWeight: FontWeight.bold,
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
    );
  }
}
