import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'ekran_statystyk.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _usernameController = TextEditingController();


  final Box _historyBox = Hive.box('recent_searches');

  bool _isLoading = false;
  void _searchAndAddPlayer(String username) async {
    if (username.isEmpty) return;

    setState(() {
      _isLoading = true;
    });


    final url = Uri.parse('https://api.mojang.com/users/profiles/minecraft/$username');

    try {
      final response = await http.get(url);

      if (response.statusCode == 200) {

        final data = jsonDecode(response.body);
        final String officialName = data['name'];
        final String uuid = data['id'];


        List<dynamic> history = _historyBox.get('players', defaultValue: []);
        List<String> currentHistory = List<String>.from(history);
        currentHistory.removeWhere((name) => name.toLowerCase() == officialName.toLowerCase());
        currentHistory.insert(0, officialName);

        if (currentHistory.length > 6) {
          currentHistory = currentHistory.sublist(0, 6);
        }
        _historyBox.put('players', currentHistory);

        setState(() {
          _isLoading = false;
        });

        _usernameController.clear();


        if (mounted) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => StatsScreen(username: officialName),
            ),
          );
        }
      } else if (response.statusCode == 404) {
        _showError('Gracz "$username" nie istnieje w bazie Minecraft!');
      } else {
        _showError('Błąd komunikacji z serwerem Mojang. Spróbuj później.');
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      _showError('Brak połączenia z siecią. Sprawdź internet.');
    }
  }


  void _showError(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {

    return ValueListenableBuilder(
      valueListenable: _historyBox.listenable(),
      builder: (context, Box box, child) {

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

                      suffixIcon: IconButton(
                        icon: const Icon(Icons.arrow_forward, color: Colors.greenAccent),
                        onPressed: () => _searchAndAddPlayer(_usernameController.text.trim()),
                      ),
                    ),
                  ),
                  const SizedBox(height: 35),


                  if (history.isNotEmpty) ...[
                    const Text(
                      'Recent searches',
                      style: TextStyle(color: Colors.black, fontSize: 15, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 12),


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
                        return InkWell(
                            onTap: () {

                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => StatsScreen(username: playerName),
                                ),
                              );
                            },
                            borderRadius: BorderRadius.circular(8),
                            child: Container(
                              decoration: BoxDecoration(
                                color: const Color(0xFFE7E1B1),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: Colors.white),
                              ),
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          child: Row(
                            children: [

                              CircleAvatar(
                                backgroundColor: Color(0xFF306D29),
                                radius: 16,
                                child: Text(
                                  playerName[0].toUpperCase(),
                                  style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
                                ),
                              ),
                              const SizedBox(width: 10),

                              Expanded(
                                child: Text(
                                  playerName,
                                  style: const TextStyle(color: Colors.white, fontSize: 14),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                            )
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
