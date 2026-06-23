import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'dart:math' as math;
import 'state/game_state.dart';
import 'screens/forest_screen.dart';
import 'screens/resort_screen.dart';
import 'screens/shop_screen.dart';
import 'screens/dragon_screen.dart';
import 'widgets/animal_painter.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ]);
  runApp(
    ChangeNotifierProvider(
      create: (context) => GameState(),
      child: const CapybaraHotSpringApp(),
    ),
  );
}

class CapybaraHotSpringApp extends StatelessWidget {
  const CapybaraHotSpringApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: "카피바라의 온천 배달 (Capybara's Hot Spring Delivery)",
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF8D6E63), // Warm wood brown
          primary: const Color(0xFF8D6E63),
          secondary: const Color(0xFFFFCC80), // Cozy amber
          background: const Color(0xFF271A15), // Earthy dark background
          surface: const Color(0xFF3E2723), // Lighter warm brown card
        ),
        textTheme: const TextTheme(
          titleLarge: TextStyle(fontFamily: 'Outfit', fontWeight: FontWeight.bold, color: Colors.white),
          bodyMedium: TextStyle(fontFamily: 'Outfit', color: Colors.white70),
        ),
      ),
      builder: (context, child) {
        return LandscapeOrientationWrapper(child: child!);
      },
      home: const MainGameShell(),
    );
  }
}

class MainGameShell extends StatefulWidget {
  const MainGameShell({Key? key}) : super(key: key);

  @override
  State<MainGameShell> createState() => _MainGameShellState();
}

class _MainGameShellState extends State<MainGameShell> {
  int _currentIndex = 1; // Start on Resort screen by default
  FocusNode? _focusNode;

  final List<Widget> _screens = [
    const ForestScreen(),
    const ResortScreen(),
    const ShopScreen(),
    const DragonScreen(),
  ];

  @override
  void initState() {
    super.initState();
    final tabParam = Uri.base.queryParameters['tab'];
    if (tabParam != null) {
      final parsed = int.tryParse(tabParam);
      if (parsed != null && parsed >= 0 && parsed < _screens.length) {
        _currentIndex = parsed;
      }
    }
  }

  @override
  void dispose() {
    _focusNode?.dispose();
    super.dispose();
  }

