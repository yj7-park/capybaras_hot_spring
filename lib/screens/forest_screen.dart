import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../state/game_state.dart';

class ForestScreen extends StatefulWidget {
  const ForestScreen({Key? key}) : super(key: key);

  @override
  State<ForestScreen> createState() => _ForestScreenState();
}

class _ForestScreenState extends State<ForestScreen> {
  final Random _random = Random();
  final List<_SpawnedItem> _activeItems = [];
  final List<_FloatingText> _floatingTexts = [];
  Timer? _spawnTimer;
  Size _forestSize = const Size(600, 400);

  // Ingredient Types configuration
  final Map<String, _IngredientMeta> _ingredientsMeta = {
    'citrus': _IngredientMeta(name: '귤 (Citrus)', color: const Color(0xFFFF9800), icon: Icons.circle),
    'berry': _IngredientMeta(name: '산딸기 (Berries)', color: const Color(0xFFE91E63), icon: Icons.spa),
    'lavender': _IngredientMeta(name: '라벤더 (Lavender)', color: const Color(0xFF9C27B0), icon: Icons.waves),
    'mint': _IngredientMeta(name: '민트 (Mint)', color: const Color(0xFF4CAF50), icon: Icons.eco),
    'honey': _IngredientMeta(name: '벌꿀 (Honey)', color: const Color(0xFFFFEB3B), icon: Icons.hive),
    'soap': _IngredientMeta(name: '온천비누 (Soap)', color: const Color(0xFF00BCD4), icon: Icons.clean_hands),
  };

