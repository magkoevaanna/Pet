import 'dart:async';
import 'package:flutter/material.dart';
import 'models/pet_model.dart';
import 'screens/playroom_tab.dart';
import 'screens/stats_screen.dart';
import 'services/storage_service.dart';
import 'widgets/pet_widgets.dart';

void main() {
  runApp(const PocketPetApp());
}

class PocketPetApp extends StatelessWidget {
  const PocketPetApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Pocket Pet',
      theme: ThemeData(
        scaffoldBackgroundColor: const Color(0xFF1A1625),
        fontFamily: 'Courier',
      ),
      home: const PetHomeScreen(),
    );
  }
}

class PetHomeScreen extends StatefulWidget {
  const PetHomeScreen({super.key});

  @override
  State<PetHomeScreen> createState() => _PetHomeScreenState();
}

class _PetHomeScreenState extends State<PetHomeScreen> {
  final PetModel pet = PetModel();
  final StorageService storage = StorageService();

  int currentTabIndex = 0;
  bool isBouncing = false;
  Timer? lifeTimer;
  Timer? bounceTimer;

  @override
  void initState() {
    super.initState();
    _initPet();

    lifeTimer = Timer.periodic(const Duration(seconds: 2), (timer) {
      setState(() {
        pet.tick();
      });
      storage.savePet(pet);
    });

    bounceTimer = Timer.periodic(const Duration(milliseconds: 600), (timer) {
      setState(() {
        isBouncing = !isBouncing;
      });
    });
  }

  Future<void> _initPet() async {
    await storage.loadPet(pet);
    if (mounted) {
      setState(() {});
    }
  }

  @override
  void dispose() {
    lifeTimer?.cancel();
    bounceTimer?.cancel();
    super.dispose();
  }

  void _triggerTempAction(VoidCallback action) {
    if (pet.isSleeping || pet.isDead) return;
    setState(() {
      action();
    });
    storage.savePet(pet);

    Future.delayed(const Duration(milliseconds: 2200), () {
      if (mounted) {
        setState(() {
          pet.currentAction = '';
        });
      }
    });
  }