  Widget _buildNavigationRail(GameState gameState) {
    final List<Map<String, dynamic>> items = [
      {'icon': Icons.park, 'label': '숲 채집'},
      {'icon': Icons.hot_tub, 'label': '온천'},
      {'icon': Icons.store, 'label': '상점'},
      {'icon': Icons.brightness_5, 'label': '드래곤'},
    ];

    return Container(
      width: 80,
      decoration: const BoxDecoration(
        color: Color(0xFF3E2723),
        boxShadow: [
          BoxShadow(
            color: Colors.black26,
            blurRadius: 4,
            offset: Offset(2, 0),
          )
        ],
      ),
      child: Column(
        children: [
          const SizedBox(height: 12),
          // Capybara Host Avatar
          const SizedBox(
            width: 38,
            height: 38,
            child: AnimalWidget(type: 'capybara', size: 38, isIdle: true),
          ),
          const SizedBox(height: 8),
          // RP Badge
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.3),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Column(
              children: [
                const Icon(Icons.star, color: Color(0xFFFFD54F), size: 14),
                Text(
                  '${gameState.restPoints}',
                  style: const TextStyle(
                    fontFamily: 'Outfit',
                    color: Color(0xFFFFD54F),
                    fontWeight: FontWeight.bold,
                    fontSize: 10,
                  ),
                ),
              ],
            ),
          ),
          const Divider(color: Colors.white10, height: 16),
          // Navigation items
          Expanded(
            child: ListView.builder(
              physics: const NeverScrollableScrollPhysics(),
              itemCount: items.length,
              itemBuilder: (context, index) {
                final item = items[index];
                final isSelected = _currentIndex == index;

                return GestureDetector(
                  onTap: () {
                    setState(() {
                      _currentIndex = index;
                    });
                  },
                  child: Container(
                    margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 6),
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? const Color(0xFFFFCC80).withOpacity(0.15)
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      children: [
                        Icon(
                          item['icon'] as IconData,
                          color: isSelected ? const Color(0xFFFFCC80) : Colors.white38,
                          size: 20,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          item['label'] as String,
                          style: TextStyle(
                            fontFamily: 'Outfit',
                            color: isSelected ? const Color(0xFFFFCC80) : Colors.white38,
                            fontSize: 10,
                            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          // Reset Button at bottom
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white38, size: 20),
            tooltip: '게임 초기화 (Reset Game)',
            onPressed: () {
              _showResetDialog(context, gameState);
            },
          ),
          const SizedBox(height: 12),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final gameState = Provider.of<GameState>(context);
    final isLandscape = MediaQuery.of(context).orientation == Orientation.landscape;

    if (isLandscape) {
      _focusNode ??= FocusNode()..requestFocus();
      return KeyboardListener(
        focusNode: _focusNode!,
        autofocus: true,
        onKeyEvent: (event) {
          if (event is KeyDownEvent) {
            final key = event.logicalKey;
            if (key == LogicalKeyboardKey.digit1) {
              setState(() => _currentIndex = 0);
            } else if (key == LogicalKeyboardKey.digit2) {
              setState(() => _currentIndex = 1);
            } else if (key == LogicalKeyboardKey.digit3) {
              setState(() => _currentIndex = 2);
            } else if (key == LogicalKeyboardKey.digit4) {
              setState(() => _currentIndex = 3);
            }
          }
        },
        child: Scaffold(
          backgroundColor: Theme.of(context).colorScheme.background,
          body: Row(
            children: [
              // Left Custom Navigation Rail
              _buildNavigationRail(gameState),
              // Main content
              Expanded(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 300),
                  child: _screens[_currentIndex],
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.background,
      appBar: AppBar(
        backgroundColor: const Color(0xFF3E2723),
        elevation: 4,
        title: Row(
          children: [
            // Tiny Capybara Host Avatar
            const SizedBox(
              width: 38,
              height: 38,
              child: AnimalWidget(type: 'capybara', size: 38, isIdle: true),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    '카피바라의 온천 배달 ♨️',
                    style: TextStyle(
                      fontFamily: 'Outfit',
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  Text(
                    'Capybara\'s Hot Spring Delivery',
                    style: TextStyle(
                      fontFamily: 'Outfit',
                      fontSize: 10,
                      color: Colors.amber.shade200,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          // RP Indicator
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.4),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFFFD54F).withOpacity(0.3)),
            ),
            child: Row(
              children: [
                const Icon(Icons.star, color: Color(0xFFFFD54F), size: 16),
                const SizedBox(width: 4),
                Text(
                  '${gameState.restPoints} RP',
                  style: const TextStyle(
                    fontFamily: 'Outfit',
                    color: Color(0xFFFFD54F),
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
          // Reset Button
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white60, size: 20),
            tooltip: '게임 초기화 (Reset Game)',
            onPressed: () {
              _showResetDialog(context, gameState);
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 300),
        child: _screens[_currentIndex],
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.3),
              blurRadius: 10,
              spreadRadius: 2,
            )
          ],
        ),
        child: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: (index) {
            setState(() {
              _currentIndex = index;
            });
          },
          backgroundColor: const Color(0xFF3E2723),
          selectedItemColor: const Color(0xFFFFCC80),
          unselectedItemColor: Colors.white38,
          selectedLabelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
          unselectedLabelStyle: const TextStyle(fontSize: 11),
          type: BottomNavigationBarType.fixed,
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.park),
              activeIcon: Icon(Icons.park, color: Color(0xFFFFCC80)),
              label: '숲 채집 (Forest)',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.hot_tub),
              activeIcon: Icon(Icons.hot_tub, color: Color(0xFFFFCC80)),
              label: '온천 (Resort)',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.store),
              activeIcon: Icon(Icons.store, color: Color(0xFFFFCC80)),
              label: '상점 (Shop)',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.brightness_5),
              activeIcon: Icon(Icons.brightness_5, color: Color(0xFFFFCC80)),
              label: '드래곤 동굴 (Dragon)',
            ),
          ],
        ),
      ),
    );
  }

  void _showResetDialog(BuildContext context, GameState gameState) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: const Color(0xFF3E2723),
          title: const Text(
            '게임 초기화',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
          ),
          content: const Text(
            '정말 게임을 처음부터 다시 시작하시겠습니까?\n진행 상황과 획득한 포인트가 모두 소멸됩니다.',
            style: TextStyle(color: Colors.white70),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: const Text('취소', style: TextStyle(color: Colors.white38)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
              onPressed: () {
                gameState.resetGame();
                Navigator.of(context).pop();
                setState(() {
                  _currentIndex = 1; // Switch back to resort screen
                });
              },
              child: const Text('초기화 시작', style: TextStyle(color: Colors.white)),
            ),
          ],
        );
      },
    );
  }
}

class LandscapeOrientationWrapper extends StatelessWidget {
  final Widget child;
  const LandscapeOrientationWrapper({Key? key, required this.child}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final double width = constraints.maxWidth;
        final double height = constraints.maxHeight;

        // If height > width on small screen, it means portrait mode on mobile
        if (height > width && width < 600) {
          return const RotationWarningScreen();
        }
        return child;
      },
    );
  }
}

class RotationWarningScreen extends StatefulWidget {
  const RotationWarningScreen({Key? key}) : super(key: key);

  @override
  State<RotationWarningScreen> createState() => _RotationWarningScreenState();
}

class _RotationWarningScreenState extends State<RotationWarningScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF271A15), // Deep dark brown earth tone
      body: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              AnimatedBuilder(
                animation: _controller,
                builder: (context, child) {
                  double val = math.sin(_controller.value * 2 * math.pi) * 0.125 + 0.125;
                  return Transform.rotate(
                    angle: val * 2 * math.pi,
                    child: const Icon(
                      Icons.screen_rotation_rounded,
                      size: 72,
                      color: Color(0xFFFFCC80), // Cozy amber
                    ),
                  );
                },
              ),
              const SizedBox(height: 24),
              const Text(
                "화면을 가로로 돌려주세요! ♨️",
                style: TextStyle(
                  fontFamily: 'Outfit',
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  letterSpacing: 1.2,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              const Text(
                "카피바라의 온천 배달은 가로 모드에 최적화되어 있습니다.\n스마트폰 화면 자동 회전을 켠 뒤 가로로 눕혀 주세요.",
                style: TextStyle(
                  fontFamily: 'Outfit',
                  fontSize: 13,
                  color: Colors.white60,
                  height: 1.5,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
