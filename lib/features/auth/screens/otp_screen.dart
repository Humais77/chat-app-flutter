import 'package:chat_application_flutter_project/colors.dart';
import 'package:chat_application_flutter_project/common/utils/utils.dart';
import 'package:chat_application_flutter_project/common/widgets/custom_button.dart';
import 'package:chat_application_flutter_project/features/auth/controller/auth_controller.dart';
import 'package:chat_application_flutter_project/features/auth/respoitory/auth_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class OTPScreen extends ConsumerStatefulWidget {
  static const String routeName = '/otp-screen';
  final String verificationId;
  const OTPScreen({super.key, required this.verificationId});

  @override
  ConsumerState<OTPScreen> createState() => _OTPScreenState();
}

class _OTPScreenState extends ConsumerState<OTPScreen> {
  final List<TextEditingController> _controllers = List.generate(
    6,
    (_) => TextEditingController(),
  );
  final List<FocusNode> _focusNodes = List.generate(6, (_) => FocusNode());

  @override
  void dispose() {
    for (var controller in _controllers) {
      controller.dispose();
    }
    for (var node in _focusNodes) {
      node.dispose();
    }
    super.dispose();
  }

  void _verifyOTP() {
    String otp = '';
    for (var controller in _controllers) {
      otp += controller.text;
    }

    if (otp.length == 6) {
      ref
          .read(authRepositoryProvider)
          .verifyOTP(
            context: context,
            verificationId: widget.verificationId,
            userOTP: otp,
          );
    } else {
      showSnackBar(context: context, content: 'Please enter 6-digit code');
    }
  }

  void _onChanged(int index, String value) {
    if (value.length == 1 && index < 5) {
      FocusScope.of(context).requestFocus(_focusNodes[index + 1]);
    }
    if (value.isEmpty && index > 0) {
      FocusScope.of(context).requestFocus(_focusNodes[index - 1]);
    }

    // Auto verify if last digit entered
    if (index == 5 && value.length == 1) {
      bool allFilled = true;
      for (var controller in _controllers) {
        if (controller.text.isEmpty) {
          allFilled = false;
          break;
        }
      }
      if (allFilled) {
        _verifyOTP();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Verifying your Number'),
        elevation: 0,
        backgroundColor: backgroundColor,
      ),
      body: SingleChildScrollView(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              children: [
                const SizedBox(height: 40),
                const Text(
                  'We have sent an SMS with a code',
                  style: TextStyle(fontSize: 16),
                ),
                const SizedBox(height: 20),
                const Text(
                  'Enter the 6-digit code',
                  style: TextStyle(fontSize: 14, color: Colors.grey),
                ),
                const SizedBox(height: 30),

                // OTP Input Fields
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(6, (index) {
                    return Container(
                      width: 45,
                      height: 45,
                      margin: const EdgeInsets.symmetric(horizontal: 5),
                      child: TextField(
                        controller: _controllers[index],
                        focusNode: _focusNodes[index],
                        textAlign: TextAlign.center,
                        keyboardType: TextInputType.number,
                        maxLength: 1,
                        decoration: InputDecoration(
                          counterText: '',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        onChanged: (value) => _onChanged(index, value),
                      ),
                    );
                  }),
                ),

                const SizedBox(height: 30),

                // Resend Code option
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text("Didn't receive code?"),
                    TextButton(
                      onPressed: () {
                        // TODO: Implement resend functionality
                      },
                      child: const Text('Resend'),
                    ),
                  ],
                ),

                const SizedBox(height: 50),

                // Verify Button
                SizedBox(
                  width: size.width * 0.8,
                  child: CustomButton(onPressed: _verifyOTP, text: 'Verify'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
