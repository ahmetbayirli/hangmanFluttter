import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:english_words/english_words.dart';

void main() {
  runApp(const HangmanApp());
}

class HangmanApp extends StatelessWidget {
  const HangmanApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false, // Bu satırı ekle
      title: 'Hangman Game',
      theme: ThemeData(primarySwatch: Colors.blue, useMaterial3: true),
      home: const HangmanGame(),
    );
  }
}

class HangmanGame extends StatefulWidget {
  const HangmanGame({super.key});

  @override
  State<HangmanGame> createState() => _HangmanGameState();
}

class _HangmanGameState extends State<HangmanGame> {
  late String _word;
  List<String> _guessedLetters = [];
  int _errorCount = 0;
  bool _showAnswer = false;
  final FocusNode _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    _startNewGame();
  }

  void _startNewGame() {
    setState(() {
      final wordList = nouns.where((w) => w.length >= 5 && w.length <= 9).toList();
      wordList.shuffle();
      _word = wordList.first.toUpperCase();
      _guessedLetters = [];
      _errorCount = 0;
      _showAnswer = false;
    });
  }

  void _handleInput(String letter) {
    letter = letter.toUpperCase();
    // Oyun bittiyse veya harf zaten girildiyse işlem yapma
    if (_guessedLetters.contains(letter) || _errorCount >= 8 || _isGameWon()) return;

    setState(() {
      _guessedLetters.add(letter);
      if (!_word.contains(letter)) {
        _errorCount++;
      }
    });
  }

  bool _isGameWon() {
    return _word.split('').every((char) => _guessedLetters.contains(char));
  }

  @override
  Widget build(BuildContext context) {
    bool isGameOver = _errorCount >= 8;
    bool isGameWon = _isGameWon();

    return KeyboardListener(
      focusNode: _focusNode,
      autofocus: true,
      onKeyEvent: (event) {
        if (event is KeyDownEvent) {
          final key = event.logicalKey.keyLabel.toLowerCase();

          // Space tuşu her zaman oyunu sıfırlar (Reset)
          if (key == ' ') {
            _startNewGame();
          }
          // Tab tuşu hile modunu açar/kapatır
          else if (key == 'tab') {
            setState(() => _showAnswer = !_showAnswer);
          }
          // Harf girişi sadece oyun devam ediyorsa çalışır
          else if (RegExp(r'^[a-z]$').hasMatch(key)) {
            _handleInput(key);
          }
        }
      },
      child: Scaffold(
        backgroundColor: Colors.white,
        body: Stack(
          children: [
            // Bilgilendirme Metinleri (Üstte Sabit)
            Positioned(
              top: 20,
              left: 20,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Text("Hangman Game", style: TextStyle(color: Colors.black, fontSize: 24, fontWeight: FontWeight.bold)),
                  // const SizedBox(height: 5),
                  Text("Teacher Mahammed Khan", style: TextStyle(color: Colors.black54, fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 20),
                  Text("Press [SPACE] for a New Game", style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold)),
                  Text("Press [TAB] for Cheating", style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold)),
                ],
              ),
            ),

            Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // --- 1. HANGMAN DRAWING ---
                  SizedBox(
                    height: 250,
                    child: _errorCount > 0
                        ? SvgPicture.asset(
                      'assets/images/hangman_$_errorCount.svg',
                    )
                        : Icon(Icons.park, size: 100, color: Colors.green[50]),
                  ),
                  const SizedBox(height: 50),

                  // --- 2. WORD DISPLAY ---
                  Wrap(
                    spacing: 12,
                    alignment: WrapAlignment.center,
                    children: _word.split('').map((char) {
                      bool isVisible = _guessedLetters.contains(char) || isGameOver;
                      return Container(
                        width: 45,
                        height: 60,
                        decoration: const BoxDecoration(
                          border: Border(bottom: BorderSide(width: 4, color: Colors.black)),
                        ),
                        child: Center(
                          child: Text(
                            isVisible ? char : "",
                            style: TextStyle(
                              fontSize: 40,
                              fontWeight: FontWeight.bold,
                              color: !isVisible && isGameOver ? Colors.red : Colors.black, // Fail durumunda eksik harfler kırmızı
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 40),

                  // --- 3. WRONG GUESSES ---
                  Text(
                    "Wrong Letters: ${_guessedLetters.where((l) => !_word.contains(l)).join(', ')}",
                    style: const TextStyle(color: Colors.red, fontSize: 20, fontWeight: FontWeight.w500),
                  ),
                ],
              ),
            ),

            // --- CHEAT MODE (TAB) ---
            if (_showAnswer)
              Positioned(
                top: 180,
                left: 20,
                child: Container(
                  padding: const EdgeInsets.all(8),
                  color: Colors.yellow[100],
                  child: Text("HINT: $_word", style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.orange)),
                ),
              ),

            // --- END GAME OVERLAYS ---
            if (isGameOver) _buildEndOverlay("GAME OVER", Colors.red, "Correct Answer: $_word"),
            if (isGameWon) _buildEndOverlay("YOU WIN!", Colors.green, "Well done! Press SPACE for next."),
          ],
        ),
      ),
    );
  }

  Widget _buildEndOverlay(String title, Color color, String subTitle) {
    return Positioned.fill(
      child: Container(
        color: Colors.black.withOpacity(0.9),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(title, style: TextStyle(color: color, fontSize: 60, fontWeight: FontWeight.bold)),
            const SizedBox(height: 20),
            Text(subTitle, style: const TextStyle(color: Colors.white, fontSize: 32)),
            const SizedBox(height: 50),
            const Text("Press [SPACE] to restart", style: TextStyle(color: Colors.white54, fontSize: 20)),
          ],
        ),
      ),
    );
  }
}