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
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;
  final Box _historyBox = Hive.box('recent_searches');

  @override
  void dispose() {
    _usernameController.dispose();
    super.dispose();
  }

  String _formatUUID(String cleanUUID) {
    if (cleanUUID.length != 32) return cleanUUID;
    return "${cleanUUID.substring(0, 8)}-"
        "${cleanUUID.substring(8, 12)}-"
        "${cleanUUID.substring(12, 16)}-"
        "${cleanUUID.substring(16, 20)}-"
        "${cleanUUID.substring(20)}";
  }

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
        final String uuid = _formatUUID(data['id']);

        List<dynamic> history = _historyBox.get('players', defaultValue: []);
        List<Map<String, dynamic>> currentHistory = List<Map<String, dynamic>>.from(
            history.map((item) => Map<String, dynamic>.from(item))
        );

        final existingPlayer = currentHistory.firstWhere(
              (p) => p['username'].toLowerCase() == officialName.toLowerCase(),
          orElse: () => {},
        );

        Map<String, int> savedSkills = existingPlayer.isNotEmpty && existingPlayer['skills'] != null
            ? Map<String, int>.from(existingPlayer['skills'])
            : {'Mining': 0, 'Combat': 0, 'Farming': 0, 'Foraging': 0, 'Enchanting': 0, 'Alchemy': 0};

        currentHistory.removeWhere((p) => p['username'].toLowerCase() == officialName.toLowerCase());

        currentHistory.insert(0, {
          'username': officialName,
          'uuid': uuid,
          'skills': savedSkills,
        });

        if (currentHistory.length > 6) {
          currentHistory = currentHistory.sublist(0, 6);
        }

        await _historyBox.put('players', currentHistory);

        setState(() {
          _isLoading = false;
        });
        _usernameController.clear();

        if (mounted) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => StatsScreen(username: officialName, uuid: uuid),
            ),
          );
        }
      } else {
        setState(() {
          _isLoading = false;
        });
        _showError('Gracz "$username" nie istnieje w bazie Mojang!');
      }
    } catch (e) {
      List<dynamic> history = _historyBox.get('players', defaultValue: []);
      List<Map<String, dynamic>> currentHistory = List<Map<String, dynamic>>.from(
          history.map((item) => Map<String, dynamic>.from(item))
      );

      final cachedPlayer = currentHistory.firstWhere(
            (p) => p['username'].toLowerCase() == username.toLowerCase(),
        orElse: () => {},
      );

      setState(() {
        _isLoading = false;
      });

      if (cachedPlayer.isNotEmpty) {
        if (mounted) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => StatsScreen(
                username: cachedPlayer['username'],
                uuid: cachedPlayer['uuid'],
                isOffline: true,
                cachedSkills: Map<String, int>.from(cachedPlayer['skills'] ?? {}),
              ),
            ),
          );
        }
      } else {
        _showError('Brak internetu i brak zapisanego profilu w bazie.');
      }
    }
  }

  void _showError(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message), backgroundColor: Colors.red),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
        valueListenable: _historyBox.listenable(),
        builder: (context, Box box, child) {
          List<dynamic> rawHistory = box.get('players', defaultValue: []);
          List<Map<String, dynamic>> history = List<Map<String, dynamic>>.from(
              rawHistory.map((item) => Map<String, dynamic>.from(item))
          );

          return Scaffold(
              backgroundColor: const Color(0xFFFBF5DD),
              body: SafeArea(
                child: Padding(
                    padding: const EdgeInsets.all(24.0),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                      Row(
                      children: [
                      Image.asset(
                        'asety/logo.webp',
                        height: 70,
                        fit: BoxFit.contain,
                      ),
                      const SizedBox(width: 12),
                      const Text(
                        'SkyBlock Stats',
                        style: TextStyle(color: Color(0xFF0D530E), fontSize: 20, fontWeight: FontWeight.bold),
                      ),
                      ],
                    ),
                    const SizedBox(height: 35),
                    const Text(
                      'Podaj nazwe',
                      style: TextStyle(color: Color(0xFF306D29), fontSize: 15, fontWeight: FontWeight.w500),
                    ),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: _usernameController,
                      style: const TextStyle(color: Color(0xFF0D530E), fontWeight: FontWeight.w500),
                      decoration: InputDecoration(
                        hintText: 'np. Technoblade',
                        hintStyle: const TextStyle(color: Colors.black45),
                        filled: true,
                        fillColor: const Color(0xFFE7E1B1),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Color(0xFF306D29), width: 1.5)),
                        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Color(0xFF306D29), width: 1.5)),
                        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Color(0xFF0D530E), width: 2.0)),
                        suffixIcon: _isLoading
                            ? const Padding(padding: EdgeInsets.all(12.0), child: CircularProgressIndicator(strokeWidth: 2, color: Color(0xFF0D530E)))
                            : IconButton(
                          icon: const Icon(Icons.arrow_forward, color: Color(0xFF0D530E)),
                          onPressed: () => _searchAndAddPlayer(_usernameController.text.trim()),
                        ),
                      ),
                    ),
                    const SizedBox(height: 35),
                    if (history.isNotEmpty) ...[
                const Text(
                'Ostatnie Wyszukiwania:',
                style: TextStyle(color: Color(0xFF306D29), fontSize: 15, fontWeight: FontWeight.bold),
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
                    final player = history[index];
                    final String playerName = player['username'] ?? 'Unknown';
                    return InkWell(
                        onTap: () => _searchAndAddPlayer(playerName),
                        borderRadius: BorderRadius.circular(8),
                        child: Container(
                          decoration: BoxDecoration(
                            color: const Color(0xFFE7E1B1),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: const Color(0xFF306D29).withOpacity(0.2)),
                          ),
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          child: Row(
                              children: [
                              CircleAvatar(
                              backgroundColor: const Color(0xFF306D29),
                                radius: 16,
                                child: Text(
                                  playerName.toUpperCase().substring(0, 1),
                                  style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
                                ),
                              ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    playerName,
                                    style: const TextStyle(color: Color(0xFF0D530E), fontSize: 14, fontWeight: FontWeight.bold),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                          ),
                        ),
                    );
                  },
              ),
                    ],
                        ],
                      ),
                    ),
                ),
              ));
        },
    );
  }
}