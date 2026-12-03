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
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  bool isLoading = false;

  // Fungsi Login
  Future<void> login() async {
    final email = emailController.text.trim();
    final password = passwordController.text;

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
      final response = await ApiService.login(email, password);

      if (!mounted) return;

      // Mengambil role dari response backend
      final role = response['data']['user']['role'];

      String destination;

      // Menentukan halaman berdasarkan role
      switch (role) {
        case 'ADMIN':
          destination = 'Admin Home';
          break;
        case 'CUSTOMER':
          destination = 'Customer Home';
          break;
        case 'CRAFTSMAN':
          destination = 'Craftsman Home';
          break;
        default:
          throw Exception('Role pengguna tidak dikenali');
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Login berhasil sebagai $destination'),
        ),
      );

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

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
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
                  vertical: 20,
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
                      'Welcome Back',
                      textAlign: TextAlign.left,
                      style: AppTextStyles.heading.copyWith(
                        color: AppColors.white,
                        fontSize: 24,
                      ),
                    ),

                    const SizedBox(height: 4),

                    Text(
                      'Sign in to create a space that feels like you.',
                      textAlign: TextAlign.left,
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
                      30,
                      34,
                      24,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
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

                        const SizedBox(height: 12),

                        // PASSWORD
                        Text(
                          'Password',
                          style: AppTextStyles.body.copyWith(
                            fontSize: 13,
                          ),
                        ),

                        const SizedBox(height: 6),

                        CustomTextField(
                          hintText: 'Enter your password',
                          controller: passwordController,
                          isPassword: true,
                        ),

                        const SizedBox(height: 24),

                        // LOGIN BUTTON
                        SizedBox(
                          height: 48,
                          child: ElevatedButton(
                            onPressed: isLoading ? null : login,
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
                                    'Login',
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                          ),
                        ),

                        const SizedBox(height: 14),

                        // REGISTER LINK
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              "Don't have account? ",
                              style: AppTextStyles.body.copyWith(
                                fontSize: 12,
                              ),
                            ),

                            GestureDetector(
                              onTap: () {
                                Navigator.pushNamed(
                                  context,
                                  '/register',
                                );
                              },
                              child: Text(
                                'Sign Up',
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