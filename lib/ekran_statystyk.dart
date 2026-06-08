import 'package:flutter/material.dart';

class StatsScreen extends StatelessWidget {
  final String username;

  const StatsScreen({super.key, required this.username});

  @override
  Widget build(BuildContext context) {
    final Color colorBgMain = const Color(0xFFFBF5DD);
    final Color colorBgCard = const Color(0xFFE7E1B1);
    final Color colorGreenLight = const Color(0xFF306D29);
    final Color colorGreenDark = const Color(0xFF0D530E);

    final List<Map<String, dynamic>> mockSkills = [
      {'name': 'Mining', 'level': 42, 'icon': Icons.landscape},
      {'name': 'Combat', 'level': 50, 'icon': Icons.colorize},
      {'name': 'Farming', 'level': 28, 'icon': Icons.agriculture},
      {'name': 'Foraging', 'level': 19, 'icon': Icons.forest},
      {'name': 'Enchanting', 'level': 60, 'icon': Icons.auto_stories},
      {'name': 'Alchemy', 'level': 22, 'icon': Icons.science},
    ];

    return Scaffold(
      backgroundColor: colorBgMain,
      appBar: AppBar(
        backgroundColor: colorBgMain,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: colorGreenDark),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          username,
          style: TextStyle(color: colorGreenDark, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'SkyBlock Skills',
              style: TextStyle(
                color: colorGreenLight,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: GridView.builder(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 1.4,
                ),
                itemCount: mockSkills.length,
                itemBuilder: (context, index) {
                  final skill = mockSkills[index];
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
                            Icon(skill['icon'], color: colorGreenLight, size: 28),
                            Text(
                              'Lvl ${skill['level']}',
                              style: TextStyle(
                                color: colorGreenDark,
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Text(
                          skill['name'],
                          style: TextStyle(
                            color: colorGreenDark,
                            fontSize: 15,
                            fontWeight: FontWeight.w500,
                          ),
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
    );
  }
}
