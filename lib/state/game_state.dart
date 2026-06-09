import 'dart:async';
import 'dart:math';
import 'package:flutter/foundation.dart';

// Represents an animal guest
class Guest {
  final String id;
  final String type; // 'monkey', 'duck', 'bear', 'elephant', 'capybara'
  final String name;
  final List<String> requestedIngredients; // e.g. ['citrus', 'lavender']
  bool isSatisfied = false;

  Guest({
    required this.id,
    required this.type,
    required this.name,
    required this.requestedIngredients,
  });

  factory Guest.generateRandom() {
    final random = Random();
    final types = ['monkey', 'duck', 'bear', 'elephant', 'capybara'];
    final type = types[random.nextInt(types.length)];
    final id = DateTime.now().microsecondsSinceEpoch.toString() + '_' + random.nextInt(100).toString();

    String name = '';
    List<String> reqs = [];

    switch (type) {
      case 'monkey':
        name = '원숭이 (Monkey)';
        reqs = ['citrus', if (random.nextBool()) 'lavender'];
        break;
      case 'duck':
        name = '아기오리 (Duck)';
        reqs = ['mint', if (random.nextBool()) 'berry'];
        break;
      case 'bear':
        name = '반달곰 (Bear)';
        reqs = ['honey', if (random.nextBool()) 'mint'];
        break;
      case 'elephant':
        name = '아기코끼리 (Elephant)';
        reqs = ['citrus', 'soap'];
        break;
      case 'capybara':
        name = '온천친구 카피바라 (Capybara)';
        reqs = ['lavender', 'berry'];
        break;
    }

    return Guest(id: id, type: type, name: name, requestedIngredients: reqs);
  }
}

// Represents a Hot Spring Pool
class BathPool {
  final int id;
  final String name;
  final int totalSlots;
  final List<Guest?> slots; // List of guests currently in the pool (null if empty)
  final Map<String, int> addedIngredients = {};
  
  bool isSoaking = false;
  int soakTimeLeft = 0; // seconds
  int totalSoakDuration = 15; // default 15s
  double accumulatedPoints = 0.0;
  bool pointsReadyToCollect = false;

  BathPool({
    required this.id,
    required this.name,
    required this.totalSlots,
  }) : slots = List<Guest?>.filled(totalSlots, null);

  // Check if the pool is full of guests
  bool get isFull => !slots.contains(null);

  // Check if there are any guests in the pool
  bool get hasGuests => slots.any((g) => g != null);

  // Count active guests
  int get guestCount => slots.where((g) => g != null).length;

  // Clear ingredients and guests after soak is complete
  void clear() {
    for (int i = 0; i < slots.length; i++) {
      slots[i] = null;
    }
    addedIngredients.clear();
    isSoaking = false;
    soakTimeLeft = 0;
    accumulatedPoints = 0.0;
    pointsReadyToCollect = false;
  }
}

class UpgradeItem {
  final String id;
  final String name;
  final String description;
  final int maxLevel;
  int currentLevel;
  final List<int> costs; // cost per level upgrade

  UpgradeItem({
    required this.id,
    required this.name,
    required this.description,
    required this.maxLevel,
    required this.currentLevel,
    required this.costs,
  });

  int get nextUpgradeCost => currentLevel < maxLevel ? costs[currentLevel] : -1;
  bool get isMaxLevel => currentLevel >= maxLevel;
}

class GameState extends ChangeNotifier {
  // Currencies
  int _restPoints = 100;
  int get restPoints => _restPoints;

  // Inventory & Limits
  int _maxInventory = 20;
  int get maxInventory => _maxInventory;

  final Map<String, int> _inventory = {
    'citrus': 3,
    'berry': 2,
    'lavender': 3,
    'mint': 2,
    'honey': 0,
    'soap': 0,
  };
  Map<String, int> get inventory => _inventory;

