import 'package:chat_application_flutter_project/colors.dart';
import 'package:chat_application_flutter_project/common/utils/utils.dart';
import 'package:chat_application_flutter_project/common/widgets/custom_button.dart';
import 'package:chat_application_flutter_project/features/auth/controller/auth_controller.dart';
import 'package:country_picker/country_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class LoginScreen extends ConsumerStatefulWidget {
  static const routeName = '/login-screen';
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _nameController = TextEditingController();

  Country? _selectedCountry;
  bool _showEmailField = false;
  bool _showNameField = false;

  @override
  void dispose() {
    _phoneController.dispose();
    _emailController.dispose();
    _nameController.dispose();
    super.dispose();
  }

  void _pickCountry() {
    showCountryPicker(
      context: context,
      onSelect: (Country country) {
        setState(() {
          _selectedCountry = country;
        });
      },
    );
  }

  void _sendOTP() {
    final phoneNumber = _phoneController.text.trim();
    final email = _emailController.text.trim();
    final name = _nameController.text.trim();

    // First step: Just phone number
    if (!_showEmailField && !_showNameField) {
      if (_selectedCountry == null) {
        showSnackBar(context: context, content: 'Please select country');
        return;
      }
      if (phoneNumber.isEmpty) {
        showSnackBar(context: context, content: 'Enter phone number');
        return;
      }

      setState(() {
        _showEmailField = true;
      });
      return;
    }

    // Second step: Email
    if (_showEmailField && !_showNameField) {
      if (email.isEmpty) {
        showSnackBar(context: context, content: 'Enter email address');
        return;
      }

      setState(() {
        _showNameField = true;
      });
      return;
    }

    // Third step: Name and send OTP
    if (_showNameField) {
      if (name.isEmpty) {
        showSnackBar(context: context, content: 'Enter your name');
        return;
      }

      // Format phone number: +[country code][number]
      final formattedPhone = '+${_selectedCountry!.phoneCode}$phoneNumber';

      print('Sending OTP to: $formattedPhone');
      print('Email: $email');
      print('Name: $name');

      ref
          .read(authControllerProvider)
          .signInWithPhone(context, formattedPhone, email, name);
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Create Account'),
        elevation: 0,
        backgroundColor: backgroundColor,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 20),
              const Text(
                'Phone Verification',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                'We need to verify your phone number',
                style: TextStyle(color: greyColor),
              ),
              const SizedBox(height: 30),

              // Country Code and Phone Number
              Row(
                children: [
                  InkWell(
                    onTap: _pickCountry,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        vertical: 16,
                        horizontal: 12,
                      ),
                      decoration: BoxDecoration(
                        color: searchBarColor,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: dividerColor),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (_selectedCountry != null)
                            Text(
                              '${_selectedCountry!.flagEmoji} ',
                              style: const TextStyle(fontSize: 18),
                            ),
                          Text(
                            _selectedCountry != null
                                ? '+${_selectedCountry!.phoneCode}'
                                : 'Select Country',
                            style: const TextStyle(color: Colors.white),
                          ),
                          const SizedBox(width: 5),
                          const Icon(Icons.arrow_drop_down, color: greyColor),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextField(
                      controller: _phoneController,
                      keyboardType: TextInputType.phone,
                      decoration: InputDecoration(
                        labelText: 'Phone Number',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        filled: true,
                        fillColor: searchBarColor,
                        prefixIcon: const Icon(Icons.phone),
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 20),

              // Email Field (Conditional)
              if (_showEmailField) ...[
                TextField(
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  decoration: InputDecoration(
                    labelText: 'Email Address',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    filled: true,
                    fillColor: searchBarColor,
                    prefixIcon: const Icon(Icons.email),
                  ),
                ),
                const SizedBox(height: 20),
              ],

              // Name Field (Conditional)
              if (_showNameField) ...[
                TextField(
                  controller: _nameController,
                  decoration: InputDecoration(
                    labelText: 'Full Name',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    filled: true,
                    fillColor: searchBarColor,
                    prefixIcon: const Icon(Icons.person),
                  ),
                ),
                const SizedBox(height: 20),
              ],

              // Note about test numbers
              if (_showNameField)
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.orange.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.orange),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.info, color: Colors.orange, size: 18),
                      SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Use test phone numbers from Firebase Console.\nTest OTP: 123456',
                          style: TextStyle(color: Colors.orange, fontSize: 12),
                        ),
                      ),
                    ],
                  ),
                ),

              const SizedBox(height: 30),

              // Next/Send OTP Button
              CustomButton(
                text: _showNameField ? 'SEND OTP' : 'NEXT',
                onPressed: _sendOTP,
              ),

              const SizedBox(height: 20),

              // Divider
              const Row(
                children: [
                  Expanded(child: Divider(color: greyColor)),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 10),
                    child: Text('OR', style: TextStyle(color: greyColor)),
                  ),
                  Expanded(child: Divider(color: greyColor)),
                ],
              ),

              const SizedBox(height: 20),

              // Email login option
              TextButton(
                onPressed: () {
                  // Navigate to email login screen if you want
                },
                child: const Center(
                  child: Text(
                    'Login with Email & Password',
                    style: TextStyle(color: tabColor),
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
