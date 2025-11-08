import 'package:autoreg/constants/routes.dart';
import 'package:autoreg/constants/theme/app_colors.dart';
import 'package:flutter/material.dart';

class OnboardingPage extends StatelessWidget {
  const OnboardingPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Image.asset(
              "assets/images/icon_dark.png",
              width: 120,
              height: 120,
              fit: BoxFit.contain,
            ),
            SizedBox(height: 30),
            FittedBox(
              child: Text(
                "AUTOREG",
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 35,
                  letterSpacing: 5,
                  color: Colors.white,
                ),
              ),
            ),
            SizedBox(height: 400),
            FilledButton(
              onPressed: () {
                Navigator.of(context).pushNamed(getStartedRoute);
              },
              style: FilledButton.styleFrom(
                minimumSize: Size(double.infinity, 50),
                backgroundColor: Colors.white,
              ),
              child: Text(
                "Get Started",
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 20,
                  letterSpacing: 3,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
