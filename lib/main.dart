import 'dart:async';
import 'package:flutter/material.dart';
import 'models/pet_model.dart';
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

  void _performTemporaryAction(VoidCallback action) {
    if (pet.isSleeping) return;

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

  void _handleSleepButton() {
    setState(() {
      pet.toggleSleep();
    });
    storage.savePet(pet);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF282138),
        elevation: 0,
        centerTitle: true,
        title: const Text(
          'POCKET PET',
          style: TextStyle(
            color: Color(0xFFFFD166),
            fontWeight: FontWeight.bold,
            letterSpacing: 2,
          ),
        ),
        actions: [
          IconButton(
            icon: Icon(
              pet.isNightMode ? Icons.wb_sunny : Icons.nightlight_round,
              color: const Color(0xFFFFD166),
            ),
            onPressed: () {
              setState(() {
                pet.isNight = !pet.isNight;
              });
            },
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.all(14),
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
                    const SizedBox(height: 8),
                    StatBar(
                      label: 'Радость',
                      value: pet.happiness,
                      barColor: const Color(0xFFFFD166),
                    ),
                    const SizedBox(height: 8),
                    StatBar(
                      label: 'Энергия',
                      value: pet.energy,
                      barColor: const Color(0xFF70D6FF),
                    ),
                    const SizedBox(height: 8),
                    StatBar(
                      label: 'Близость',
                      value: pet.affinity,
                      barColor: const Color(0xFFC77DFF),
                    ),
                  ],
                ),
              ),
              Container(
                width: 300,
                height: 300,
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
                                pet.getRoomAsset(),
                                fit: BoxFit.cover,
                              ),
                            ),
                            AnimatedPositioned(
                              duration: const Duration(milliseconds: 400),
                              curve: Curves.easeInOut,
                              bottom: isBouncing ? 26 : 18,
                              child: Image.asset(
                                pet.getPetAsset(),
                                width: 155,
                                height: 155,
                                fit: BoxFit.contain,
                              ),
                            ),
                          ],
                        ),
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  PetActionButton(
                    label: 'Покормить',
                    icon: Icons.restaurant,
                    color: const Color(0xFFFF758F),
                    onPressed: () => _performTemporaryAction(pet.feed),
                  ),
                  PetActionButton(
                    label: 'Погладить',
                    icon: Icons.favorite,
                    color: const Color(0xFFFFD166),
                    onPressed: () => _performTemporaryAction(pet.play),
                  ),
                  PetActionButton(
                    label: pet.isSleeping ? 'Разбудить' : 'Спать',
                    icon: pet.isSleeping ? Icons.wb_sunny : Icons.bedtime,
                    color: const Color(0xFF70D6FF),
                    onPressed: _handleSleepButton,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