  int get totalInventoryCount => _inventory.values.fold(0, (sum, val) => sum + val);

  // Pools
  final List<BathPool> _pools = [];
  List<BathPool> get pools => _pools;

  int _unlockedPools = 1;
  int get unlockedPools => _unlockedPools;

  // Guest Queue
  final List<Guest> _guestQueue = [];
  List<Guest> get guestQueue => _guestQueue;
  final int maxQueueSize = 5;

  // Upgrades
  final Map<String, UpgradeItem> _upgrades = {};
  Map<String, UpgradeItem> get upgrades => _upgrades;

  // Giant Sleeping Dragon
  double _dragonSleepDepth = 1.0; // 1.0 = fully asleep, 0.0 = fully awake
  double get dragonSleepDepth => _dragonSleepDepth;
  bool get isDragonAwake => _dragonSleepDepth <= 0.0;

  // Passive Gathering Helpers
  int _passiveGatherersCount = 0;
  int get passiveGatherersCount => _passiveGatherersCount;

  Timer? _gameTimer;
  Timer? _spawnTimer;
  Timer? _passiveGatherTimer;

  // Constructor
  GameState() {
    _initPools();
    _initUpgrades();
    _startTimers();
    _spawnInitialGuests();
  }

  void _initPools() {
    _pools.add(BathPool(id: 1, name: '편안한 나무탕 (Wooden Tub)', totalSlots: 2));
    _pools.add(BathPool(id: 2, name: '은은한 바위탕 (Stone Pool)', totalSlots: 3));
    _pools.add(BathPool(id: 3, name: '화려한 황금탕 (Imperial Bath)', totalSlots: 4));
  }

  void _initUpgrades() {
    _upgrades['basket'] = UpgradeItem(
      id: 'basket',
      name: '바구니 크기 확장 (Expand Basket)',
      description: '채집 가방의 한계를 넓혀 더 많은 재료를 보관합니다.',
      maxLevel: 5,
      currentLevel: 1,
      costs: [50, 150, 300, 600, 1200],
    );

    _upgrades['gatherer'] = UpgradeItem(
      id: 'gatherer',
      name: '숲속 도우미 영입 (Forest Helper)',
      description: '다람쥐와 새들이 5초마다 무작위 재료를 자동으로 채집합니다.',
      maxLevel: 5,
      currentLevel: 0,
      costs: [100, 250, 500, 1000, 2000],
    );

    _upgrades['soak_speed'] = UpgradeItem(
      id: 'soak_speed',
      name: '온천 온수 조절기 (Thermostat)',
      description: '온천의 온도를 최적화하여 손님들의 피로 회복 속도를 20% 단축시킵니다.',
      maxLevel: 3,
      currentLevel: 0,
      costs: [200, 400, 800],
    );

    _upgrades['pool2'] = UpgradeItem(
      id: 'pool2',
      name: '은은한 바위탕 오픈 (Unlock Stone Pool)',
      description: '더 넓고 고급스러운 두 번째 온천탕을 오픈합니다.',
      maxLevel: 1,
      currentLevel: 0,
      costs: [150],
    );

    _upgrades['pool3'] = UpgradeItem(
      id: 'pool3',
      name: '화려한 황금탕 오픈 (Unlock Imperial Bath)',
      description: '최고의 시너지를 낼 수 있는 네 칸짜리 세 번째 온천탕을 오픈합니다.',
      maxLevel: 1,
      currentLevel: 0,
      costs: [500],
    );
  }

