import 'package:flutter/material.dart';
import 'package:rupana_mobile/theme/appTextStyles.dart';
import '../theme/appColors.dart';

class Splashscreen extends StatelessWidget {
  const Splashscreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primary,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const Spacer(),

              Center(
                child: Column(
                  children: [
                    Image.asset(
                      'assets/rupana_logo_putih.png',
                      width: 150,
                    ),

                    const SizedBox(height: 8),

                    Text(
                      'Rupana',
                      style: AppTextStyles.logo.copyWith(
                        color: AppColors.white,
                        fontSize: 42,
                      ),
                    ),
                  ],
                ),
              ),

              const Spacer(),

              SizedBox( 
                width: double.infinity,
                height: 54,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pushNamed(context, '/login');
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.white,
                    foregroundColor: AppColors.primary,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(28),
                    ),
                  ),
                  child: const Text(
                    'Get Started',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}