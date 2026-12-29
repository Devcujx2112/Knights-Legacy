import 'package:flutter/material.dart';

import '../shared/theme/app_theme.dart';
import 'routes.dart';

class KnightsLegacyApp extends StatelessWidget {
  const KnightsLegacyApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: "Knight's Legacy",
        debugShowCheckedModeBanner: false,
        theme: AppTheme.theme,
        initialRoute: Routes.home,
        onGenerateRoute: Routes.generate,
      );
}
