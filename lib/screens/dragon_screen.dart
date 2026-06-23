import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../state/game_state.dart';
import '../widgets/animal_painter.dart';

class DragonScreen extends StatefulWidget {
  const DragonScreen({Key? key}) : super(key: key);

  @override
  State<DragonScreen> createState() => _DragonScreenState();
}

class _DragonScreenState extends State<DragonScreen> {
  final Map<String, int> _feedSelections = {
    'citrus': 0,
    'berry': 0,
    'lavender': 0,
    'mint': 0,
    'honey': 0,
    'soap': 0,
  };

  final Map<String, Color> _ingColors = {
    'citrus': const Color(0xFFFF9800),
    'berry': const Color(0xFFE91E63),
    'lavender': const Color(0xFF9C27B0),
    'mint': const Color(0xFF4CAF50),
    'honey': const Color(0xFFFFEB3B),
    'soap': const Color(0xFF00BCD4),
  };

  void _incrementFeed(String ing, int maxAvailable) {
    if ((_feedSelections[ing] ?? 0) < maxAvailable) {
      setState(() {
        _feedSelections[ing] = (_feedSelections[ing] ?? 0) + 1;
      });
    }
  }

  void _decrementFeed(String ing) {
    if ((_feedSelections[ing] ?? 0) > 0) {
      setState(() {
        _feedSelections[ing] = (_feedSelections[ing] ?? 0) - 1;
      });
    }
  }

