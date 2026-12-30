import 'package:shared_preferences/shared_preferences.dart';
import '../models/pet_model.dart';

class StorageService {
  Future<void> savePet(PetModel pet) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('hunger', pet.hunger);
    await prefs.setInt('happiness', pet.happiness);
    await prefs.setInt('energy', pet.energy);
    await prefs.setInt('affinity', pet.affinity);
    await prefs.setInt('day', pet.day);
    await prefs.setInt('generation', pet.generation);
    await prefs.setInt('deathsCount', pet.deathsCount);
    await prefs.setInt('kebabCount', pet.kebabCount);
    await prefs.setInt('appleCount', pet.appleCount);
    await prefs.setInt('cakeCount', pet.cakeCount);
    await prefs.setString('birthDate', pet.birthDate);
    await prefs.setBool('isDead', pet.isDead);
    final rawHistory = pet.history.map((e) => e.serialize()).toList();
    await prefs.setStringList('history', rawHistory);
  }

  Future<void> loadPet(PetModel pet) async {
    final prefs = await SharedPreferences.getInstance();
    pet.hunger = prefs.getInt('hunger') ?? 80;
    pet.happiness = prefs.getInt('happiness') ?? 80;
    pet.energy = prefs.getInt('energy') ?? 80;
    pet.affinity = prefs.getInt('affinity') ?? 0;
    pet.day = prefs.getInt('day') ?? 1;
    pet.generation = prefs.getInt('generation') ?? 1;
    pet.deathsCount = prefs.getInt('deathsCount') ?? 0;
    pet.kebabCount = prefs.getInt('kebabCount') ?? 0;
    pet.appleCount = prefs.getInt('appleCount') ?? 0;
    pet.cakeCount = prefs.getInt('cakeCount') ?? 0;
    pet.birthDate = prefs.getString('birthDate') ?? '';
    pet.isDead = prefs.getBool('isDead') ?? false;
    final rawHistory = prefs.getStringList('history') ?? [];
    if (rawHistory.isNotEmpty) {
      pet.history = rawHistory.map((e) => DayRecord.deserialize(e)).toList();
    }
    pet.ensureInitialized();
  }
}
