import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart'; // Import bazy Hive
import 'strona_ladowania.dart';

void main() async {
  // 1. Wymagane przez Flutter przy asynchronicznym main()
  WidgetsFlutterBinding.ensureInitialized();

  // 2. Inicjalizacja bazy danych Hive
  await Hive.initFlutter();

  // 3. OTWARCIE BAZY - Tego brakowało lub nie wykonało się przed runApp!
  await Hive.openBox('recent_searches');

  // 4. Uruchomienie aplikacji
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
