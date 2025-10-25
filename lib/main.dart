import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:provider/provider.dart';
import 'screens/home_screen.dart';
import 'screens/home_screen_web.dart';
import 'providers/cafe_provider.dart';
import 'providers/location_provider.dart';
import 'theme/app_theme.dart';

void main() {
  runApp(const PerformaApp());
}

class PerformaApp extends StatelessWidget {
  const PerformaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => LocationProvider()),
        ChangeNotifierProvider(create: (_) => CafeProvider()),
      ],
      child: MaterialApp(
        title: 'Performa',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        home: kIsWeb ? const HomeScreenWeb() : const HomeScreen(),
      ),
    );
  }
}