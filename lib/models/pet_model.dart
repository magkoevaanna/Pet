class DayRecord {
  final int dayNumber;
  final String dateLabel;
  int feeds;
  int games;
  int sleeps;

  DayRecord({
    required this.dayNumber,
    required this.dateLabel,
    this.feeds = 0,
    this.games = 0,
    this.sleeps = 0,
  });

  String serialize() {
    return '$dayNumber|$dateLabel|$feeds|$games|$sleeps';
  }

  factory DayRecord.deserialize(String raw) {
    final parts = raw.split('|');
    return DayRecord(
      dayNumber: int.parse(parts[0]),
      dateLabel: parts[1],
      feeds: int.parse(parts[2]),
      games: int.parse(parts[3]),
      sleeps: int.parse(parts[4]),
    );
  }
}

class PetModel {
  int hunger;
  int happiness;
  int energy;
  int affinity;
  int day;
  int generation;
  int deathsCount;
  int kebabCount;
  int appleCount;
  int cakeCount;
  String birthDate;
  bool isNight;
  bool isSleeping;
  bool isDead;
  String currentAction;
  List<DayRecord> history;

  PetModel({
    this.hunger = 80,
    this.happiness = 80,
    this.energy = 80,
    this.affinity = 0,
    this.day = 1,
    this.generation = 1,
    this.deathsCount = 0,
    this.kebabCount = 0,
    this.appleCount = 0,
    this.cakeCount = 0,
    this.birthDate = '',
    this.isNight = false,
    this.isSleeping = false,
    this.isDead = false,
    this.currentAction = '',
    List<DayRecord>? history,
  }) : history = history ?? [];

  bool get isNightMode => isNight || energy < 35;

  String get todayDateString {
    final now = DateTime.now();
    final d = now.day.toString().padLeft(2, '0');
    final m = now.month.toString().padLeft(2, '0');
    return '$d.$m.${now.year}';
  }

  void ensureInitialized() {
    if (birthDate.isEmpty) {
      birthDate = todayDateString;
    }
    if (history.isEmpty) {
      history.add(DayRecord(dayNumber: day, dateLabel: todayDateString));
    }
  }

  DayRecord get currentDayRecord {
    ensureInitialized();
    final existing = history.where((r) => r.dayNumber == day);
    if (existing.isNotEmpty) {
      return existing.first;
    }
    final created = DayRecord(dayNumber: day, dateLabel: todayDateString);
    history.add(created);
    return created;
  }

  String get favoriteFood {
    if (kebabCount == 0 && appleCount == 0 && cakeCount == 0) {
      return 'Пока не выбрано';
    }
    if (kebabCount >= appleCount && kebabCount >= cakeCount) {
      return 'Шашлычок ($kebabCount)';
    }
    if (appleCount >= kebabCount && appleCount >= cakeCount) {
      return 'Яблоко ($appleCount)';
    }
    return 'Тортик ($cakeCount)';
  }

  void tick() {
    ensureInitialized();
    if (isDead) return;

    if (isSleeping) {
      energy = (energy + 8).clamp(0, 100);
      if (hunger > 0) hunger -= 1;
      if (energy >= 100) {
        isSleeping = false;
        isNight = false;
        day += 1;
        currentDayRecord;
      }
      return;
    }

    if (hunger > 0) hunger -= 2;
    if (happiness > 0) happiness -= 1;
    if (energy > 0) energy -= 2;

    if (energy <= 35) {
      isNight = true;
    }

    if (hunger == 0 && energy == 0) {
      isDead = true;
      isSleeping = false;
      currentAction = '';
      deathsCount += 1;
    }
  }

  void feedFood(String type) {
    if (isSleeping || isDead) return;
    if (type == 'kebab') {
      hunger = (hunger + 20).clamp(0, 100);
      kebabCount += 1;
    } else if (type == 'apple') {
      hunger = (hunger + 12).clamp(0, 100);
      energy = (energy + 6).clamp(0, 100);
      appleCount += 1;
    } else if (type == 'cake') {
      hunger = (hunger + 15).clamp(0, 100);
      happiness = (happiness + 15).clamp(0, 100);
      cakeCount += 1;
    }
    affinity = (affinity + 1).clamp(0, 100);
    currentDayRecord.feeds += 1;
    currentAction = 'eating';
  }

  void petAction() {
    if (isSleeping || isDead) return;
    happiness = (happiness + 12).clamp(0, 100);
    energy = (energy - 3).clamp(0, 100);
    affinity = (affinity + 1).clamp(0, 100);
    currentAction = 'playing';
  }

  void winMiniGame() {
    if (isSleeping || isDead) return;
    happiness = (happiness + 20).clamp(0, 100);
    energy = (energy - 5).clamp(0, 100);
    affinity = (affinity + 2).clamp(0, 100);
    currentDayRecord.games += 1;
  }

  void toggleSleep() {
    if (isDead) return;
    isSleeping = !isSleeping;
    currentAction = '';
    if (isSleeping) {
      isNight = true;
      affinity = (affinity + 1).clamp(0, 100);
      currentDayRecord.sleeps += 1;
    } else if (energy > 40) {
      isNight = false;
    }
  }

  void revive() {
    isDead = false;
    isSleeping = false;
    isNight = false;
    hunger = 80;
    happiness = 80;
    energy = 80;
    affinity = 0;
    day = 1;
    generation += 1;
    birthDate = todayDateString;
    history.clear();
    history.add(DayRecord(dayNumber: 1, dateLabel: todayDateString));
  }

  String getRoomAsset(int tabIndex) {
    if (tabIndex == 1 || currentAction == 'eating') {
      return 'assets/kitchen.png';
    }
    if (isNightMode) {
      return 'assets/room_night.png';
    }
    return 'assets/room_day.png';
  }

  String getPetAsset() {
    if (currentAction == 'eating') return 'assets/eat.png';
    if (isNightMode) return 'assets/tired.png';
    if (hunger < 30 || happiness < 30) return 'assets/sad.png';
    return 'assets/idle.png';
  }
}
