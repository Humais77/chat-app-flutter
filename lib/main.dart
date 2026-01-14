import 'package:chat_application_flutter_project/colors.dart';
import 'package:chat_application_flutter_project/database/database_helper.dart';
import 'package:chat_application_flutter_project/features/auth/screens/login_screen.dart';
import 'package:chat_application_flutter_project/firebase_options.dart';
import 'package:chat_application_flutter_project/router.dart';
import 'package:chat_application_flutter_project/screens/mobile_layout_screen.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  final dbHelper = DatabaseHelper();
  await dbHelper.database;
  runApp(const ProviderScope(child: MyApp()));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Friend Feed',
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: backgroundColor,
        appBarTheme: const AppBarTheme(color: appBarColor),
      ),
      onGenerateRoute: (settings) => generateRoute(settings),
      home: const MobileLayoutScreen(), // Changed from OTPScreen to LoginScreen
    );
  }
}
