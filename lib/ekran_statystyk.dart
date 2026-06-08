import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class StatsScreen extends StatefulWidget {
  final String username;
  final String uuid;
  final bool isOffline;
  final Map<String, int>? cachedSkills;

  const StatsScreen({
    super.key,
    required this.username,
    required this.uuid,
    this.isOffline = false,
    this.cachedSkills,
  });

  @override
  State<StatsScreen> createState() => _StatsScreenState();
}

class _StatsScreenState extends State<StatsScreen> {
  bool _isLoading = true;
  String? _errorMessage;

  final Map<String, int> _skills = {
    'Mining': 0,
    'Combat': 0,
    'Farming': 0,
    'Foraging': 0,
    'Enchanting': 0,
    'Alchemy': 0,
  };

  @override
  void initState() {
    super.initState();


    if (widget.isOffline && widget.cachedSkills != null) {
      setState(() {
        _skills.addAll(widget.cachedSkills!);
        _isLoading = false;
        _errorMessage = "Tryb offline – dane z pamięci podręcznej.";
      });
    } else {

      _fetchHypixelAchievements();
    }
  }

  void _fetchHypixelAchievements() async {
    final url = Uri.parse('https://api.hypixel.net/v2/player?key=ce84fbb9-009b-4a02-a1ab-25c1fb8f1e79&uuid=${widget.uuid}');

    try {
      final response = await http.get(url);
      final data = jsonDecode(response.body);

      if (data['success'] != true) {
        String cause = data['cause'] ?? 'Błąd serwera Hypixel';
        throw Exception("Hypixel API Error: $cause");
      }

      if (data['player'] == null) {
        throw Exception("Ten gracz nigdy nie grał na serwerze Hypixel!");
      }

      final playerObj = data['player'];

      if (playerObj['achievements'] != null) {
        final achievements = playerObj['achievements'];

        final Map<String, int> freshSkills = {
          'Mining': (achievements['skyblock_excavator'] ?? 0) as int,
          'Combat': (achievements['skyblock_combat'] ?? 0) as int,
          'Farming': (achievements['skyblock_harvester'] ?? 0) as int,
          'Foraging': (achievements['skyblock_gatherer'] ?? 0) as int,
          'Enchanting': (achievements['skyblock_augmentation'] ?? 0) as int,
          'Alchemy': (achievements['skyblock_concoctor'] ?? 0) as int,
        };


        final Box historyBox = Hive.box('recent_searches');
        List<dynamic> history = historyBox.get('players', defaultValue: []);
        List<Map<String, dynamic>> currentHistory = List<Map<String, dynamic>>.from(
            history.map((item) => Map<String, dynamic>.from(item))
        );

        for (var player in currentHistory) {
          if (player['uuid'] == widget.uuid) {
            player['skills'] = freshSkills;
            break;
          }
        }
        await historyBox.put('players', currentHistory);


        setState(() {
          _skills.addAll(freshSkills);
          _isLoading = false;
        });
        return;
      }


      throw Exception("Brak danych o osiągnięciach SkyBlock dla tego profilu.");

    } catch (e) {

      print("Błąd sieci na ekranie statystyk: $e");

      final Box historyBox = Hive.box('recent_searches');
      List<dynamic> history = historyBox.get('players', defaultValue: []);

      final cachedPlayer = history.firstWhere(
            (p) => p['uuid'] == widget.uuid,
        orElse: () => null,
      );

      if (cachedPlayer != null && cachedPlayer['skills'] != null) {
        setState(() {
          _skills.addAll(Map<String, int>.from(cachedPlayer['skills']));
          _errorMessage = "Brak połączenia. Wyświetlam dane archiwalne.";
          _isLoading = false;
        });
      } else {
        setState(() {
          _errorMessage = "Brak internetu i brak zapisanych danych offline.";
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    const Color colorBgMain = Color(0xFFFBF5DD);
    const Color colorBgCard = Color(0xFFE7E1B1);
    const Color colorGreenLight = Color(0xFF306D29);
    const Color colorGreenDark = Color(0xFF0D530E);

    final Map<String, IconData> skillIcons = {
      'Mining': Icons.landscape,
      'Combat': Icons.colorize,
      'Farming': Icons.agriculture,
      'Foraging': Icons.forest,
      'Enchanting': Icons.auto_stories,
      'Alchemy': Icons.science,
    };

    return Scaffold(
      backgroundColor: colorBgMain,
      appBar: AppBar(
        backgroundColor: colorBgMain,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: colorGreenDark),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          widget.username,
          style: const TextStyle(color: colorGreenDark, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'SkyBlock Achievement Levels',
              style: TextStyle(color: colorGreenLight, fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: _isLoading
                  ? const Center(
                child: CircularProgressIndicator(color: colorGreenDark),
              )
                  : Column(
                children: [
                  if (_errorMessage != null)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12.0),
                      child: Text(
                        _errorMessage!,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                            color: widget.isOffline ? colorGreenLight : Colors.red,
                            fontSize: 14,
                            fontWeight: FontWeight.w600
                        ),
                      ),
                    ),
                  Expanded(
                    child: GridView.builder(
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                        childAspectRatio: 1.4,
                      ),
                      itemCount: _skills.length,
                      itemBuilder: (context, index) {
                        String skillName = _skills.keys.elementAt(index);
                        int skillLevel = _skills[skillName] ?? 0;

                        return Container(
                          decoration: BoxDecoration(
                            color: colorBgCard,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: colorGreenLight.withOpacity(0.2)),
                          ),
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Icon(skillIcons[skillName], color: colorGreenLight, size: 28),
                                  Text(
                                    'Lvl $skillLevel',
                                    style: const TextStyle(color: colorGreenDark, fontSize: 18, fontWeight: FontWeight.bold),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              Text(
                                skillName,
                                style: const TextStyle(color: colorGreenDark, fontSize: 15, fontWeight: FontWeight.w500),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
