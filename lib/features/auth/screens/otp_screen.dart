import 'package:chat_application_flutter_project/colors.dart';
import 'package:chat_application_flutter_project/common/utils/utils.dart';
import 'package:chat_application_flutter_project/common/widgets/custom_button.dart';
import 'package:chat_application_flutter_project/features/auth/respoitory/auth_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class OTPScreen extends ConsumerStatefulWidget {
  static const routeName = '/otp-screen';
  final String verificationId;
  final String phoneNumber;
  final String email;
  final String name;

  const OTPScreen({
    super.key,
    required this.verificationId,
    required this.phoneNumber,
    required this.email,
    required this.name,
  });

  @override
  ConsumerState<OTPScreen> createState() => _OTPScreenState();
}

class _OTPScreenState extends ConsumerState<OTPScreen> {
  final List<TextEditingController> _controllers = List.generate(
    6,
    (index) => TextEditingController(),
  );
  final List<FocusNode> _focusNodes = List.generate(6, (index) => FocusNode());
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    print('OTP Screen Initialized');
    print('Phone: ${widget.phoneNumber}');
    print('Email: ${widget.email}');
    print('Name: ${widget.name}');
    print(
      'Verification ID (first 20 chars): ${widget.verificationId.substring(0, 20)}...',
    );
  }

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

  void _verifyOTP() async {
    if (_isLoading) return;

    String otp = '';
    for (var controller in _controllers) {
      otp += controller.text;
    }

    if (otp.length != 6) {
      showSnackBar(context: context, content: 'Please enter 6-digit OTP');
      return;
    }

    setState(() => _isLoading = true);

    print('Attempting to verify OTP: $otp');

    try {
      await ref
          .read(authRepositoryProvider)
          .verifyOTP(
            context: context,
            verificationId: widget.verificationId,
            userOTP: otp,
            phoneNumber: widget.phoneNumber,
            email: widget.email,
            name: widget.name,
          );
    } catch (e) {
      print('Error in _verifyOTP: $e');
      if (context.mounted) {
        showSnackBar(context: context, content: 'Verification failed: $e');
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _moveToNextField(int index, String value) {
    if (value.isNotEmpty && index < 5) {
      FocusScope.of(context).requestFocus(_focusNodes[index + 1]);
    } else if (value.isEmpty && index > 0) {
      FocusScope.of(context).requestFocus(_focusNodes[index - 1]);
    } else if (value.isNotEmpty && index == 5) {
      // Last field filled, auto-submit
      _verifyOTP();
    }
  }

  void _autoFillTestOTP() {
    const testOTP = '123456';
    for (int i = 0; i < 6; i++) {
      _controllers[i].text = testOTP[i];
      if (i < 5) {
        FocusScope.of(context).requestFocus(_focusNodes[i + 1]);
      }
    }
    _verifyOTP();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Verify OTP'),
        elevation: 0,
        backgroundColor: backgroundColor,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: 50),
              const Icon(Icons.sms, size: 80, color: tabColor),
              const SizedBox(height: 20),
              const Text(
                'OTP Verification',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'Code sent to ${widget.phoneNumber}',
                style: const TextStyle(color: greyColor),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 5),
              Text(
                'Email: ${widget.email}',
                style: const TextStyle(color: greyColor, fontSize: 12),
              ),
              const SizedBox(height: 40),

              // OTP Input Fields
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: List.generate(6, (index) {
                  return SizedBox(
                    width: 45,
                    child: TextField(
                      controller: _controllers[index],
                      focusNode: _focusNodes[index],
                      textAlign: TextAlign.center,
                      keyboardType: TextInputType.number,
                      maxLength: 1,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                      decoration: InputDecoration(
                        counterText: '',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: const BorderSide(color: tabColor),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: const BorderSide(
                            color: tabColor,
                            width: 2,
                          ),
                        ),
                        filled: true,
                        fillColor: searchBarColor,
                      ),
                      onChanged: (value) {
                        _moveToNextField(index, value);
                      },
                    ),
                  );
                }),
              ),

              const SizedBox(height: 30),

              // Test OTP Button
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.green.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.green),
                ),
                child: Column(
                  children: [
                    const Text(
                      'TEST MODE',
                      style: TextStyle(
                        color: Colors.green,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 5),
                    const Text(
                      'Test OTP: 123456',
                      style: TextStyle(color: Colors.green),
                    ),
                    const SizedBox(height: 10),
                    ElevatedButton(
                      onPressed: _autoFillTestOTP,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        foregroundColor: Colors.white,
                      ),
                      child: const Text('AUTO-FILL TEST OTP'),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 30),

              // Verify Button
              if (_isLoading)
                const CircularProgressIndicator()
              else
                SizedBox(
                  width: double.infinity,
                  child: CustomButton(
                    text: 'VERIFY & CONTINUE',
                    onPressed: _verifyOTP,
                  ),
                ),

              const SizedBox(height: 20),

              // Resend OTP
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text(
                    "Didn't receive code? ",
                    style: TextStyle(color: greyColor),
                  ),
                  TextButton(
                    onPressed: () {
                      // Handle resend OTP
                      showSnackBar(
                        context: context,
                        content: 'New OTP sent. Test OTP: 123456',
                      );
                    },
                    child: const Text(
                      'Resend OTP',
                      style: TextStyle(
                        color: tabColor,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),

              // Debug Info (only in debug mode)
              if (const bool.fromEnvironment('dart.vm.product') == false) ...[
                const SizedBox(height: 20),
                const Divider(),
                const Text(
                  'Debug Info:',
                  style: TextStyle(color: Colors.grey, fontSize: 12),
                ),
                SelectableText(
                  'Phone: ${widget.phoneNumber}',
                  style: const TextStyle(color: Colors.grey, fontSize: 10),
                ),
                SelectableText(
                  'Verification ID (first 50 chars):\n${widget.verificationId.substring(0, widget.verificationId.length > 50 ? 50 : widget.verificationId.length)}...',
                  style: const TextStyle(color: Colors.grey, fontSize: 10),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