  void _openStats() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => StatsScreen(pet: pet),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF282138),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.bar_chart, color: Color(0xFFFFD166)),
          onPressed: _openStats,
        ),
        title: const Text(
          'POCKET PET',
          style: TextStyle(
            color: Color(0xFFFFD166),
            fontWeight: FontWeight.bold,
            fontSize: 16,
            letterSpacing: 1.5,
          ),
        ),
        actions: [
          GestureDetector(
            onTap: () {
              setState(() {
                pet.isNight = !pet.isNight;
              });
            },
            child: Container(
              margin: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
              padding: const EdgeInsets.symmetric(horizontal: 10),
              decoration: BoxDecoration(
                color: const Color(0xFF1A1625),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFFFD166), width: 1.5),
              ),
              child: Row(
                children: [
                  Text(
                    'День ${pet.day}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Icon(
                    pet.isNightMode ? Icons.nightlight_round : Icons.wb_sunny,
                    color: const Color(0xFFFFD166),
                    size: 16,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFF282138),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFF4A3F6B), width: 2),
                ),
                child: Column(
                  children: [
                    StatBar(
                      label: 'Сытость',
                      value: pet.hunger,
                      barColor: const Color(0xFFFF758F),
                    ),
                    const SizedBox(height: 6),
                    StatBar(
                      label: 'Радость',
                      value: pet.happiness,
                      barColor: const Color(0xFFFFD166),
                    ),
                    const SizedBox(height: 6),
                    StatBar(
                      label: 'Энергия',
                      value: pet.energy,
                      barColor: const Color(0xFF70D6FF),
                    ),
                    const SizedBox(height: 6),
                    StatBar(
                      label: 'Близость',
                      value: pet.affinity,
                      barColor: const Color(0xFFC77DFF),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Center(
                  child: pet.isDead
                      ? _buildGameOverView()
                      : currentTabIndex == 2
                          ? PlayroomTab(
                              isDisabled: pet.isSleeping,
                              onWin: () {
                                setState(() {
                                  pet.winMiniGame();
                                });
                                storage.savePet(pet);
                              },
                            )
                          : _buildRoomViewport(),
                ),
              ),
              if (!pet.isDead) _buildRoomControls(),
            ],
          ),
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: currentTabIndex,
        onTap: (index) {
          setState(() {
            currentTabIndex = index;
          });
        },
        backgroundColor: const Color(0xFF282138),
        selectedItemColor: const Color(0xFFFFD166),
        unselectedItemColor: Colors.white54,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.bed),
            label: 'Спальня',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.kitchen),
            label: 'Кухня',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.videogame_asset),
            label: 'Игровая',
          ),
        ],
      ),
    );
  }

  Widget _buildRoomViewport() {
    return Container(
      width: 280,
      height: 280,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFFFD166), width: 4),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFFFD166).withValues(alpha: 0.2),
            blurRadius: 20,
            spreadRadius: 2,
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: pet.isSleeping
            ? Image.asset(
                'assets/moon.png',
                fit: BoxFit.cover,
              )
            : Stack(
                alignment: Alignment.bottomCenter,
                children: [
                  Positioned.fill(
                    child: Image.asset(
                      pet.getRoomAsset(currentTabIndex),
                      fit: BoxFit.cover,
                    ),
                  ),
                  AnimatedPositioned(
                    duration: const Duration(milliseconds: 400),
                    curve: Curves.easeInOut,
                    bottom: isBouncing ? 24 : 16,
                    child: Image.asset(
                      pet.getPetAsset(),
                      width: 145,
                      height: 145,
                      fit: BoxFit.contain,
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  Widget _buildRoomControls() {
    if (currentTabIndex == 2) {
      return const SizedBox(height: 10);
    }

    if (currentTabIndex == 1) {
      return Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          PetActionButton(
            label: 'Шашлык',
            icon: Icons.kebab_dining,
            color: const Color(0xFFFF758F),
            onPressed: () => _triggerTempAction(() => pet.feedFood('kebab')),
          ),
          PetActionButton(
            label: 'Яблоко',
            icon: Icons.eco,
            color: const Color(0xFF06D6A0),
            onPressed: () => _triggerTempAction(() => pet.feedFood('apple')),
          ),
          PetActionButton(
            label: 'Тортик',
            icon: Icons.cake,
            color: const Color(0xFFFFD166),
            onPressed: () => _triggerTempAction(() => pet.feedFood('cake')),
          ),
        ],
      );
    }

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        PetActionButton(
          label: 'Погладить',
          icon: Icons.favorite,
          color: const Color(0xFFFFD166),
          onPressed: () => _triggerTempAction(pet.petAction),
        ),
        PetActionButton(
          label: pet.isSleeping ? 'Разбудить' : 'Спать',
          icon: pet.isSleeping ? Icons.wb_sunny : Icons.bedtime,
          color: const Color(0xFF70D6FF),
          onPressed: () {
            setState(() {
              pet.toggleSleep();
            });
              storage.savePet(pet);
          },
        ),
      ],
    );
  }
  Widget _buildGameOverView() {
  return Container(
  padding: const EdgeInsets.all(24),
  decoration: BoxDecoration(
  color: const Color(0xFF282138),
  borderRadius: BorderRadius.circular(20),
  border: Border.all(color: const Color(0xFFFF758F), width: 3),
  ),
  child: Column(
  mainAxisSize: MainAxisSize.min,
  children: [
  const Icon(
  Icons.heart_broken,
  color: Color(0xFFFF758F),
  size: 56,
  ),
  const SizedBox(height: 12),
  const Text(
  'Питомец не выдержал голода и усталости...',
  textAlign: TextAlign.center,
  style: TextStyle(
  color: Colors.white,
  fontSize: 16,
  fontWeight: FontWeight.bold,
  ),
  ),
const SizedBox(height: 8),
Text(
'Прожито дней: ${pet.day}',
style: const TextStyle(color: Colors.white70, fontSize: 14),
),
const SizedBox(height: 20),
ElevatedButton.icon(
onPressed: () {
setState(() {
pet.revive();
});
storage.savePet(pet);
},
icon: const Icon(Icons.refresh),
label: const Text(
'Новое поколение',
style: TextStyle(fontWeight: FontWeight.bold),
),
style: ElevatedButton.styleFrom(
backgroundColor: const Color(0xFFFF758F),
foregroundColor: Colors.white,
padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
),
),
],
),
);
}
}