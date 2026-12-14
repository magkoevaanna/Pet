import 'package:shared_preferences/shared_preferences.dart';
import '../models/pet_model.dart';

class StorageService {
  Future<void> savePet(PetModel pet) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('hunger', pet.hunger);
    await prefs.setInt('happiness', pet.happiness);
    await prefs.setInt('energy', pet.energy);
    await prefs.setInt('affinity', pet.affinity);
  }

  Future<void> loadPet(PetModel pet) async {
    final prefs = await SharedPreferences.getInstance();
    pet.hunger = prefs.getInt('hunger') ?? 80;
    pet.happiness = prefs.getInt('happiness') ?? 80;
    pet.energy = prefs.getInt('energy') ?? 80;
    pet.affinity = prefs.getInt('affinity') ?? 0;
  }
}
