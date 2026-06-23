import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../state/game_state.dart';

class ShopScreen extends StatelessWidget {
  const ShopScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final gameState = Provider.of<GameState>(context);
    final allUpgrades = gameState.upgrades.values.toList();
    final isLandscape = MediaQuery.of(context).orientation == Orientation.landscape;

    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFF3E2723), // Very warm dark brown
            Color(0xFF271A15), // Deep dark earth tone
          ],
        ),
      ),
      child: isLandscape
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Left Panel: Title & Point summary
                Container(
                  width: 180,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.15),
                    border: const Border(
                      right: BorderSide(color: Colors.white12, width: 1),
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text(
                        '숲속 온천 상점',
                        style: TextStyle(
                          fontFamily: 'Outfit',
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'Forest Spring Shop',
                        style: TextStyle(
                          fontFamily: 'Outfit',
                          color: Colors.white38,
                          fontSize: 10,
                        ),
                      ),
                      const SizedBox(height: 20),
                      const Icon(Icons.star, color: Color(0xFFFFD54F), size: 36),
                      const SizedBox(height: 6),
                      Text(
                        '${gameState.restPoints} RP',
                        style: const TextStyle(
                          fontFamily: 'Outfit',
                          color: Color(0xFFFFD54F),
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        '온천 손님들의 피로 회복 포인트로 다양한 시설을 업그레이드하세요!',
                        style: TextStyle(
                          fontFamily: 'Outfit',
                          color: Colors.white30,
                          fontSize: 10,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
                // Right Panel: 2-column Grid of Upgrades
                Expanded(
                  child: GridView.builder(
                    padding: const EdgeInsets.all(16),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      childAspectRatio: 2.3,
                    ),
                    itemCount: allUpgrades.length,
                    itemBuilder: (context, index) {
                      final upgrade = allUpgrades[index];
                      return _buildUpgradeCard(context, gameState, upgrade);
                    },
                  ),
                ),
              ],
            )
          : Column(
              children: [
                // 1. Point summary banner
                Container(
                  padding: const EdgeInsets.all(24),
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.3),
                    border: const Border(bottom: BorderSide(color: Colors.white10, width: 1.5)),
                  ),
                  child: Column(
                    children: [
                      const Text(
                        '숲속 온천 상점 (Forest Spring Shop)',
                        style: TextStyle(
                          fontFamily: 'Outfit',
                          color: Colors.white70,
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.star, color: Color(0xFFFFD54F), size: 28),
                          const SizedBox(width: 8),
                          Text(
                            '${gameState.restPoints} RP',
                            style: const TextStyle(
                              fontFamily: 'Outfit',
                              color: Color(0xFFFFD54F),
                              fontSize: 32,
                              fontWeight: FontWeight.bold,
                              shadows: [
                                Shadow(
                                  color: Colors.black45,
                                  blurRadius: 8,
                                  offset: Offset(2, 2),
                                )
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        '동물 손님들을 만족시키고 모은 휴식 포인트로 시설을 강화하세요!',
                        style: TextStyle(
                          fontFamily: 'Outfit',
                          color: Colors.white38,
                          fontSize: 12,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
                // 2. Upgrades list
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: allUpgrades.length,
                    itemBuilder: (context, index) {
                      final upgrade = allUpgrades[index];
                      return _buildUpgradeCard(context, gameState, upgrade);
                    },
                  ),
                ),
              ],
            ),
    );
  }

  Widget _buildUpgradeCard(BuildContext context, GameState gameState, UpgradeItem upgrade) {
    final bool isMax = upgrade.isMaxLevel;
    final int cost = upgrade.nextUpgradeCost;
    final bool canAfford = gameState.restPoints >= cost;

    // Map icons and specific benefits
    IconData icon = Icons.extension;
    Color iconColor = Colors.amber;
    String statsText = '';

    switch (upgrade.id) {
      case 'basket':
        icon = Icons.shopping_bag;
        iconColor = Colors.brown.shade300;
        statsText = '현재 한도: ${gameState.maxInventory}칸 -> 다음: ${gameState.maxInventory + 10}칸';
        break;
      case 'gatherer':
        icon = Icons.pets;
        iconColor = Colors.greenAccent;
        statsText = '현재 도우미: ${upgrade.currentLevel}마리 -> 다음: ${upgrade.currentLevel + 1}마리';
        break;
      case 'soak_speed':
        icon = Icons.speed;
        iconColor = Colors.lightBlueAccent;
        final currentSpeedBonus = upgrade.currentLevel * 20;
        final nextSpeedBonus = (upgrade.currentLevel + 1) * 20;
        statsText = '시간 단축: $currentSpeedBonus% -> 다음: $nextSpeedBonus%';
        break;
      case 'pool2':
        icon = Icons.hot_tub;
        iconColor = Colors.orangeAccent;
        statsText = upgrade.currentLevel > 0 ? '바위탕 이용 가능' : '새로운 온천탕 오픈 (3인용)';
        break;
      case 'pool3':
        icon = Icons.grid_view;
        iconColor = Colors.purpleAccent;
        statsText = upgrade.currentLevel > 0 ? '황금탕 이용 가능' : '새로운 온천탕 오픈 (4인용)';
        break;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.06),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isMax
              ? Colors.green.withOpacity(0.3)
              : (canAfford ? Colors.amber.withOpacity(0.3) : Colors.white10),
          width: 1.5,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            // Left: Icon Circle
            Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                color: iconColor.withOpacity(0.12),
                shape: BoxShape.circle,
                border: Border.all(color: iconColor.withOpacity(0.4), width: 1.5),
              ),
              child: Icon(icon, color: iconColor, size: 24),
            ),
            const SizedBox(width: 16),

            // Middle: Description & level
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        upgrade.name,
                        style: const TextStyle(
                          fontFamily: 'Outfit',
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                      ),
                      const SizedBox(width: 8),
                      // Level Indicator
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: isMax ? Colors.green.withOpacity(0.25) : Colors.white10,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          isMax ? 'MAX' : 'Lv.${upgrade.currentLevel}',
                          style: TextStyle(
                            fontFamily: 'Outfit',
                            color: isMax ? Colors.greenAccent : Colors.white70,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    upgrade.description,
                    style: const TextStyle(
                      fontFamily: 'Outfit',
                      color: Colors.white54,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    statsText,
                    style: TextStyle(
                      fontFamily: 'Outfit',
                      color: isMax ? Colors.greenAccent : const Color(0xFFFFCC80),
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),

            // Right: Action button
            if (isMax)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.green.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.green, width: 1),
                ),
                child: const Text(
                  '완료 (Maxed)',
                  style: TextStyle(
                    fontFamily: 'Outfit',
                    color: Colors.greenAccent,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              )
            else
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: canAfford ? Colors.amber : Colors.white10,
                  foregroundColor: canAfford ? Colors.black87 : Colors.white24,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                ),
                onPressed: canAfford
                    ? () {
                        final success = gameState.buyUpgrade(upgrade.id);
                        if (success) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('${upgrade.name} 업그레이드 완료!'),
                              backgroundColor: Colors.green.shade800,
                              duration: const Duration(seconds: 1),
                            ),
                          );
                        }
                      }
                    : null,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.star, size: 14),
                    const SizedBox(width: 4),
                    Text(
                      '$cost RP',
                      style: const TextStyle(
                        fontFamily: 'Outfit',
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
