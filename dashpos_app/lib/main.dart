import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'core/constants/app_strings.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(DashPosApp(appRouter: AppRouter()));
}

class DashPosApp extends StatelessWidget {
  const DashPosApp({
    super.key,
    required this.appRouter,
    this.brandPrimaryHex,
    this.brandSecondaryHex,
  });

  final AppRouter appRouter;
  final String? brandPrimaryHex;
  final String? brandSecondaryHex;

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: AppStrings.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.build(
        brandPrimaryHex: brandPrimaryHex,
        brandSecondaryHex: brandSecondaryHex,
      ),
      routerConfig: appRouter.router,
    );
  }
}