  void _feedDragon(GameState gameState) {
    // Check if any feed items selected
    final totalFeed = _feedSelections.values.fold(0, (sum, val) => sum + val);
    if (totalFeed == 0) return;

    final success = gameState.feedDragon(Map<String, int>.from(_feedSelections));
    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('용에게 온천 재료를 우려주었습니다! 수면 깊이가 줄어듭니다.'),
          backgroundColor: Colors.teal.shade800,
        ),
      );
      // Reset selections
      setState(() {
        _feedSelections.updateAll((key, value) => 0);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final gameState = Provider.of<GameState>(context);
    final isAwake = gameState.isDragonAwake;
    final isLandscape = MediaQuery.of(context).orientation == Orientation.landscape;

    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFF004D40), // Deep teal cave background
            Color(0xFF002520), // Darker teal
          ],
        ),
      ),
      child: isAwake
          ? _buildVictoryScreen(gameState)
          : isLandscape
              ? Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Left Column: Dragon Card (Fixed width or 40% of screen)
                    Expanded(
                      flex: 4,
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.all(12),
                        child: _buildDragonCard(gameState),
                      ),
                    ),
                    // Right Column: Elixir + Feeding Panels
                    Expanded(
                      flex: 6,
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          children: [
                            _buildElixirPanel(gameState),
                            const SizedBox(height: 12),
                            _buildFeedingPanel(gameState),
                          ],
                        ),
                      ),
                    ),
                  ],
                )
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      const SizedBox(height: 10),
                      // Snoring dragon card
                      _buildDragonCard(gameState),

                      const SizedBox(height: 20),

                      // Elixir section
                      _buildElixirPanel(gameState),

                      const SizedBox(height: 20),

                      // Feeding section
                      _buildFeedingPanel(gameState),
                    ],
                  ),
                ),
    );
  }

  Widget _buildDragonCard(GameState gameState) {
    final pct = (gameState.dragonSleepDepth * 100).round();
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.3),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFF80CBC4).withOpacity(0.2)),
      ),
      child: Column(
        children: [
          const Text(
            '🐉 전설의 거대 용 (The Sleeping Giant Dragon)',
            style: TextStyle(
              fontFamily: 'Outfit',
              color: Color(0xFF80CBC4),
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            '숲속 온천 꼭대기 동굴에서 잠든 거대 용입니다.\n온천의 뜨거운 김과 향긋한 재료 향으로 잠을 깨워주세요!',
            style: TextStyle(
              fontFamily: 'Outfit',
              color: Colors.white54,
              fontSize: 12,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),

          // Animated Dragon Widget
          DragonWidget(sleepDepth: gameState.dragonSleepDepth, size: 180),

          const SizedBox(height: 24),

          // Sleep depth progress
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                '💤 수면 깊이 (Sleep Depth)',
                style: TextStyle(
                  fontFamily: 'Outfit',
                  color: Colors.white70,
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                '$pct%',
                style: const TextStyle(
                  fontFamily: 'Outfit',
                  color: Color(0xFFFFD54F),
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: gameState.dragonSleepDepth,
              minHeight: 12,
              backgroundColor: Colors.white10,
              valueColor: AlwaysStoppedAnimation<Color>(
                pct > 50 ? const Color(0xFF4FC3F7) : const Color(0xFFFF8A65),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildElixirPanel(GameState gameState) {
    // Requirements for final elixir
    final reqs = {
      'citrus': 10,
      'berry': 10,
      'lavender': 10,
      'mint': 10,
      'honey': 5,
      'soap': 5,
    };

    // Check if player has everything
    bool hasAllReqs = gameState.restPoints >= 2000;
    if (hasAllReqs) {
      for (var entry in reqs.entries) {
        if ((gameState.inventory[entry.key] ?? 0) < entry.value) {
          hasAllReqs = false;
          break;
        }
      }
    }

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF00796B).withOpacity(0.3),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: hasAllReqs ? Colors.amber : const Color(0xFF80CBC4).withOpacity(0.2),
          width: 1.5,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.auto_awesome, color: Colors.amber, size: 22),
              const SizedBox(width: 8),
              const Text(
                '황금 용의 온천 비약 (Golden Dragon Elixir)',
                style: TextStyle(
                  fontFamily: 'Outfit',
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          const Text(
            '용을 즉시 깨우기 위한 최고의 비약을 조제합니다. 게임에서 최종 승리하게 됩니다!',
            style: TextStyle(color: Colors.white54, fontSize: 11),
          ),
          const Divider(color: Colors.white12, height: 20),

          // Req grid
          GridView.count(
            crossAxisCount: 3,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            childAspectRatio: 2.2,
            mainAxisSpacing: 8,
            crossAxisSpacing: 8,
            children: [
              // Point Cost
              _buildReqItem('Rest Points', '2000 RP', gameState.restPoints >= 2000, Colors.amber),
              ...reqs.entries.map((entry) {
                final qty = gameState.inventory[entry.key] ?? 0;
                final met = qty >= entry.value;
                final color = _ingColors[entry.key] ?? Colors.white;
                return _buildReqItem(entry.key, '${qty}/${entry.value}', met, color);
              }).toList(),
            ],
          ),

          const SizedBox(height: 16),

          SizedBox(
            width: double.infinity,
            height: 44,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: hasAllReqs ? Colors.amber : Colors.white10,
                foregroundColor: hasAllReqs ? Colors.black87 : Colors.white24,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                elevation: hasAllReqs ? 8 : 0,
              ),
              onPressed: hasAllReqs
                  ? () {
                      gameState.brewDragonElixir();
                    }
                  : null,
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.coffee_maker, size: 20),
                  const SizedBox(width: 8),
                  Text(
                    '황금 비약 조제 및 엔딩 감상 (Brew & Awake)',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReqItem(String label, String value, bool isMet, Color themeColor) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: isMet ? themeColor.withOpacity(0.12) : Colors.black12,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: isMet ? themeColor : Colors.white12,
          width: 1,
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label == 'Rest Points' ? '골드/포인트' : _getKoreanName(label),
            style: const TextStyle(color: Colors.white38, fontSize: 9),
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: TextStyle(
              fontFamily: 'Outfit',
              color: isMet ? Colors.greenAccent : Colors.white70,
              fontWeight: FontWeight.bold,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFeedingPanel(GameState gameState) {
    final totalFeed = _feedSelections.values.fold(0, (sum, val) => sum + val);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.2),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.restaurant, color: Color(0xFF80CBC4), size: 20),
              const SizedBox(width: 8),
              Text(
                '한 입씩 먹여서 서서히 깨우기 (Feed Ingredients)',
                style: TextStyle(
                  fontFamily: 'Outfit',
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          const Text(
            '인벤토리의 재료들을 선택하여 조금씩 먹일 수 있습니다. 벌꿀과 온천비누가 특히 효과적입니다!',
            style: TextStyle(color: Colors.white38, fontSize: 11),
          ),
          const SizedBox(height: 16),

          // List of inventory items with select controls
          ...gameState.inventory.entries.map((entry) {
            final ing = entry.key;
            final qty = entry.value;
            final selected = _feedSelections[ing] ?? 0;
            final color = _ingColors[ing] ?? Colors.white;

            if (qty == 0 && selected == 0) return const SizedBox.shrink();

            return Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.04),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      _buildIngredientIcon(ing, size: 16),
                      const SizedBox(width: 8),
                      Text(
                        _getKoreanName(ing),
                        style: const TextStyle(color: Colors.white, fontSize: 13),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        '(보유: $qty)',
                        style: const TextStyle(color: Colors.white38, fontSize: 11),
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      IconButton(
                        onPressed: selected > 0 ? () => _decrementFeed(ing) : null,
                        icon: const Icon(Icons.remove_circle_outline, size: 20),
                        color: Colors.redAccent,
                        disabledColor: Colors.white10,
                      ),
                      Text(
                        '$selected',
                        style: const TextStyle(
                          fontFamily: 'Outfit',
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      IconButton(
                        onPressed: selected < qty ? () => _incrementFeed(ing, qty) : null,
                        icon: const Icon(Icons.add_circle_outline, size: 20),
                        color: Colors.greenAccent,
                        disabledColor: Colors.white10,
                      ),
                    ],
                  ),
                ],
              ),
            );
          }).toList(),

          const SizedBox(height: 16),

          SizedBox(
            width: double.infinity,
            height: 40,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: totalFeed > 0 ? const Color(0xFF009688) : Colors.white10,
                foregroundColor: totalFeed > 0 ? Colors.white : Colors.white30,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              onPressed: totalFeed > 0
                  ? () {
                      _feedDragon(gameState);
                    }
                  : null,
              child: Text(
                totalFeed > 0 ? '$totalFeed개 재료로 용 깨우기 시도' : '재료를 먼저 선택해 주세요',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVictoryScreen(GameState gameState) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Container(
          constraints: const BoxConstraints(maxWidth: 500),
          padding: const EdgeInsets.all(32),
          decoration: BoxDecoration(
            color: Colors.black.withOpacity(0.5),
            borderRadius: BorderRadius.circular(32),
            border: Border.all(color: Colors.amber, width: 2),
            boxShadow: [
              BoxShadow(
                color: Colors.amber.withOpacity(0.15),
                blurRadius: 30,
                spreadRadius: 10,
              )
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Awake happy dragon
              const Text(
                '🎉 MISSION ACCOMPLISHED! 🎉',
                style: TextStyle(
                  fontFamily: 'Outfit',
                  color: Colors.amber,
                  fontWeight: FontWeight.bold,
                  fontSize: 20,
                  letterSpacing: 2,
                ),
              ),
              const SizedBox(height: 16),
              const DragonWidget(sleepDepth: 0.0, size: 200),
              const SizedBox(height: 20),
              const Text(
                '전설의 거대 용이 깨어났습니다!',
                style: TextStyle(
                  fontFamily: 'Outfit',
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 22,
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                '카피바라 관리자님의 끊임없는 정성과 최고의 온천욕 덕분에, 용이 아주 개운하게 잠에서 깨어났습니다! 숲속의 모든 동물들이 기뻐하며 춤을 춥니다. 숲의 번영이 다시 시작되었습니다!',
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 13,
                  height: 1.5,
                ),
                textAlign: TextAlign.center,
              ),
              const Divider(color: Colors.white24, height: 32),
              const Text(
                '최종 획득 휴식 포인트 (RP)',
                style: TextStyle(color: Colors.white30, fontSize: 12),
              ),
              const SizedBox(height: 6),
              Text(
                '${gameState.restPoints} RP',
                style: const TextStyle(
                  fontFamily: 'Outfit',
                  color: Color(0xFFFFD54F),
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.amber,
                    foregroundColor: Colors.black87,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                  onPressed: () {
                    gameState.resetGame();
                  },
                  child: const Text(
                    '처음부터 다시 시작하기 (Play Again)',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _getKoreanName(String key) {
    switch (key) {
      case 'citrus':
        return '귤';
      case 'berry':
        return '산딸기';
      case 'lavender':
        return '라벤더';
      case 'mint':
        return '민트';
      case 'honey':
        return '벌꿀';
      case 'soap':
        return '온천비누';
      default:
        return key;
    }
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
