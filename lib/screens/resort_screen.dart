import 'dart:math';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../state/game_state.dart';
import '../widgets/animal_painter.dart';

class ResortScreen extends StatefulWidget {
  const ResortScreen({Key? key}) : super(key: key);

  @override
  State<ResortScreen> createState() => _ResortScreenState();
}

class _ResortScreenState extends State<ResortScreen> with SingleTickerProviderStateMixin {
  Guest? _selectedGuest;
  late AnimationController _steamController;

  final Map<String, Color> _ingColors = {
    'citrus': const Color(0xFFFF9800),
    'berry': const Color(0xFFE91E63),
    'lavender': const Color(0xFF9C27B0),
    'mint': const Color(0xFF4CAF50),
    'honey': const Color(0xFFFFEB3B),
    'soap': const Color(0xFF00BCD4),
  };

  @override
  void initState() {
    super.initState();
    _steamController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat();
  }

  @override
  void dispose() {
    _steamController.dispose();
    super.dispose();
  }

  Widget _buildVerticalGuestQueue(GameState gameState) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                '♨️ 대기 손님\n(Queue)',
                style: TextStyle(
                  fontFamily: 'Outfit',
                  color: Color(0xFFFFCC80),
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
              if (_selectedGuest != null)
                GestureDetector(
                  onTap: () {
                    setState(() {
                      _selectedGuest = null;
                    });
                  },
                  child: Container(
                    padding: const EdgeInsets.all(2),
                    decoration: BoxDecoration(
                      color: Colors.redAccent.withOpacity(0.2),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.clear, size: 12, color: Colors.redAccent),
                  ),
                ),
            ],
          ),
        ),
        const Divider(color: Colors.white10, height: 1),
        Expanded(
          child: gameState.guestQueue.isEmpty
              ? const Center(
                  child: Text(
                    '대기 손님 없음',
                    style: TextStyle(color: Colors.white38, fontSize: 11),
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                  itemCount: gameState.guestQueue.length,
                  itemBuilder: (context, index) {
                    final guest = gameState.guestQueue[index];
                    final isSelected = _selectedGuest?.id == guest.id;

                    return GestureDetector(
                      onTap: () {
                        setState(() {
                          _selectedGuest = guest;
                        });
                      },
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? const Color(0xFFFFB74D).withOpacity(0.15)
                              : Colors.white.withOpacity(0.04),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: isSelected
                                ? const Color(0xFFFFB74D)
                                : Colors.white12,
                            width: isSelected ? 1.5 : 1,
                          ),
                        ),
                        child: Row(
                          children: [
                            SizedBox(
                              width: 28,
                              height: 28,
                              child: AnimalWidget(type: guest.type, size: 28, isIdle: false),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    guest.name.split(' ').first,
                                    style: const TextStyle(
                                      fontFamily: 'Outfit',
                                      color: Colors.white,
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold,
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 2),
                                  Row(
                                    children: guest.requestedIngredients.map((ing) {
                                      return Padding(
                                        padding: const EdgeInsets.symmetric(horizontal: 1),
                                        child: _buildIngredientIcon(ing, size: 10),
                                      );
                                    }).toList(),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildHorizontalPoolsList(GameState gameState) {
    return ListView.builder(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.all(12),
      itemCount: gameState.pools.length,
      itemBuilder: (context, index) {
        final pool = gameState.pools[index];
        final isUnlocked = (index == 0) ||
            (index == 1 && gameState.unlockedPools >= 2) ||
            (index == 2 && gameState.unlockedPools >= 3);

        return Container(
          width: 310,
          margin: const EdgeInsets.only(right: 12),
          child: !isUnlocked
              ? _buildLockedPoolCard(index + 1)
              : _buildPoolCard(gameState, pool),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final gameState = Provider.of<GameState>(context);
    final isLandscape = MediaQuery.of(context).orientation == Orientation.landscape;

    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFF4E342E), // Rich warm dark brown
            Color(0xFF3E2723), // Deep chocolate brown
          ],
        ),
      ),
      child: isLandscape
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Left column: vertical Guest waiting queue
                Container(
                  width: 150,
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.15),
                    border: const Border(
                      right: BorderSide(color: Colors.white12, width: 1),
                    ),
                  ),
                  child: _buildVerticalGuestQueue(gameState),
                ),
                // Right column: Inventory HUD + horizontal Pools list
                Expanded(
                  child: Column(
                    children: [
                      _buildInventoryHUD(gameState),
                      Expanded(
                        child: _buildHorizontalPoolsList(gameState),
                      ),
                    ],
                  ),
                ),
              ],
            )
          : Column(
              children: [
                // 1. TOP BAR: Player Inventory HUD
                _buildInventoryHUD(gameState),

                // 2. MIDDLE BAR: Guest Waiting Queue
                _buildGuestQueueBar(gameState),

                // 3. MAIN AREA: Hot Spring Pools
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: gameState.pools.length,
                    itemBuilder: (context, index) {
                      final pool = gameState.pools[index];
                      final isUnlocked = (index == 0) ||
                          (index == 1 && gameState.unlockedPools >= 2) ||
                          (index == 2 && gameState.unlockedPools >= 3);

                      if (!isUnlocked) {
                        return _buildLockedPoolCard(index + 1);
                      }

                      return _buildPoolCard(gameState, pool);
                    },
                  ),
                ),
              ],
            ),
    );
  }

  Widget _buildInventoryHUD(GameState gameState) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      color: Colors.black.withOpacity(0.3),
      child: Row(
        children: [
          const Text(
            '보관함: ',
            style: TextStyle(
              fontFamily: 'Outfit',
              color: Colors.white70,
              fontWeight: FontWeight.bold,
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: gameState.inventory.entries.map((entry) {
                  final color = _ingColors[entry.key] ?? Colors.white;
                  return Container(
                    margin: const EdgeInsets.only(right: 12),
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: color.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: color.withOpacity(0.4), width: 1.5),
                    ),
                    child: Row(
                      children: [
                        _buildIngredientIcon(entry.key, size: 16),
                        const SizedBox(width: 4),
                        Text(
                          'x${entry.value}',
                          style: const TextStyle(
                            fontFamily: 'Outfit',
                            color: Colors.white,
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGuestQueueBar(GameState gameState) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.2),
        border: const Border(
          bottom: BorderSide(color: Colors.white12, width: 1),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                '♨️ 온천 대기 줄 (Customer Queue)',
                style: TextStyle(
                  fontFamily: 'Outfit',
                  color: Color(0xFFFFCC80),
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                ),
              ),
              if (_selectedGuest != null)
                TextButton.icon(
                  onPressed: () {
                    setState(() {
                      _selectedGuest = null;
                    });
                  },
                  icon: const Icon(Icons.clear, size: 14, color: Colors.redAccent),
                  label: const Text(
                    '선택 해제 (Cancel Selection)',
                    style: TextStyle(color: Colors.redAccent, fontSize: 12),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 95,
            child: gameState.guestQueue.isEmpty
                ? const Center(
                    child: Text(
                      '대기 중인 동물이 없습니다. 잠시 기다려주세요...',
                      style: TextStyle(color: Colors.white38, fontSize: 13),
                    ),
                  )
                : ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: gameState.guestQueue.length,
                    itemBuilder: (context, index) {
                      final guest = gameState.guestQueue[index];
                      final isSelected = _selectedGuest?.id == guest.id;

                      return GestureDetector(
                        onTap: () {
                          setState(() {
                            _selectedGuest = guest;
                          });
                        },
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          margin: const EdgeInsets.only(right: 12),
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                          width: 140,
                          decoration: BoxDecoration(
                            color: isSelected
                                ? const Color(0xFFFFB74D).withOpacity(0.3)
                                : Colors.white.withOpacity(0.08),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: isSelected
                                  ? const Color(0xFFFFB74D)
                                  : Colors.white24,
                              width: isSelected ? 2 : 1,
                            ),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              // Animal Mini Avatar
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  SizedBox(
                                    width: 32,
                                    height: 32,
                                    child: AnimalWidget(type: guest.type, size: 32, isIdle: false),
                                  ),
                                  const SizedBox(width: 4),
                                  Expanded(
                                    child: Text(
                                      guest.name.split(' ').first, // Short name
                                      style: const TextStyle(
                                        fontFamily: 'Outfit',
                                        color: Colors.white,
                                        fontSize: 11,
                                        fontWeight: FontWeight.bold,
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              // Recipe request bubbles
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: guest.requestedIngredients.map((ing) {
                                  return Padding(
                                    padding: const EdgeInsets.symmetric(horizontal: 2),
                                    child: _buildIngredientIcon(ing, size: 14),
                                  );
                                }).toList(),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildLockedPoolCard(int id) {
    final isLandscape = MediaQuery.of(context).orientation == Orientation.landscape;

    return Container(
      margin: isLandscape ? const EdgeInsets.only(bottom: 0) : const EdgeInsets.only(bottom: 16),
      height: 150,
      decoration: BoxDecoration(
        color: Colors.black26,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white10, width: 2),
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.lock, color: Colors.white30, size: 40),
            const SizedBox(height: 8),
            Text(
              '온천탕 $id (Locked)',
              style: const TextStyle(
                fontFamily: 'Outfit',
                color: Colors.white30,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              '상점(Shop)에서 온천탕을 잠금 해제하세요!',
              style: TextStyle(
                fontFamily: 'Outfit',
                color: Colors.white24,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPoolCard(GameState gameState, BathPool pool) {
    final synergies = gameState.checkSynergies(pool);
    final List<String> synList = List<String>.from(synergies['synergies']);
    final double mult = synergies['multiplier'];
    final isLandscape = MediaQuery.of(context).orientation == Orientation.landscape;

    final reqs = gameState.getRequiredIngredients(pool);

    return Container(
      margin: isLandscape ? const EdgeInsets.only(bottom: 0) : const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: const Color(0xFF5D4037).withOpacity(0.7),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: pool.isSoaking
              ? const Color(0xFF4FC3F7)
              : (pool.pointsReadyToCollect ? const Color(0xFFFFD54F) : Colors.white24),
          width: 2,
        ),
        boxShadow: [
          if (pool.isSoaking)
            BoxShadow(
              color: const Color(0xFF0288D1).withOpacity(0.3),
              blurRadius: 10,
              spreadRadius: 2,
            )
          else if (pool.pointsReadyToCollect)
            BoxShadow(
              color: const Color(0xFFFBC02D).withOpacity(0.3),
              blurRadius: 10,
              spreadRadius: 2,
            ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: Stack(
          children: [
            // Water Steam Particle Animation
            if (pool.isSoaking)
              Positioned.fill(
                child: AnimatedBuilder(
                  animation: _steamController,
                  builder: (context, child) {
                    return CustomPaint(
                      painter: _SteamPainter(animationValue: _steamController.value),
                    );
                  },
                ),
              ),

            Padding(
              padding: const EdgeInsets.all(12),
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Pool Header
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.hot_tub, color: Color(0xFFFFCC80), size: 20),
                            const SizedBox(width: 8),
                            Text(
                              pool.name,
                              style: const TextStyle(
                                fontFamily: 'Outfit',
                                color: Colors.white,
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        // Synergy Badge
                        if (mult > 1.0)
                          Tooltip(
                            message: synList.join('\n'),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: Colors.purple.shade900,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: Colors.purpleAccent, width: 1.5),
                              ),
                              child: Text(
                                '시너지 활성화: x${mult.toStringAsFixed(1)} 🌟',
                                style: const TextStyle(
                                  fontFamily: 'Outfit',
                                  color: Colors.white,
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),

                    const SizedBox(height: 10),

                    // Guest Slots Grid/Row
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: List.generate(pool.totalSlots, (slotIdx) {
                        final guest = pool.slots[slotIdx];

                        if (guest == null) {
                          return _buildEmptySlot(gameState, pool, slotIdx);
                        }

                        return _buildFilledSlot(gameState, pool, guest, slotIdx);
                      }),
                    ),

                    const SizedBox(height: 12),

                    // Ingredients & Soaking Action Panel
                    if (pool.hasGuests) ...[
                      const Divider(color: Colors.white10),
                      const SizedBox(height: 6),
                      _buildBrewingPanel(gameState, pool, reqs),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptySlot(GameState gameState, BathPool pool, int slotIdx) {
    final hasSelection = _selectedGuest != null;
    return GestureDetector(
      onTap: () {
        if (hasSelection) {
          final placed = gameState.placeGuest(_selectedGuest!, pool.id, slotIdx);
          if (placed) {
            setState(() {
              _selectedGuest = null;
            });
          }
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('상단의 대기 줄에서 손님을 먼저 선택한 후 슬롯에 배치해 주세요!'),
              duration: Duration(seconds: 2),
            ),
          );
        }
      },
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: Container(
          width: 75,
          height: 75,
          decoration: BoxDecoration(
            color: Colors.black12,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: hasSelection ? const Color(0xFFFFB74D) : Colors.white10,
              width: 1.5,
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.add_circle_outline,
                color: hasSelection ? const Color(0xFFFFB74D) : Colors.white30,
                size: 24,
              ),
              const SizedBox(height: 4),
              Text(
                '손님 배치',
                style: TextStyle(
                  fontFamily: 'Outfit',
                  color: hasSelection ? const Color(0xFFFFB74D) : Colors.white30,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFilledSlot(GameState gameState, BathPool pool, Guest guest, int slotIdx) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          width: 75,
          height: 75,
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.05),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.white24, width: 1),
          ),
          child: Center(
            child: AnimalWidget(
              type: guest.type,
              size: 55,
              isSoaking: pool.isSoaking,
              isIdle: !pool.isSoaking,
            ),
          ),
        ),

        // Recipe Bubbles on top-right of guest
        if (!pool.isSoaking && !pool.pointsReadyToCollect)
          Positioned(
            top: -6,
            right: -6,
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: const BoxDecoration(
                color: Colors.black87,
                shape: BoxShape.circle,
              ),
              child: Row(
                children: guest.requestedIngredients.map((ing) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 1),
                    child: _buildIngredientIcon(ing, size: 10),
                  );
                }).toList(),
              ),
            ),
          ),

        // Remove Guest Button (only if not soaking)
        if (!pool.isSoaking && !pool.pointsReadyToCollect)
          Positioned(
            bottom: -6,
            left: -6,
            child: GestureDetector(
              onTap: () {
                gameState.removeGuestFromPool(pool.id, slotIdx);
              },
              child: Container(
                decoration: const BoxDecoration(
                  color: Colors.redAccent,
                  shape: BoxShape.circle,
                ),
                padding: const EdgeInsets.all(3),
                child: const Icon(Icons.close, color: Colors.white, size: 10),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildBrewingPanel(GameState gameState, BathPool pool, Map<String, int> reqs) {
    if (pool.pointsReadyToCollect) {
      // Show Collect points UI
      return Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              const Icon(Icons.check_circle, color: Color(0xFFFFD54F), size: 24),
              const SizedBox(width: 8),
              Text(
                '피로 회복 완료! +${pool.accumulatedPoints.round()} RP',
                style: const TextStyle(
                  fontFamily: 'Outfit',
                  color: Color(0xFFFFD54F),
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                ),
              ),
            ],
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFFFD54F),
              foregroundColor: Colors.black87,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            ),
            onPressed: () {
              gameState.collectPoints(pool.id);
            },
            child: const Text(
              '포인트 수령 (Collect)',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        ],
      );
    }

    if (pool.isSoaking) {
      // Show Countdown timer
      final progress = 1.0 - (pool.soakTimeLeft / pool.totalSoakDuration);
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '🛀 손님들이 편안하게 온천욕 중... (${pool.soakTimeLeft}초 남음)',
                style: const TextStyle(
                  fontFamily: 'Outfit',
                  color: Colors.white70,
                  fontSize: 13,
                ),
              ),
              Text(
                '+${pool.accumulatedPoints.round()} RP 예정',
                style: const TextStyle(
                  fontFamily: 'Outfit',
                  color: Colors.lightGreenAccent,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: progress.clamp(0.0, 1.0),
              minHeight: 10,
              backgroundColor: Colors.white12,
              valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF4FC3F7)),
            ),
          ),
        ],
      );
    }

    // Otherwise, show Brewing progress and controls
    final canSoak = gameState.canStartSoaking(pool);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Ingredient list
        const Text(
          '필요한 온천 재료 (Required Ingredients):',
          style: TextStyle(
            fontFamily: 'Outfit',
            color: Colors.white70,
            fontSize: 12,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 6),
        Row(
          children: reqs.entries.map((entry) {
            final ing = entry.key;
            final reqQty = entry.value;
            final addedQty = pool.addedIngredients[ing] ?? 0;
            final isMet = addedQty >= reqQty;

            return Container(
              margin: const EdgeInsets.only(right: 12),
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: isMet ? Colors.green.withOpacity(0.2) : Colors.black26,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: isMet ? Colors.green : Colors.white24,
                  width: 1,
                ),
              ),
              child: Row(
                children: [
                  _buildIngredientIcon(ing, size: 14),
                  const SizedBox(width: 4),
                  Text(
                    '$addedQty / $reqQty',
                    style: TextStyle(
                      fontFamily: 'Outfit',
                      color: isMet ? Colors.greenAccent : Colors.white70,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(width: 6),
                  // Button to add this specific ingredient from inventory
                  if (!isMet)
                    GestureDetector(
                      onTap: () {
                        final added = gameState.addIngredientToPool(pool.id, ing);
                        if (!added && (gameState.inventory[ing] ?? 0) == 0) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('재료가 부족합니다! 숲속에서 더 채집하세요.'),
                              duration: const Duration(seconds: 1),
                            ),
                          );
                        }
                      },
                      child: Container(
                        padding: const EdgeInsets.all(2),
                        decoration: const BoxDecoration(
                          color: Colors.amber,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.add, color: Colors.black87, size: 12),
                      ),
                    ),
                ],
              ),
            );
          }).toList(),
        ),

        const SizedBox(height: 16),

        // Brew trigger button
        SizedBox(
          width: double.infinity,
          height: 40,
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: canSoak ? const Color(0xFF4FC3F7) : Colors.white10,
              foregroundColor: canSoak ? Colors.black87 : Colors.white30,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            onPressed: canSoak
                ? () {
                    gameState.startSoaking(pool.id);
                  }
                : null,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.play_arrow, size: 18),
                const SizedBox(width: 8),
                Text(
                  canSoak ? '온천 가동 시작! (Start Soak)' : '재료를 모두 넣어주세요 (Need Ingredients)',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildIngredientIcon(String ing, {double size = 16}) {
    switch (ing) {
      case 'citrus':
        return Icon(Icons.circle, color: const Color(0xFFFF9800), size: size);
      case 'berry':
        return Icon(Icons.favorite, color: const Color(0xFFE91E63), size: size);
      case 'lavender':
        return Icon(Icons.spa, color: const Color(0xFF9C27B0), size: size);
      case 'mint':
        return Icon(Icons.eco, color: const Color(0xFF4CAF50), size: size);
      case 'honey':
        return Icon(Icons.hive, color: const Color(0xFFFFEB3B), size: size);
      case 'soap':
        return Icon(Icons.wb_cloudy, color: const Color(0xFF00BCD4), size: size);
      default:
        return Icon(Icons.help, color: Colors.white, size: size);
    }
  }
}

// Steam particles painter for soaking pools
class _SteamPainter extends CustomPainter {
  final double animationValue;
  final List<Offset> points = [];

  _SteamPainter({required this.animationValue}) {
    // Generate steam coordinates based on sine waves and animation value
    final Random random = Random(42);
    for (int i = 0; i < 15; i++) {
      final double rx = random.nextDouble();
      final double ryBase = random.nextDouble();
      
      // Animate y going upwards
      double ry = ryBase - (animationValue * 0.8);
      if (ry < 0.0) ry += 1.0;

      // Add horizontal sway
      final double sx = rx + sin(animationValue * pi * 2 + ryBase * 10) * 0.05;
      points.add(Offset(sx, ry));
    }
  }

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withOpacity(0.08)
      ..style = PaintingStyle.fill;

    for (var pt in points) {
      final double px = pt.dx * size.width;
      final double py = pt.dy * size.height;
      final double radius = 10.0 + sin(pt.dy * pi) * 6.0;

      canvas.drawCircle(Offset(px, py), radius, paint);
      // Extra outline
      final borderPaint = Paint()
        ..color = Colors.white.withOpacity(0.04)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0;
      canvas.drawCircle(Offset(px, py), radius + 2, borderPaint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
