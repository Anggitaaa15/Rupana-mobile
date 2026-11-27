import 'package:flutter/material.dart';
import '../theme/appColors.dart';
import '../theme/appTextStyles.dart';
import '../widgets/customTextField.dart';
import '../service/api.dart';

class Login extends StatefulWidget {
  const Login({super.key});

  @override
  State<Login> createState() => _LoginState();
}

class _LoginState extends State<Login> {
  // Controller untuk mengambil input
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  // Kondisi loading
  bool isLoading = false;

  // Fungsi login
  Future<void> login() async {
    final email = emailController.text.trim();
    final password = passwordController.text;

    // Validasi input kosong
    if (email.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Email dan password harus diisi'),
        ),
      );
      return;
    }

    setState(() {
      isLoading = true;
    });

    try {
      // Mengirim data login ke backend
      final response = await ApiService.login(email, password);

      // Mengecek apakah token berhasil disimpan
      final token = await ApiService.getToken();

      print('Token tersimpan: ${token != null}');

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(response['message']),
        ),
      );

      // Token sudah disimpan oleh ApiService.login()
      // Navigasi ke halaman utama akan dibuat berikutnya.

    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            e.toString().replaceFirst('Exception: ', ''),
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

  // Membersihkan controller
  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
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
                  height: 150,
                ),
                const SizedBox(height: 12),

                Text(
                  'Welcome Back!',
                  style: AppTextStyles.heading,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),

                Text(
                  'Sign in to continue',
                  style: AppTextStyles.body,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 32),

                Text(
                  'Email',
                  style: AppTextStyles.subHeading.copyWith(
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 8),

                CustomTextField(
                  hintText: 'Enter your email',
                  controller: emailController,
                ),
                const SizedBox(height: 20),

                Text(
                  'Password',
                  style: AppTextStyles.subHeading.copyWith(
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 8),

                CustomTextField(
                  hintText: 'Enter your password',
                  controller: passwordController,
                  isPassword: true,
                ),
                const SizedBox(height: 28),

                SizedBox(
                  height: 50,
                  child: ElevatedButton(
                    onPressed: isLoading ? null : login,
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
                            'Sign In',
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
                    const Text("Don't have account? "),
                    GestureDetector(
                      onTap: () {
                        Navigator.pushNamed(context, '/register');
                      },
                      child: const Text(
                        'Sign up',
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
