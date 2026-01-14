import 'package:chat_application_flutter_project/features/auth/respoitory/auth_repository.dart';
import 'package:flutter/material.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';

final authControllerProvider = Provider((ref) {
  final authRepository = ref.watch(authRepositoryProvider);
  return AuthController(authRepository: authRepository);
});

class AuthController {
  final AuthRepository authRepository;

  AuthController({required this.authRepository});

  void signInWithPhone(
    BuildContext context,
    String phoneNumber,
    String email,
    String name,
  ) {
    authRepository.signInWithPhone(context, phoneNumber, email, name);
  }
}
