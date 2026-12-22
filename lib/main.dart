import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const TapDodgerApp());
}

const bg = Color(0xFF070A14);
const panel = Color(0xFF11182B);
const cyan = Color(0xFF5CDBFF);
const pink = Color(0xFFFF5277);
const purple = Color(0xFF9B7BFF);

class TapDodgerApp extends StatelessWidget {
  const TapDodgerApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    title: 'Tap Dodger',
    theme: ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: bg,
      colorScheme: const ColorScheme.dark(primary: cyan, secondary: pink),
      useMaterial3: true,
    ),
    home: const HomePage(),
  );
}

class DailyChallenge {
  static String get dateKey {
    final d = DateTime.now().toUtc();
    return '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
  }

  static int get seed => dateKey.codeUnits.fold(0, (a, b) => a * 31 + b) & 0x7fffffff;
}

class Obstacle {
  Obstacle(this.x, this.y, this.size, this.speed);
  double x, y, size, speed;
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int best = 0;
  int coins = 0;
  int played = 0;
  int? todayScore;
  bool loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final p = await SharedPreferences.getInstance();
    final key = 'daily_${DailyChallenge.dateKey}';
    if (!mounted) return;
    setState(() {
      best = p.getInt('best') ?? 0;
      coins = p.getInt('coins') ?? 0;
      played = p.getInt('played') ?? 0;
      todayScore = p.getInt(key);
      loading = false;
    });
  }

  Future<void> _openGame() async {
    await Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => GamePage(onFinished: _load),
    ));
    _load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('TAP DODGER', style: TextStyle(
                    fontSize: 19, fontWeight: FontWeight.w900, letterSpacing: 2.4)),
                  _pill('0.3 BETA', cyan),
                ],
              ),
              const SizedBox(height: 28),
              Container(
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(24),
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft, end: Alignment.bottomRight,
                    colors: [Color(0xFF182A4A), Color(0xFF17132D), Color(0xFF101526)],
                  ),
                  border: Border.all(color: cyan.withOpacity(.35)),
                  boxShadow: [BoxShadow(color: cyan.withOpacity(.08), blurRadius: 28)],
                ),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Text('DAILY CHALLENGE', style: TextStyle(
                    color: cyan, letterSpacing: 2, fontWeight: FontWeight.bold, fontSize: 11)),
                  const SizedBox(height: 10),
                  const Text('One day.\nOne leaderboard.', style: TextStyle(
                    fontSize: 30, height: 1.05, fontWeight: FontWeight.w900)),
                  const SizedBox(height: 12),
                  Text('Provocarea zilei • ${DailyChallenge.dateKey}',
                    style: const TextStyle(color: Colors.white60, fontSize: 12)),
                  const SizedBox(height: 20),
                  SizedBox(width: double.infinity, child: FilledButton(
                    onPressed: _openGame,
                    style: FilledButton.styleFrom(
                      backgroundColor: cyan, foregroundColor: bg,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    child: const Text('PLAY DAILY CHALLENGE',
                      style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 1)),
                  )),
                  if (todayScore != null) ...[
                    const SizedBox(height: 10),
                    Text('Scorul tău de azi: $todayScore',
                      style: const TextStyle(color: Colors.white70)),
                  ],
                ]),
              ),
              const SizedBox(height: 20),
              Row(children: [
                Expanded(child: _stat('PERSONAL BEST', '$best', Icons.bolt, cyan)),
                const SizedBox(width: 10),
                Expanded(child: _stat('GAMES PLAYED', '$played', Icons.sports_esports, purple)),
                const SizedBox(width: 10),
                Expanded(child: _stat('COINS', '$coins', Icons.toll, const Color(0xFFFFD166))),
              ]),
              const SizedBox(height: 24),
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                const Text('TOP PLAYERS', style: TextStyle(
                  fontWeight: FontWeight.w900, letterSpacing: 1.5)),
                Text('DAILY • DEMO', style: TextStyle(
                  color: pink.withOpacity(.9), fontSize: 10, letterSpacing: 1.2)),
              ]),
              const SizedBox(height: 10),
              _leader(1, 'NeonRider', 2840, const Color(0xFFFFD166)),
              _leader(2, 'PixelFox', 2610, const Color(0xFFB8C2D9)),
              _leader(3, 'ZeroLag', 2390, const Color(0xFFD49A72)),
              _leader(4, 'You', todayScore ?? 0, cyan, highlight: true),
              const SizedBox(height: 14),
              const Text(
                'Clasamentul afișat este demonstrativ. Clasamentul global real va necesita un backend și verificarea scorurilor.',
                style: TextStyle(color: Colors.white38, fontSize: 11, height: 1.4)),
              const SizedBox(height: 22),
              const Text('HOW TO PLAY', style: TextStyle(
                fontWeight: FontWeight.w900, letterSpacing: 1.5)),
              const SizedBox(height: 8),
              const Text('Glisează cu degetul pentru a controla jucătorul. Evită obstacolele roz: viteza și frecvența lor cresc pe măsură ce avansezi.',
                style: TextStyle(color: Colors.white60, height: 1.5)),
              const SizedBox(height: 20),
              const Center(child: Text('TAP DODGER • PROTOTYPE 0.3',
                style: TextStyle(color: Colors.white24, fontSize: 10, letterSpacing: 1.5))),
            ],
          ),
      ),
      bottomNavigationBar: const SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.fromLTRB(16, 4, 16, 8),
          child: Text('TAP DODGER 0.3 • ARCADE SURVIVAL',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.white24, fontSize: 9)),
        ),
      ),
    );
  }

  Widget _pill(String text, Color color) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
    decoration: BoxDecoration(color: color.withOpacity(.12),
      borderRadius: BorderRadius.circular(30), border: Border.all(color: color.withOpacity(.4))),
    child: Text(text, style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.bold)),
  );

  Widget _stat(String label, String value, IconData icon, Color color) => Container(
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(color: panel, borderRadius: BorderRadius.circular(16),
      border: Border.all(color: Colors.white10)),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Icon(icon, color: color, size: 18),
      const SizedBox(height: 9),
      Text(value, style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w900)),
      Text(label, style: const TextStyle(color: Colors.white38, fontSize: 8, letterSpacing: .7)),
    ]),
  );

  Widget _leader(int rank, String name, int score, Color color, {bool highlight = false}) =>
    Container(
      margin: const EdgeInsets.only(bottom: 7),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: highlight ? cyan.withOpacity(.09) : panel,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: highlight ? cyan.withOpacity(.45) : Colors.white10),
      ),
      child: Row(children: [
        SizedBox(width: 28, child: Text('#$rank', style: TextStyle(color: color, fontWeight: FontWeight.w900))),
        Expanded(child: Text(name, style: TextStyle(fontWeight: highlight ? FontWeight.bold : FontWeight.w500))),
        Text('$score', style: const TextStyle(fontWeight: FontWeight.w900)),
      ]),
    );
}

