import 'package:flutter/material.dart';
import 'package:media_kit/media_kit.dart';
import 'screens/home_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  MediaKit.ensureInitialized();
  runApp(const BloodMovieApp());
}

class BloodMovieApp extends StatelessWidget {
  const BloodMovieApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'BLOOD MOVIE PLAYER',
      theme: ThemeData.dark().copyWith(scaffoldBackgroundColor: const Color(0xFF07070B)),
      home: const HomeScreen(),
    );
  }
}
