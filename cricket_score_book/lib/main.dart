import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'screens.dart';
import 'models.dart';

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (context) => CricketScoreModel(),
      child: MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Consumer<CricketScoreModel>(
      builder: (context, model, child) => MaterialApp(
        title: 'Cricket Score Book',
        theme: ThemeData.light().copyWith(
          primaryColor: Color(0xFF4CAF50), // Cricket Green
          elevatedButtonTheme: ElevatedButtonThemeData(
            style: ElevatedButton.styleFrom(
              backgroundColor: Color(0xFF4CAF50),
              foregroundColor: Colors.white,
            ),
          ),
        ),
        darkTheme: ThemeData.dark().copyWith(
          primaryColor: Color(0xFF4CAF50),
          scaffoldBackgroundColor: Color(0xFF121212),
          elevatedButtonTheme: ElevatedButtonThemeData(
            style: ElevatedButton.styleFrom(
              backgroundColor: Color(0xFF4CAF50),
              foregroundColor: Colors.white,
            ),
          ),
        ),
        themeMode: model.themeMode,
        home: HomeScreen(),
        debugShowCheckedModeBanner: false,
      ),
    );
  }
}