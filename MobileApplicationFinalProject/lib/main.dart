import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'app/pages/app_pages.dart';
import 'app/theme/app_theme.dart';
import 'app/bindings/initial_binding.dart';

void main() {
  runApp(const PharmaLinkApp());
}

class PharmaLinkApp extends StatelessWidget {
  const PharmaLinkApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'PharmaLink',
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.system,
      initialBinding: InitialBinding(),
      getPages: AppPages.routes,
      initialRoute: '/',
      debugShowCheckedModeBanner: false,
    );
  }
}
