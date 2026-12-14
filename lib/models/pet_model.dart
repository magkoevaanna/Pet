class PetModel {
  int hunger;
  int happiness;
  int energy;
  int affinity;
  bool isNight;
  bool isSleeping;
  String currentAction;

  PetModel({
    this.hunger = 80,
    this.happiness = 80,
    this.energy = 80,
    this.affinity = 0,
    this.isNight = false,
    this.isSleeping = false,
    this.currentAction = '',
  });

  bool get isNightMode => isNight || energy < 35;

  void tick() {
    if (isSleeping) {
      energy = (energy + 8).clamp(0, 100);
      if (hunger > 0) hunger -= 1;
      if (energy >= 100) {
        isSleeping = false;
        isNight = false;
      }
      return;
    }

    if (hunger > 0) hunger -= 1;
    if (happiness > 0) happiness -= 1;
    if (energy > 0) energy -= 1;

    if (energy <= 35) {
      isNight = true;
    }

    if (energy == 0) {
      isSleeping = true;
      currentAction = '';
    }
  }

  void feed() {
    if (isSleeping) return;
    hunger = (hunger + 12).clamp(0, 100);
    affinity = (affinity + 1).clamp(0, 100);
    currentAction = 'eating';
  }

  void play() {
    if (isSleeping) return;
    happiness = (happiness + 15).clamp(0, 100);
    energy = (energy - 5).clamp(0, 100);
    affinity = (affinity + 1).clamp(0, 100);
    currentAction = 'playing';
  }

  void toggleSleep() {
    isSleeping = !isSleeping;
    currentAction = '';
    if (isSleeping) {
      isNight = true;
      affinity = (affinity + 1).clamp(0, 100);
    } else if (energy > 40) {
      isNight = false;
    }
  }

  String getRoomAsset() {
    if (currentAction == 'eating') return 'assets/kitchen.png';
    if (isNightMode) return 'assets/room_night.png';
    return 'assets/room_day.png';
  }

  String getPetAsset() {
    if (currentAction == 'eating') return 'assets/eat.png';
    if (isNightMode) return 'assets/tired.png';
    if (hunger < 30 || happiness < 30) return 'assets/sad.png';
    return 'assets/idle.png';
  }
}
