import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'strona_ladowania.dart';
import 'ekran_statystyk.dart';
void main() async {

  WidgetsFlutterBinding.ensureInitialized();


  await Hive.initFlutter();


  await Hive.openBox('recent_searches');


  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Hypixel Stats',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.deepPurple,
      ),
      home: const SearchScreen(),
    );
  }
}
