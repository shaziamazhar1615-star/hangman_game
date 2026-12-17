
import 'dart:math';
import 'package:flutter/material.dart';

void main() {
  runApp(const HangmanApp());
}

const Color cream = Color(0xFFFFF8EE);
const Color dark = Color(0xFF253047);
const Color orange = Color(0xFFF07852);
const Color mint = Color(0xFFDDF3E9);
const Color yellow = Color(0xFFFFD36E);

class HangmanApp extends StatefulWidget {
  const HangmanApp({super.key});

  @override
  State<HangmanApp> createState() => _HangmanAppState();
}

class _HangmanAppState extends State<HangmanApp> {
  final List<Map<String, String>> history = [];

  void saveResult(String word, bool won) {
    setState(() {
      history.insert(0, {
        'word': word,
        'result': won ? 'WON' : 'LOST',
        'score': won ? '+10' : '0',
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Hangman Game',
      theme: ThemeData(
        scaffoldBackgroundColor: cream,
        colorScheme: ColorScheme.fromSeed(seedColor: orange),
        useMaterial3: true,
        fontFamily: 'Arial',
      ),
      home: HomeScreen(
        history: history,
        onSave: saveResult,
      ),
    );
  }
}

// MAIN SCREEN

class HomeScreen extends StatelessWidget {
  final List<Map<String, String>> history;
  final Function(String, bool) onSave;

  const HomeScreen({
    super.key,
    required this.history,
    required this.onSave,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(22),
            child: Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF1D9),
                borderRadius: BorderRadius.circular(30),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: const [
                      Text(
                        'WORDY',
                        style: TextStyle(
                          fontSize: 25,
                          fontWeight: FontWeight.w900,
                          color: dark,
                        ),
                      ),
                      Icon(Icons.star, color: yellow, size: 30),
                    ],
                  ),
                  const SizedBox(height: 35),
                  const Text(
                    "LET'S PLAY",
                    style: TextStyle(
                      color: orange,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'HANGMAN',
                    style: TextStyle(
                      fontSize: 39,
                      fontWeight: FontWeight.w900,
                      color: dark,
                    ),
                  ),
                  const Text(
                    'Guess the hidden word!',
                    style: TextStyle(color: Colors.blueGrey),
                  ),
                  const SizedBox(height: 30),

                  Container(
                    height: 240,
                    width: 240,
                    decoration: BoxDecoration(
                      color: mint,
                      borderRadius: BorderRadius.circular(28),
                    ),
                    child: const Center(
                      child: Text('😊', style: TextStyle(fontSize: 110)),
                    ),
                  ),

                  const SizedBox(height: 28),
                  const Text(
                    'READY FOR A CHALLENGE?',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      color: dark,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Guess the word before time runs out!',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.blueGrey),
                  ),
                  const SizedBox(height: 25),

                  SizedBox(
                    width: double.infinity,
                    height: 58,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: orange,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(18),
                        ),
                      ),
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => GameScreen(onSave: onSave),
                          ),
                        );
                      },
                      child: const Text(
                        'PLAY NOW  →',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 15),
                  TextButton.icon(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => HistoryScreen(history: history),
                        ),
                      );
                    },
                    icon: const Icon(Icons.history, color: dark),
                    label: const Text(
                      'VIEW HISTORY',
                      style: TextStyle(color: dark),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// GAME SCREEN

class GameScreen extends StatefulWidget {
  final Function(String, bool) onSave;

  const GameScreen({super.key, required this.onSave});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  final List<String> words = [
    'LION',
    'TIGER',
    'ZEBRA',
    'MONKEY',
    'RABBIT',
    'GIRAFFE',
    'ELEPHANT',
  ];

  late String secretWord;

  final Set<String> guessedLetters = {};
  int mistakes = 0;
  bool finished = false;
  bool won = false;

  int get maxMistakes => 6;

  @override
  void initState() {
    super.initState();
    newGame();
  }

  void newGame() {
    setState(() {
      secretWord = words[Random().nextInt(words.length)];
      guessedLetters.clear();
      mistakes = 0;
      finished = false;
      won = false;
    });
  }

  void guessLetter(String letter) {
    if (finished || guessedLetters.contains(letter)) return;

    setState(() {
      guessedLetters.add(letter);

      if (!secretWord.contains(letter)) {
        mistakes++;
      }

      won = secretWord.split('').every(
        (letter) => guessedLetters.contains(letter),
      );

      if (won || mistakes >= maxMistakes) {
        finished = true;
        widget.onSave(secretWord, won);
      }
    });

    if (finished) {
      Future.delayed(const Duration(milliseconds: 300), () {
        if (!mounted) return;
        showResult();
      });
    }
  }

  void showResult() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        backgroundColor: cream,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
        ),
        title: Text(
          won ? '🎉 YOU WON!' : '😢 GAME OVER',
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: dark,
            fontWeight: FontWeight.bold,
          ),
        ),
        content: Text(
          won
              ? 'Excellent! You guessed $secretWord.'
              : 'The correct word was $secretWord.',
          textAlign: TextAlign.center,
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context);
            },
            child: const Text('HOME'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: orange,
              foregroundColor: Colors.white,
            ),
            onPressed: () {
              Navigator.pop(context);
              newGame();
            },
            child: const Text('PLAY AGAIN'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const letters = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ';

    return Scaffold(
      appBar: AppBar(
        backgroundColor: cream,
        title: const Text(
          'HANGMAN',
          style: TextStyle(fontWeight: FontWeight.w900, color: dark),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(18),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                width: double.infinity,
                decoration: BoxDecoration(
                  color: const Color(0xFFFCE3C8),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: const Text(
                  'CATEGORY: ANIMALS',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Color(0xFFA85B3C),
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),

              const SizedBox(height: 18),
              const Text(
                'Guess the animal!',
                style: TextStyle(
                  fontSize: 23,
                  fontWeight: FontWeight.bold,
                  color: dark,
                ),
              ),

              const SizedBox(height: 12),

              Container(
                height: 210,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: mint,
                  borderRadius: BorderRadius.circular(22),
                ),
                child: CustomPaint(
                  painter: HangmanPainter(mistakes),
                ),
              ),

              const SizedBox(height: 15),

              Text(
                'HINT: ${getHint(secretWord)}',
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.blueGrey),
              ),

              const SizedBox(height: 25),

              Wrap(
                alignment: WrapAlignment.center,
                spacing: 12,
                runSpacing: 15,
                children: secretWord.split('').map((letter) {
                  return Container(
                    width: 32,
                    height: 40,
                    alignment: Alignment.center,
                    decoration: const BoxDecoration(
                      border: Border(
                        bottom: BorderSide(color: dark, width: 3),
                      ),
                    ),
                    child: Text(
                      guessedLetters.contains(letter) || finished
                          ? letter
                          : '',
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: dark,
                      ),
                    ),
                  );
                }).toList(),
              ),

              const SizedBox(height: 20),

              Text(
                'MISTAKES: $mistakes / $maxMistakes',
                style: const TextStyle(
                  color: orange,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 20),

              Wrap(
                alignment: WrapAlignment.center,
                spacing: 7,
                runSpacing: 9,
                children: letters.split('').map((letter) {
                  final used = guessedLetters.contains(letter);

                  return SizedBox(
                    width: 31,
                    height: 43,
                    child: ElevatedButton(
                      onPressed: used || finished
                          ? null
                          : () => guessLetter(letter),
                      style: ElevatedButton.styleFrom(
                        padding: EdgeInsets.zero,
                        backgroundColor: used ? Colors.grey[300] : Colors.white,
                        foregroundColor: dark,
                        disabledBackgroundColor: Colors.grey[300],
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(9),
                        ),
                      ),
                      child: Text(
                        letter,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),

              const SizedBox(height: 20),

              OutlinedButton.icon(
                onPressed: finished ? null : newGame,
                icon: const Icon(Icons.refresh),
                label: const Text('RESTART GAME'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String getHint(String word) {
    switch (word) {
      case 'LION':
        return 'King of the jungle';
      case 'TIGER':
        return 'It has black stripes';
      case 'ZEBRA':
        return 'Black and white animal';
      case 'MONKEY':
        return 'Loves climbing trees';
      case 'RABBIT':
        return 'It has long ears';
      case 'GIRAFFE':
        return 'It has a very long neck';
      default:
        return 'A very large animal';
    }
  }
}

// HANGMAN DRAWING

class HangmanPainter extends CustomPainter {
  final int mistakes;

  HangmanPainter(this.mistakes);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF805B46)
      ..strokeWidth = 6
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    final center = size.width / 2;

    // Gallows
    canvas.drawLine(
      Offset(center - 55, size.height - 20),
      Offset(center + 55, size.height - 20),
      paint,
    );

    canvas.drawLine(
      Offset(center - 25, size.height - 20),
      Offset(center - 25, 25),
      paint,
    );

    canvas.drawLine(
      Offset(center - 25, 25),
      Offset(center + 45, 25),
      paint,
    );

    canvas.drawLine(
      Offset(center + 45, 25),
      Offset(center + 45, 48),
      paint,
    );

    final bodyPaint = Paint()
      ..color = dark
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    if (mistakes >= 1) {
      canvas.drawCircle(
        Offset(center + 45, 65),
        17,
        Paint()
          ..color = orange
          ..style = PaintingStyle.stroke
          ..strokeWidth = 5,
      );
    }

    if (mistakes >= 2) {
      canvas.drawLine(
        Offset(center + 45, 82),
        Offset(center + 45, 130),
        bodyPaint,
      );
    }

    if (mistakes >= 3) {
      canvas.drawLine(
        Offset(center + 45, 95),
        Offset(center + 20, 115),
        bodyPaint,
      );
    }

    if (mistakes >= 4) {
      canvas.drawLine(
        Offset(center + 45, 95),
        Offset(center + 70, 115),
        bodyPaint,
      );
    }

    if (mistakes >= 5) {
      canvas.drawLine(
        Offset(center + 45, 130),
        Offset(center + 22, 160),
        bodyPaint,
      );
    }

    if (mistakes >= 6) {
      canvas.drawLine(
        Offset(center + 45, 130),
        Offset(center + 68, 160),
        bodyPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant HangmanPainter oldDelegate) {
    return oldDelegate.mistakes != mistakes;
  }
}

// HISTORY SCREEN

class HistoryScreen extends StatelessWidget {
  final List<Map<String, String>> history;

  const HistoryScreen({super.key, required this.history});

  @override
  Widget build(BuildContext context) {
    final wins = history.where((game) => game['result'] == 'WON').length;
    final losses = history.length - wins;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'YOUR HISTORY',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: dark,
          ),
        ),
        centerTitle: true,
        backgroundColor: cream,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const Text(
              "Look how far you've come!",
              style: TextStyle(color: Colors.blueGrey),
            ),

            const SizedBox(height: 25),

            Row(
              children: [
                statCard('GAMES', history.length, mint),
                const SizedBox(width: 8),
                statCard('WINS', wins, yellow),
                const SizedBox(width: 8),
                statCard('LOSSES', losses, const Color(0xFFFAD8CF)),
              ],
            ),

            const SizedBox(height: 30),

            const Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'RECENT GAMES',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                  color: dark,
                ),
              ),
            ),

            const SizedBox(height: 15),

            Expanded(
              child: history.isEmpty
                  ? const Center(
                      child: Text(
                        'No games played yet!\nStart playing now.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.blueGrey,
                          fontSize: 16,
                        ),
                      ),
                    )
                  : ListView.builder(
                      itemCount: history.length,
                      itemBuilder: (context, index) {
                        final game = history[index];
                        final won = game['result'] == 'WON';

                        return Card(
                          color: Colors.white,
                          margin: const EdgeInsets.only(bottom: 12),
                          child: ListTile(
                            leading: CircleAvatar(
                              backgroundColor: won ? mint : const Color(0xFFFAD8CF),
                              child: Icon(
                                won ? Icons.check : Icons.close,
                                color: won ? Colors.green : orange,
                              ),
                            ),
                            title: Text(
                              game['word']!,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                color: dark,
                              ),
                            ),
                            subtitle: const Text('Animals'),
                            trailing: Text(
                              '${game['result']}  ${game['score']}',
                              style: TextStyle(
                                color: won ? Colors.green : orange,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget statCard(String title, int value, Color color) {
    return Expanded(
      child: Container(
        height: 95,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              '$value',
              style: const TextStyle(
                fontSize: 27,
                fontWeight: FontWeight.bold,
                color: dark,
              ),
            ),
            Text(
              title,
              style: const TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.bold,
                color: dark,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
