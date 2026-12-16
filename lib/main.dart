import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'providers/recipe_provider.dart';
import 'screens/main_navigation_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const DapurKuApp());
}

class DapurKuApp extends StatelessWidget {
  const DapurKuApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => RecipeProvider(),
      child: MaterialApp(
        title: 'DapurKu',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFFD96B27)),
          scaffoldBackgroundColor: const Color(0xFFFFFBF7),
          appBarTheme: const AppBarTheme(
            backgroundColor: Color(0xFFFFFBF7),
            surfaceTintColor: Colors.transparent,
            foregroundColor: Color(0xFF2D1E17),
          ),
          useMaterial3: true,
        ),
        home: const MainNavigationScreen(),
      ),
    );
  }
}