  @override
  void initState() {
    super.initState();
    // Spawn initial items
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _spawnInitialItems();
    });

    // Periodically spawn new items
    _spawnTimer = Timer.periodic(const Duration(milliseconds: 1500), (timer) {
      _spawnRandomItem();
    });
  }

  @override
  void dispose() {
    _spawnTimer?.cancel();
    super.dispose();
  }

  void _spawnInitialItems() {
    for (int i = 0; i < 5; i++) {
      _spawnRandomItem();
    }
  }

  void _spawnRandomItem() {
    if (_activeItems.length >= 8) return;

    // Choose ingredient type based on weights
    final types = ['citrus', 'berry', 'lavender', 'mint', 'honey', 'soap'];
    final weights = [30, 25, 20, 15, 7, 3]; // Citrus: 30%, Soap: 3%
    final totalWeight = weights.fold(0, (sum, w) => sum + w);
    
    int r = _random.nextInt(totalWeight);
    int cumulative = 0;
    String selectedType = 'citrus';
    
    for (int i = 0; i < types.length; i++) {
      cumulative += weights[i];
      if (r < cumulative) {
        selectedType = types[i];
        break;
      }
    }

    final double x = 0.05 + _random.nextDouble() * 0.9; // relative x (5% to 95%)
    final double y = 0.1 + _random.nextDouble() * 0.75; // relative y (10% to 85%)
    final double rotation = _random.nextDouble() * 0.4 - 0.2; // random tilt
    
    if (mounted) {
      setState(() {
        _activeItems.add(_SpawnedItem(
          id: DateTime.now().microsecondsSinceEpoch.toString() + '_' + _random.nextInt(100).toString(),
          type: selectedType,
          rx: x,
          ry: y,
          rotation: rotation,
          scale: 0.0, // Start small for pop-in animation
        ));
      });
    }
  }

  void _harvestItem(BuildContext context, _SpawnedItem item) {
    final gameState = Provider.of<GameState>(context, listen: false);
    
    // Attempt to add to inventory
    final success = gameState.addIngredient(item.type);
    
    if (success) {
      // Create floating text
      final meta = _ingredientsMeta[item.type]!;
      setState(() {
        _activeItems.removeWhere((i) => i.id == item.id);
        _floatingTexts.add(_FloatingText(
          text: '+1 ${meta.name}',
          color: meta.color,
          rx: item.rx,
          ry: item.ry,
        ));
      });
    } else {
      // Inventory Full feedback
      setState(() {
        _floatingTexts.add(_FloatingText(
          text: '가방이 가득 찼습니다! (Full)',
          color: Colors.redAccent,
          rx: item.rx,
          ry: item.ry - 0.05,
        ));
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final gameState = Provider.of<GameState>(context);

    // Let floating texts decay
    if (_floatingTexts.isNotEmpty) {
      Future.delayed(const Duration(milliseconds: 50), () {
        if (mounted) {
          setState(() {
            for (int i = _floatingTexts.length - 1; i >= 0; i--) {
              _floatingTexts[i].yOffset -= 2.0;
              _floatingTexts[i].opacity -= 0.05;
              if (_floatingTexts[i].opacity <= 0.0) {
                _floatingTexts.removeAt(i);
              }
            }
          });
        }
      });
    }

    // Tick pop-in scale for items
    for (var item in _activeItems) {
      if (item.scale < 1.0) {
        item.scale = min(1.0, item.scale + 0.15);
      }
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        _forestSize = Size(constraints.maxWidth, constraints.maxHeight);

        return Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Color(0xFF2E7D32), // Forest deep green
                Color(0xFF4CAF50), // Sunny grass green
                Color(0xFF81C784), // Light green
              ],
            ),
          ),
          child: Stack(
            children: [
              // Forest Decorative Elements (Sunbeams, soft flowers)
              _buildForestBackground(),

              // Interactive Spawning Items
              ..._activeItems.map((item) {
                final meta = _ingredientsMeta[item.type]!;
                final double left = item.rx * _forestSize.width - 25;
                final double top = item.ry * _forestSize.height - 25;

                return Positioned(
                  left: left,
                  top: top,
                  child: Transform.rotate(
                    angle: item.rotation,
                    child: Transform.scale(
                      scale: item.scale,
                      child: GestureDetector(
                        onTap: () => _harvestItem(context, item),
                        child: _buildIngredientBubble(item.type, meta),
                      ),
                    ),
                  ),
                );
              }),

              // Floating +1 or alert text animations
              ..._floatingTexts.map((ft) {
                final double left = ft.rx * _forestSize.width - 50;
                final double top = ft.ry * _forestSize.height - 20 + ft.yOffset;

                return Positioned(
                  left: left,
                  top: top,
                  child: Opacity(
                    opacity: ft.opacity.clamp(0.0, 1.0),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.6),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: ft.color.withOpacity(0.5), width: 1),
                      ),
                      child: Text(
                        ft.text,
                        style: TextStyle(
                          fontFamily: 'Outfit',
                          color: ft.color,
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ),
                );
              }),

              // Top HUD - Inventory & Status
              Positioned(
                top: MediaQuery.of(context).orientation == Orientation.landscape ? 8 : 16,
                left: MediaQuery.of(context).orientation == Orientation.landscape ? 8 : 16,
                right: MediaQuery.of(context).orientation == Orientation.landscape ? 8 : 16,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Inventory capacity card
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.5),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: Colors.white24),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.shopping_bag, color: Color(0xFFC39B78), size: 20),
                          const SizedBox(width: 8),
                          Text(
                            '채집 바구니 (Basket): ${gameState.totalInventoryCount} / ${gameState.maxInventory}',
                            style: const TextStyle(
                              fontFamily: 'Outfit',
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(width: 12),
                          // Small progress bar
                          SizedBox(
                            width: 80,
                            height: 8,
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(4),
                              child: LinearProgressIndicator(
                                value: gameState.totalInventoryCount / gameState.maxInventory,
                                backgroundColor: Colors.white10,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  gameState.totalInventoryCount >= gameState.maxInventory
                                      ? Colors.redAccent
                                      : const Color(0xFFFFD54F),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Helper count
                    if (gameState.passiveGatherersCount > 0)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          color: Colors.brown.withOpacity(0.8),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: const Color(0xFFC39B78).withOpacity(0.5)),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.pets, color: Colors.amber, size: 16),
                            const SizedBox(width: 6),
                            Text(
                              '도우미: ${gameState.passiveGatherersCount}마리 열일중!',
                              style: const TextStyle(
                                fontFamily: 'Outfit',
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),

              // Bottom instruction overlay
              Positioned(
                bottom: 16,
                left: 0,
                right: 0,
                child: Center(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.4),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Text(
                      '🌲 숲을 터치해 온천 재료(귤, 약초, 비누 등)를 채집하세요! 🌲',
                      style: TextStyle(
                        fontFamily: 'Outfit',
                        color: Colors.white70,
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildForestBackground() {
    return Stack(
      children: [
        // Sunbeams
        Positioned(
          left: -100,
          top: -100,
          child: Container(
            width: 400,
            height: 400,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  Colors.white.withOpacity(0.15),
                  Colors.white.withOpacity(0.0),
                ],
              ),
            ),
          ),
        ),
        // Soft background grass details
        Positioned(
          bottom: 20,
          left: 50,
          child: Icon(Icons.grass, color: Colors.green.shade900.withOpacity(0.3), size: 60),
        ),
        Positioned(
          top: 100,
          right: 80,
          child: Icon(Icons.park, color: Colors.green.shade900.withOpacity(0.25), size: 100),
        ),
        Positioned(
          bottom: 120,
          right: 150,
          child: Icon(Icons.grass, color: Colors.green.shade900.withOpacity(0.3), size: 40),
        ),
      ],
    );
  }

  Widget _buildIngredientBubble(String type, _IngredientMeta meta) {
    // Make a glowing bubble containing the ingredient
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: Container(
        width: 50,
        height: 50,
        decoration: BoxDecoration(
          color: meta.color.withOpacity(0.25),
          shape: BoxShape.circle,
          border: Border.all(color: meta.color, width: 2),
          boxShadow: [
            BoxShadow(
              color: meta.color.withOpacity(0.4),
              blurRadius: 10,
              spreadRadius: 2,
            )
          ],
        ),
        child: Center(
          child: TweenAnimationBuilder<double>(
            tween: Tween<double>(begin: 0.8, end: 1.2),
            duration: const Duration(seconds: 1),
            curve: Curves.easeInOut,
            builder: (context, val, child) {
              return Transform.scale(
                scale: val,
                child: _buildItemGraphics(type, meta),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildItemGraphics(String type, _IngredientMeta meta) {
    // Draw unique look for ingredients using icons and colors
    switch (type) {
      case 'citrus':
        return const Icon(Icons.circle, color: Colors.orange, size: 24);
      case 'berry':
        return const Icon(Icons.favorite, color: Colors.redAccent, size: 24);
      case 'lavender':
        return const Icon(Icons.spa, color: Colors.purpleAccent, size: 26);
      case 'mint':
        return const Icon(Icons.eco, color: Colors.greenAccent, size: 26);
      case 'honey':
        return const Icon(Icons.hive, color: Colors.amber, size: 26);
      case 'soap':
        return const Icon(Icons.wb_cloudy, color: Colors.cyanAccent, size: 24);
      default:
        return Icon(meta.icon, color: Colors.white, size: 24);
    }
  }
}

class _SpawnedItem {
  final String id;
  final String type;
  final double rx; // relative x (0.0 - 1.0)
  final double ry; // relative y (0.0 - 1.0)
  final double rotation;
  double scale;

  _SpawnedItem({
    required this.id,
    required this.type,
    required this.rx,
    required this.ry,
    required this.rotation,
    required this.scale,
  });
}

class _FloatingText {
  final String text;
  final Color color;
  final double rx;
  final double ry;
  double yOffset = 0.0;
  double opacity = 1.0;

  _FloatingText({
    required this.text,
    required this.color,
    required this.rx,
    required this.ry,
  });
}

class _IngredientMeta {
  final String name;
  final Color color;
  final IconData icon;

  _IngredientMeta({
    required this.name,
    required this.color,
    required this.icon,
  });
}
