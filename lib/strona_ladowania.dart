import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _usernameController = TextEditingController();

  // Dostęp do lokalnej bazy danych Hive
  final Box _historyBox = Hive.box('recent_searches');

  // Funkcja, która tylko dodaje wpis do bazy Hive (max 6 bloczków)
  void _addPlayerToHive(String username) {
    if (username.isEmpty) return;

    // Pobieramy aktualną listę z bazy (jeśli pusta, to tworzy nową listę)
    List<dynamic> history = _historyBox.get('players', defaultValue: []);
    List<String> currentHistory = List<String>.from(history);

    // Usuwamy duplikat, jeśli taki nick już istniał
    currentHistory.removeWhere((name) => name.toLowerCase() == username.toLowerCase());

    // Wstawiamy nowy nick na sam początek listy
    currentHistory.insert(0, username);

    // Jeśli jest więcej niż 6 bloczków, usuwamy najstarszy
    if (currentHistory.length > 6) {
      currentHistory = currentHistory.sublist(0, 6);
    }

    // Zapisujemy zaktualizowaną listę z powrotem do bazy Hive
    _historyBox.put('players', currentHistory);

    // Czyścimy pole tekstowe po dodaniu
    _usernameController.clear();
  }

  @override
  Widget build(BuildContext context) {
    // ValueListenableBuilder automatycznie odświeża ekran, gdy dodasz coś do Hive
    return ValueListenableBuilder(
      valueListenable: _historyBox.listenable(),
      builder: (context, Box box, child) {
        // Pobieramy listę zapisanych graczy do wyświetlenia
        List<dynamic> rawHistory = box.get('players', defaultValue: []);
        List<String> history = List<String>.from(rawHistory);

        return Scaffold(
          backgroundColor: const Color(0xFFFBF5DD),
          body: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [

                  Row(
                    children: [
                      Image.asset(
                        'asety/logo.webp',
                        height: 60,
                        fit: BoxFit.contain,
                      ),
                      const SizedBox(width: 12),
                      const Text(
                        'Skyblock Stats',
                        style: TextStyle(color: Color(0xFF0D530E), fontSize: 20, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  const SizedBox(height: 35),

                  // POLE TEKSTOWE
                  const Text(
                    'Wprowadz nick',
                    style: TextStyle(color: Colors.black, fontSize: 15),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _usernameController,
                    style: const TextStyle(color: Colors.black),
                    decoration: InputDecoration(
                      hintText: 'np. Technoblade',
                      hintStyle: const TextStyle(color: Colors.black),
                      filled: true,
                      fillColor: const Color(0xFFE7E1B1),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: BorderSide.none,
                      ),
                      // Przycisk ze strzałką wywołuje zapis do Hive
                      suffixIcon: IconButton(
                        icon: const Icon(Icons.arrow_forward, color: Colors.greenAccent),
                        onPressed: () => _addPlayerToHive(_usernameController.text.trim()),
                      ),
                    ),
                  ),
                  const SizedBox(height: 35),

                  // SEKCJA Z BLOCZKAMI (HISTORIA)
                  if (history.isNotEmpty) ...[
                    const Text(
                      'Recent searches',
                      style: TextStyle(color: Colors.black, fontSize: 15, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 12),

                    // Siatka wyświetlająca bloczki
                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                        childAspectRatio: 2.6,
                      ),
                      itemCount: history.length,
                      itemBuilder: (context, index) {
                        final playerName = history[index];
                        return Container(
                          decoration: BoxDecoration(
                            color: const Color(0xFFE7E1B1),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: Colors.white),
                          ),
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          child: Row(
                            children: [
                              // Okrągły znaczek z pierwszą literą imienia
                              CircleAvatar(
                                backgroundColor: Color(0xFF306D29),
                                radius: 16,
                                child: Text(
                                  playerName[0].toUpperCase(),
                                  style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
                                ),
                              ),
                              const SizedBox(width: 10),
                              // Nazwa wpisanego użytkownika
                              Expanded(
                                child: Text(
                                  playerName,
                                  style: const TextStyle(color: Colors.white, fontSize: 14),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
