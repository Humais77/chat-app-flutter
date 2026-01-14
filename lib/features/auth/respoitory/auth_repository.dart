import 'package:chat_application_flutter_project/common/utils/utils.dart';
import 'package:chat_application_flutter_project/features/auth/screens/otp_screen.dart';
import 'package:chat_application_flutter_project/screens/mobile_layout_screen.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final authRepositoryProvider = Provider(
  (ref) => AuthRepository(
    auth: FirebaseAuth.instance,
    firestore: FirebaseFirestore.instance,
  ),
);

class AuthRepository {
  final FirebaseAuth auth;
  final FirebaseFirestore firestore;

  AuthRepository({required this.auth, required this.firestore});

  Future<void> signInWithPhone(
    BuildContext context,
    String phoneNumber,
    String email,
    String name,
  ) async {
    try {
      print('Starting phone verification for: $phoneNumber');

      await auth.verifyPhoneNumber(
        phoneNumber: phoneNumber,
        verificationCompleted: (PhoneAuthCredential credential) async {
          print('Auto verification completed');
          await auth.signInWithCredential(credential);
        },
        verificationFailed: (FirebaseAuthException e) {
          print('Verification failed: ${e.code} - ${e.message}');

          String errorMessage = 'Verification failed';

          if (e.code == 'invalid-phone-number') {
            errorMessage = 'Invalid phone number format';
          } else if (e.code == 'too-many-requests') {
            errorMessage = 'Too many attempts. Try again later';
          } else if (e.code == 'quota-exceeded') {
            errorMessage = 'SMS quota exceeded. Use test numbers';
          } else if (e.code == 'operation-not-allowed') {
            errorMessage = 'Phone auth not enabled in Firebase Console';
          }

          if (context.mounted) {
            showSnackBar(context: context, content: errorMessage);
          }
        },
        codeSent: (String verificationId, int? resendToken) {
          print('OTP sent successfully. Verification ID: $verificationId');
          print('Test OTP: 123456');

          if (context.mounted) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => OTPScreen(
                  verificationId: verificationId,
                  phoneNumber: phoneNumber,
                  email: email,
                  name: name,
                ),
              ),
            );
          }
        },
        codeAutoRetrievalTimeout: (String verificationId) {
          print('Auto retrieval timeout');
        },
        timeout: const Duration(seconds: 120),
      );
    } catch (e) {
      print('General error in signInWithPhone: $e');
      if (context.mounted) {
        showSnackBar(context: context, content: 'Error: $e');
      }
    }
  }

  Future<void> verifyOTP({
    required BuildContext context,
    required String verificationId,
    required String userOTP,
    required String phoneNumber,
    required String email,
    required String name,
  }) async {
    try {
      print('Verifying OTP: $userOTP');
      print('Verification ID: $verificationId');

      PhoneAuthCredential credential = PhoneAuthProvider.credential(
        verificationId: verificationId,
        smsCode: userOTP,
      );

      print('Credential created, signing in...');

      final userCredential = await auth.signInWithCredential(credential);
      final user = userCredential.user;

      if (user != null) {
        print('User signed in successfully: ${user.uid}');

        // Save user data to Firestore
        await firestore.collection('users').doc(user.uid).set({
          'uid': user.uid,
          'phoneNumber': phoneNumber,
          'email': email,
          'name': name,
          'createdAt': DateTime.now().millisecondsSinceEpoch,
          'profilePic': null,
          'status': 'Hey there! I am using FriendFeed',
          'lastSeen': DateTime.now().millisecondsSinceEpoch,
        }, SetOptions(merge: true));

        print('User data saved to Firestore');

        if (context.mounted) {
          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(builder: (context) => const MobileLayoutScreen()),
            (route) => false,
          );
        }
      } else {
        throw Exception('User is null after sign in');
      }
    } on FirebaseAuthException catch (e) {
      print('FirebaseAuthException in verifyOTP: ${e.code} - ${e.message}');

      String errorMessage = 'OTP verification failed';

      if (e.code == 'invalid-verification-code') {
        errorMessage = 'Invalid OTP. Test OTP is 123456';
      } else if (e.code == 'session-expired') {
        errorMessage = 'Session expired. Request new OTP';
      } else if (e.code == 'invalid-verification-id') {
        errorMessage = 'Invalid verification. Start again';
      }

      if (context.mounted) {
        showSnackBar(context: context, content: errorMessage);
      }
    } catch (e) {
      print('General error in verifyOTP: $e');
      if (context.mounted) {
        showSnackBar(context: context, content: 'Error: $e');
      }
    }
  }

  Stream<User?> get authStateChanges => auth.authStateChanges();

  Future<void> signOut() async {
    await auth.signOut();
  }

  // Check if user exists in Firestore
  Future<bool> checkUserExists(String uid) async {
    final doc = await firestore.collection('users').doc(uid).get();
    return doc.exists;
  }
}
