import 'package:flutter/material.dart';

import 'router.dart';
import 'theme/app_theme.dart';

class SelluneApp extends StatelessWidget {
  const SelluneApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Sellune',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      initialRoute: AppRoutes.customer,
      onGenerateRoute: AppRoutes.generateRoute,
    );
  }
}