class GamePage extends StatefulWidget {
  const GamePage({super.key, required this.onFinished});
  final VoidCallback onFinished;
  @override
  State<GamePage> createState() => _GamePageState();
}

class _GamePageState extends State<GamePage> {
  final obstacles = <Obstacle>[];
  Timer? timer;
  late Random random;
  bool running = false;
  bool started = false;
  bool submitted = false;
  bool collided = false;
  bool newRecord = false;
  int level = 1;
  double playerX = .5;
  final double playerY = .82;
  int score = 0;
  int best = 0;
  double spawnClock = 0, elapsed = 0;
  int runCount = 0;

  @override
  void initState() {
    super.initState();
    random = Random(DailyChallenge.seed);
    _loadBest();
  }

  Future<void> _loadBest() async {
    final p = await SharedPreferences.getInstance();
    if (mounted) setState(() => best = p.getInt('best') ?? 0);
  }

  void startGame() {
    timer?.cancel();
    random = Random(DailyChallenge.seed);
    setState(() {
      obstacles.clear(); playerX = .5; score = 0;
      spawnClock = 0; elapsed = 0; running = true;
      started = true; submitted = false; collided = false;
      newRecord = false; level = 1;
    });
    timer = Timer.periodic(const Duration(milliseconds: 16), (_) => tick());
  }

  void tick() {
    if (!mounted || !running) return;
    const dt = .016;
    elapsed += dt;
    spawnClock += dt;
    final nextScore = (elapsed * 10).floor();
    final nextLevel = 1 + (nextScore ~/ 120);
    final difficulty = 1.0 + min((nextLevel - 1) * .17, 1.7).toDouble();
    final spawnInterval = max(.34, .94 - (nextLevel - 1) * .075).toDouble();
    if (spawnClock >= spawnInterval) {
      spawnClock = 0;
      final obstacleSize = .082 + random.nextDouble() * .034;
      final laneX = .055 + random.nextDouble() * .89;
      obstacles.add(Obstacle(laneX, -.09, obstacleSize,
        (.34 + random.nextDouble() * .16) * difficulty));
    }
    for (final obstacle in obstacles) {
      obstacle.y += obstacle.speed * dt;
    }
    obstacles.removeWhere((obstacle) => obstacle.y > 1.16);
    setState(() {
      score = nextScore;
      level = nextLevel;
    });
    for (final obstacle in obstacles) {
      if ((playerX - obstacle.x).abs() < obstacle.size / 2 + .038 &&
          (playerY - obstacle.y).abs() < obstacle.size / 2 + .038) {
        HapticFeedback.mediumImpact();
        endGame();
        return;
      }
    }
  }

  Future<void> endGame() async {
    timer?.cancel();
    setState(() { running = false; collided = true; });
    if (submitted) return;
    submitted = true;
    final p = await SharedPreferences.getInstance();
    final newBest = max(best, score);
    newRecord = score > best;
    final games = (p.getInt('played') ?? 0) + 1;
    final key = 'daily_${DailyChallenge.dateKey}';
    final priorDaily = p.getInt(key) ?? 0;
    await p.setInt('best', newBest);
    await p.setInt('played', games);
    await p.setInt(key, max(priorDaily, score));
    best = newBest;
    runCount = games;
    if (mounted) setState(() {});
    widget.onFinished();
  }