  void _startTimers() {
    // Main Game Timer (runs every second for soaking state)
    _gameTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      _processSoaking();
    });

    // Guest Spawning Timer (every 8-12 seconds)
    _spawnTimer = Timer.periodic(const Duration(seconds: 10), (timer) {
      if (_guestQueue.length < maxQueueSize) {
        _guestQueue.add(Guest.generateRandom());
        notifyListeners();
      }
    });

    // Passive Gathering Timer (every 5 seconds)
    _passiveGatherTimer = Timer.periodic(const Duration(seconds: 5), (timer) {
      if (_passiveGatherersCount > 0) {
        _performPassiveGathering();
      }
    });
  }

  void _spawnInitialGuests() {
    _guestQueue.add(Guest.generateRandom());
    _guestQueue.add(Guest.generateRandom());
    _guestQueue.add(Guest.generateRandom());
  }

  // Active Gathering
  bool addIngredient(String name, {int count = 1}) {
    if (totalInventoryCount + count > _maxInventory) {
      return false; // Inventory full
    }
    _inventory[name] = (_inventory[name] ?? 0) + count;
    notifyListeners();
    return true;
  }

  // Passive Gathering logic
  void _performPassiveGathering() {
    final random = Random();
    final list = ['citrus', 'berry', 'lavender', 'mint', 'honey', 'soap'];
    // High-tier ingredients have lower chance
    final weights = [0.25, 0.25, 0.22, 0.20, 0.05, 0.03];
    
    for (int i = 0; i < _passiveGatherersCount; i++) {
      // Pick random ingredient based on weights
      double r = random.nextDouble();
      double cumulative = 0.0;
      String selected = 'citrus';
      for (int w = 0; w < list.length; w++) {
        cumulative += weights[w];
        if (r <= cumulative) {
          selected = list[w];
          break;
        }
      }
      addIngredient(selected, count: 1);
    }
  }

  // Place Guest to Bath Pool
  bool placeGuest(Guest guest, int poolId, int slotIdx) {
    if (poolId < 1 || poolId > _pools.length) return false;
    final pool = _pools[poolId - 1];

    // Check if pool is unlocked
    if (poolId == 2 && _unlockedPools < 2) return false;
    if (poolId == 3 && _unlockedPools < 3) return false;

    // Check if slot is empty and pool is not currently soaking
    if (pool.isSoaking) return false;
    if (pool.slots[slotIdx] != null) return false;

    // Remove from queue
    _guestQueue.remove(guest);
    pool.slots[slotIdx] = guest;
    
    notifyListeners();
    return true;
  }

  // Remove Guest from Pool back to Queue (or kick out) before soaking
  void removeGuestFromPool(int poolId, int slotIdx) {
    final pool = _pools[poolId - 1];
    if (pool.isSoaking) return;
    
    final guest = pool.slots[slotIdx];
    if (guest != null) {
      pool.slots[slotIdx] = null;
      if (_guestQueue.length < maxQueueSize) {
        _guestQueue.add(guest);
      }
      notifyListeners();
    }
  }

  // Check active synergies in a pool
  Map<String, dynamic> checkSynergies(BathPool pool) {
    List<String> types = [];
    for (var slot in pool.slots) {
      if (slot != null) {
        types.add(slot.type);
      }
    }

    double multiplier = 1.0;
    List<String> activeSynergies = [];

    // Monkey & Elephant synergy (+50%)
    if (types.contains('monkey') && types.contains('elephant')) {
      multiplier += 0.5;
      activeSynergies.add('정글 친구들 (Jungle Buddies): +50% RP');
    }

    // Capybara & Duck synergy (+30%)
    if (types.contains('capybara') && types.contains('duck')) {
      multiplier += 0.3;
      activeSynergies.add('느긋한 단짝 (Chill Masters): +30% RP');
    }

    // Bear & Frog (or Bear & Elephant) synergy
    if (types.contains('bear') && types.contains('elephant')) {
      multiplier += 0.4;
      activeSynergies.add('숲속의 거인들 (Forest Giants): +40% RP');
    }

    // Two or more monkeys
    int monkeyCount = types.where((t) => t == 'monkey').length;
    if (monkeyCount >= 2) {
      multiplier += 0.2 * (monkeyCount - 1);
      activeSynergies.add('수다쟁이 원숭이들 (Gossip Tub): +${(20 * (monkeyCount - 1))}% RP');
    }

    // Two or more capybaras
    int capybaraCount = types.where((t) => t == 'capybara').length;
    if (capybaraCount >= 2) {
      multiplier += 0.25 * (capybaraCount - 1);
      activeSynergies.add('카피바라 떼 (Capy Gathering): +${(25 * (capybaraCount - 1))}% RP');
    }

    return {
      'multiplier': multiplier,
      'synergies': activeSynergies,
    };
  }

  // Get combined requested ingredients for a pool
  Map<String, int> getRequiredIngredients(BathPool pool) {
    Map<String, int> reqs = {};
    for (var guest in pool.slots) {
      if (guest != null) {
        for (var ing in guest.requestedIngredients) {
          reqs[ing] = (reqs[ing] ?? 0) + 1;
        }
      }
    }
    return reqs;
  }

  // Add ingredient to a pool's bath brew
  bool addIngredientToPool(int poolId, String ingredient) {
    final pool = _pools[poolId - 1];
    if (pool.isSoaking || pool.pointsReadyToCollect) return false;
    if (!pool.hasGuests) return false;

    // Check if user has the ingredient
    if ((_inventory[ingredient] ?? 0) <= 0) return false;

    // Add to pool and deduct from inventory
    _inventory[ingredient] = _inventory[ingredient]! - 1;
    pool.addedIngredients[ingredient] = (pool.addedIngredients[ingredient] ?? 0) + 1;
    
    notifyListeners();
    return true;
  }

  // Check if the pool has all requested ingredients to start soaking
  bool canStartSoaking(BathPool pool) {
    if (pool.isSoaking || pool.pointsReadyToCollect) return false;
    if (!pool.hasGuests) return false;

    final reqs = getRequiredIngredients(pool);
    for (var entry in reqs.entries) {
      final added = pool.addedIngredients[entry.key] ?? 0;
      if (added < entry.value) {
        return false;
      }
    }
    return true;
  }

  // Trigger Soaking
  bool startSoaking(int poolId) {
    final pool = _pools[poolId - 1];
    if (!canStartSoaking(pool)) return false;

    pool.isSoaking = true;
    
    // Calculate soaking duration (with upgrades)
    int duration = 15; // default 15s
    final soakUpgradeLevel = _upgrades['soak_speed']?.currentLevel ?? 0;
    if (soakUpgradeLevel == 1) duration = 12;
    if (soakUpgradeLevel == 2) duration = 9;
    if (soakUpgradeLevel == 3) duration = 7;
    
    pool.totalSoakDuration = duration;
    pool.soakTimeLeft = duration;

    // Calculate base RP reward
    // Base: sum of ingredients used + guest bonuses
    double points = 0.0;
    final ingredientPoints = {
      'citrus': 10.0,
      'berry': 15.0,
      'lavender': 12.0,
      'mint': 15.0,
      'honey': 35.0,
      'soap': 50.0,
    };

    pool.addedIngredients.forEach((ing, qty) {
      points += (ingredientPoints[ing] ?? 10.0) * qty;
    });

    // Add guest count bonus
    points += pool.guestCount * 15;

    // Apply synergies
    final syn = checkSynergies(pool);
    double mult = syn['multiplier'] as double;
    points *= mult;

    // Pool tier multiplier
    if (poolId == 2) points *= 1.2;
    if (poolId == 3) points *= 1.5;

    pool.accumulatedPoints = points;
    notifyListeners();
    return true;
  }

  // Process soaking countdowns
  void _processSoaking() {
    bool updated = false;
    for (var pool in _pools) {
      if (pool.isSoaking && pool.soakTimeLeft > 0) {
        pool.soakTimeLeft--;
        if (pool.soakTimeLeft <= 0) {
          pool.isSoaking = false;
          pool.pointsReadyToCollect = true;
        }
        updated = true;
      }
    }
    if (updated) {
      notifyListeners();
    }
  }

  // Collect Rest Points from finished pool
  void collectPoints(int poolId) {
    final pool = _pools[poolId - 1];
    if (!pool.pointsReadyToCollect) return;

    final earned = pool.accumulatedPoints.round();
    _restPoints += earned;

    // Clear pool
    pool.clear();
    notifyListeners();
  }

  // Purchase / Upgrade
  bool buyUpgrade(String upgradeId) {
    final upgrade = _upgrades[upgradeId];
    if (upgrade == null || upgrade.isMaxLevel) return false;

    final cost = upgrade.nextUpgradeCost;
    if (_restPoints < cost) return false;

    _restPoints -= cost;
    upgrade.currentLevel++;

    // Apply upgrade effects
    if (upgradeId == 'basket') {
      _maxInventory = 20 + (upgrade.currentLevel - 1) * 10;
    } else if (upgradeId == 'gatherer') {
      _passiveGatherersCount = upgrade.currentLevel;
    } else if (upgradeId == 'pool2') {
      _unlockedPools = max(_unlockedPools, 2);
    } else if (upgradeId == 'pool3') {
      _unlockedPools = max(_unlockedPools, 3);
    }

    notifyListeners();
    return true;
  }

  // Feed Dragon & Wake up progress
  bool feedDragon(Map<String, int> items) {
    // Verify user has items
    for (var entry in items.entries) {
      if ((_inventory[entry.key] ?? 0) < entry.value) {
        return false;
      }
    }

    // Deduct items
    for (var entry in items.entries) {
      _inventory[entry.key] = _inventory[entry.key]! - entry.value;
    }

    // Calculate sleep depth reduction
    double reduction = 0.0;
    items.forEach((ing, qty) {
      if (ing == 'honey') reduction += qty * 0.08;
      else if (ing == 'soap') reduction += qty * 0.12;
      else if (ing == 'citrus') reduction += qty * 0.02;
      else if (ing == 'berry') reduction += qty * 0.03;
      else if (ing == 'lavender') reduction += qty * 0.025;
      else if (ing == 'mint') reduction += qty * 0.03;
    });

    _dragonSleepDepth = max(0.0, _dragonSleepDepth - reduction);
    notifyListeners();
    return true;
  }

  // Brew Ultimate Dragon Elixir (Direct Win Option)
  bool brewDragonElixir() {
    const cost = 2000;
    final reqs = {
      'citrus': 10,
      'berry': 10,
      'lavender': 10,
      'mint': 10,
      'honey': 5,
      'soap': 5,
    };

    if (_restPoints < cost) return false;
    for (var entry in reqs.entries) {
      if ((_inventory[entry.key] ?? 0) < entry.value) {
        return false;
      }
    }

    // Deduct points and ingredients
    _restPoints -= cost;
    reqs.forEach((key, val) {
      _inventory[key] = _inventory[key]! - val;
    });

    _dragonSleepDepth = 0.0; // Instantly wakes up the dragon!
    notifyListeners();
    return true;
  }

  // Reset Game
  void resetGame() {
    _restPoints = 100;
    _maxInventory = 20;
    _inventory.clear();
    _inventory.addAll({
      'citrus': 3,
      'berry': 2,
      'lavender': 3,
      'mint': 2,
      'honey': 0,
      'soap': 0,
    });
    _unlockedPools = 1;
    _pools.forEach((p) => p.clear());
    _guestQueue.clear();
    _spawnInitialGuests();
    _dragonSleepDepth = 1.0;
    _passiveGatherersCount = 0;
    _upgrades.forEach((key, upg) {
      upg.currentLevel = (key == 'basket') ? 1 : 0;
    });
    notifyListeners();
  }

  @override
  void dispose() {
    _gameTimer?.cancel();
    _spawnTimer?.cancel();
    _passiveGatherTimer?.cancel();
    super.dispose();
  }
}
