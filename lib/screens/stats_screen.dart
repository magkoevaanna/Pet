import 'package:flutter/material.dart';
import '../models/pet_model.dart';

class StatsScreen extends StatelessWidget {
  final PetModel pet;

  const StatsScreen({super.key, required this.pet});

  @override
  Widget build(BuildContext context) {
    final reversedHistory = pet.history.reversed.toList();

    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF282138),
        iconTheme: const IconThemeData(color: Color(0xFFFFD166)),
        title: const Text(
          'ЖУРНАЛ И СТАТИСТИКА',
          style: TextStyle(
            color: Color(0xFFFFD166),
            fontWeight: FontWeight.bold,
            fontSize: 16,
            letterSpacing: 1.5,
          ),
        ),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: _buildSummaryCard(
                    'Поколение',
                    '#${pet.generation}',
                    Icons.auto_awesome,
                    const Color(0xFFFFD166),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _buildSummaryCard(
                    'Смертей',
                    '${pet.deathsCount}',
                    Icons.heart_broken,
                    const Color(0xFFFF758F),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: _buildSummaryCard(
                    'Дата старта',
                    pet.birthDate,
                    Icons.calendar_today,
                    const Color(0xFF70D6FF),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _buildSummaryCard(
                    'Любимое блюдо',
                    pet.favoriteFood,
                    Icons.restaurant,
                    const Color(0xFF06D6A0),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            const Text(
              'АКТИВНОСТЬ ПО ДНЯМ',
              style: TextStyle(
                color: Color(0xFFFFD166),
                fontWeight: FontWeight.bold,
                fontSize: 14,
                letterSpacing: 1.2,
              ),
            ),
            const SizedBox(height: 10),
            Expanded(
              child: ListView.builder(
                itemCount: reversedHistory.length,
                itemBuilder: (context, index) {
                  final record = reversedHistory[index];
                  return Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: const Color(0xFF282138),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: const Color(0xFF4A3F6B),
                        width: 2,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'День ${record.dayNumber}',
                              style: const TextStyle(
                                color: Color(0xFFFFD166),
                                fontWeight: FontWeight.bold,
                                fontSize: 15,
                              ),
                            ),
                            Text(
                              record.dateLabel,
                              style: const TextStyle(
                                color: Colors.white54,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Еда: ${record.feeds}',
                              style: const TextStyle(
                                color: Color(0xFFFF758F),
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                              ),
                            ),
                            Text(
                              'Игры: ${record.games}',
                              style: const TextStyle(
                                color: Color(0xFFC77DFF),
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                              ),
                            ),
                            Text(
                              'Сон: ${record.sleeps}',
                              style: const TextStyle(
                                color: Color(0xFF70D6FF),
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                              ),
                            ),
                          ],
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

  Widget _buildSummaryCard(
    String title,
    String value,
    IconData icon,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF282138),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFF4A3F6B), width: 2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: 18),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: TextStyle(
              color: color,
              fontSize: 15,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