  void move(DragUpdateDetails d, Size size) {
    if (!running) return;
    final targetX = (d.localPosition.dx / size.width).clamp(.06, .94).toDouble();
    setState(() => playerX = targetX);
  }

  @override
  void dispose() { timer?.cancel(); super.dispose(); }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      backgroundColor: bg,
      title: const Text('DAILY CHALLENGE', style: TextStyle(
        fontSize: 13, letterSpacing: 1.5, fontWeight: FontWeight.w900)),
      actions: [Center(child: Padding(
        padding: const EdgeInsets.only(right: 18),
        child: Text('SCORE  $score  •  LV $level', style: const TextStyle(fontWeight: FontWeight.bold)),
      ))],
    ),
    body: LayoutBuilder(builder: (context, outer) {
      final size = Size(outer.maxWidth, outer.maxHeight);
      return GestureDetector(
        behavior: HitTestBehavior.opaque,
        onHorizontalDragUpdate: (d) => move(d, size),
        onTapDown: (d) {
          if (running) setState(() => playerX = (d.localPosition.dx / size.width).clamp(.06, .94).toDouble());
        },
        child: Stack(children: [
          Positioned.fill(child: CustomPaint(painter: ArenaPainter(
            obstacles: obstacles, playerX: playerX, playerY: playerY))),
          if (!running)
            Center(child: Container(
              margin: const EdgeInsets.all(26), padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(color: const Color(0xF011182B),
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: cyan.withOpacity(.35))),
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                Text(started ? (collided ? 'GAME OVER' : 'RUN COMPLETE') : 'READY?',
                  style: const TextStyle(fontSize: 25, fontWeight: FontWeight.w900, letterSpacing: 1.5)),
                const SizedBox(height: 8),
                Text(started ? 'Scor final: $score' : 'Glisează cu degetul și evită obstacolele.',
                  textAlign: TextAlign.center, style: const TextStyle(color: Colors.white60)),
                if (started) ...[
                  const SizedBox(height: 12),
                  Text('RECORD PERSONAL  $best', style: const TextStyle(color: cyan, fontWeight: FontWeight.bold, letterSpacing: 1)),
                  if (newRecord) ...[
                    const SizedBox(height: 8),
                    const Text('★ RECORD NOU!', style: TextStyle(color: Color(0xFFFFD166), fontWeight: FontWeight.w900)),
                  ],
                  const SizedBox(height: 6),
                  Text('Nivel atins: $level', style: const TextStyle(color: Colors.white54, fontSize: 12)),
                ],
                const SizedBox(height: 18),
                FilledButton(
                  onPressed: startGame,
                  style: FilledButton.styleFrom(backgroundColor: cyan, foregroundColor: bg,
                    padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 14)),
                  child: Text(started ? 'PLAY AGAIN' : 'START CHALLENGE',
                    style: const TextStyle(fontWeight: FontWeight.w900)),
                ),
              ]),
            )),
          if (running)
            Positioned(left: 0, right: 0, bottom: 18,
              child: Text('URMĂREȘTE CU DEGETUL • NIVEL $level',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white38, fontSize: 10, letterSpacing: 1.2))),
        ]),
      );
    }),
  );
}

class ArenaPainter extends CustomPainter {
  ArenaPainter({required this.obstacles, required this.playerX, required this.playerY});
  final List<Obstacle> obstacles;
  final double playerX, playerY;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = bg);
    final grid = Paint()..color = const Color(0xFF17213A)..strokeWidth = 1;
    for (int i = 1; i < 9; i++) {
      final x = size.width * i / 9;
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), grid);
    }
    for (int i = 1; i < 13; i++) {
      final y = size.height * i / 13;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), grid);
    }
    final glow = Paint()..color = pink.withOpacity(.35)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12);
    final obstaclePaint = Paint()..color = pink;
    for (final o in obstacles) {
      final rect = Rect.fromCenter(center: Offset(o.x * size.width, o.y * size.height),
        width: o.size * size.width, height: o.size * size.width);
      final r = RRect.fromRectAndRadius(rect, const Radius.circular(7));
      canvas.drawRRect(r, glow);
      canvas.drawRRect(r, obstaclePaint);
    }
    final c = Offset(playerX * size.width, playerY * size.height);
    final radius = min(size.width, size.height) * .034;
    final playerGlow = Paint()..color = cyan.withOpacity(.5)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 18);
    canvas.drawCircle(c, radius * 1.9, playerGlow);
    canvas.drawCircle(c, radius, Paint()..color = cyan);
    canvas.drawCircle(c, radius * .42, Paint()..color = Colors.white);
  }

  @override
  bool shouldRepaint(covariant ArenaPainter oldDelegate) => true;
}
