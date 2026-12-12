import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:provider/provider.dart';
import 'package:repsync/database/nutrition_database_service.dart';
import 'package:repsync/firebase_options.dart';
import 'package:repsync/providers/log_provider.dart';
import 'package:repsync/providers/user_provider.dart';
import 'package:repsync/resources/colors/appcolors.dart';
import 'package:repsync/router/go_router.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await GoogleSignIn.instance.initialize(
    serverClientId:
        '368915750722-mhap9eg3fimjokuk25r4jlvhorq40trj.apps.googleusercontent.com',
  );
  await NutritionDbService.database;
  await Firebase.initializeApp(
  options: DefaultFirebaseOptions.currentPlatform,
);
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => UserProvider()),
        ChangeNotifierProvider(create: (_) => LogProvider()),
      ],
      child: MaterialApp.router(
        theme: ThemeData.dark().copyWith(
          scaffoldBackgroundColor: AppColors.primary,
          appBarTheme: const AppBarTheme(
            surfaceTintColor: Colors.transparent,
          ),
        ),
        routerConfig: router,
      ),
    ),
  );
}
