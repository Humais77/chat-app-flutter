import 'package:chat_application_flutter_project/colors.dart';
import 'package:chat_application_flutter_project/common/widgets/custom_button.dart';
import 'package:chat_application_flutter_project/features/auth/screens/login_screen.dart';
import 'package:flutter/material.dart';

class LandingScreen extends StatelessWidget {
  const LandingScreen({super.key});

  void navigateToLoginScreen(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const LoginScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              SizedBox(height: size.height * 0.1),
              const Text(
                'Welcome to FriendFeed',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
              SizedBox(height: size.height * 0.05),
              Image.asset(
                'assets/bg.png',
                height: 250,
                width: 250,
                color: tabColor,
              ),
              SizedBox(height: size.height * 0.1),
              const Padding(
                padding: EdgeInsets.all(20.0),
                child: Text(
                  'Read our Privacy Policy. Tap "Agree and Continue" to accept the Terms of Service.',
                  style: TextStyle(color: greyColor, fontSize: 14),
                  textAlign: TextAlign.center,
                ),
              ),
              SizedBox(height: size.height * 0.05),
              SizedBox(
                width: size.width * 0.8,
                child: CustomButton(
                  text: 'AGREE AND CONTINUE',
                  onPressed: () => navigateToLoginScreen(context),
                ),
              ),
              SizedBox(height: size.height * 0.05),
            ],
          ),
        ),
      ),
    );
  }
}
