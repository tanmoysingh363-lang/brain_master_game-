import 'dart:async';
import 'package:flutter/material.dart';

void main() {
  runApp(const MemoryGameApp());
}

class MemoryGameApp extends StatelessWidget {
  const MemoryGameApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Brain Flip Game',
      theme: ThemeData(
        primarySwatch: Colors.deepPurple,
        useMaterial3: true,
      ),
      home: const GameScreen(),
    );
  }
}

class GameScreen extends StatefulWidget {
  const GameScreen({super.key});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  final List<String> _emojis = [
    '🐶', '🐶', '🐱', '🐱',
    '🦊', '🦊', '🦁', '🦁',
    '🐯', '🐯', '🐸', '🐸',
  ];

  List<bool> _cardFlips = [];
  int? _previousIndex;
  bool _isProcessing = false;
  int _score = 0;

  @override
  void initState() {
    super.initState();
    _startNewGame();
  }

  void _startNewGame() {
    setState(() {
      _emojis.shuffle();
      _cardFlips = List.generate(_emojis.length, (index) => false);
      _previousIndex = null;
      _score = 0;
    });
  }

  void _onCardClick(int index) {
    if (_isProcessing || _cardFlips[index]) return;

    setState(() {
      _cardFlips[index] = true;
    });

    if (_previousIndex == null) {
      _previousIndex = index;
    } else {
      if (_emojis[_previousIndex!] == _emojis[index]) {
        _score += 10;
        _previousIndex = null;
        _checkWin();
      } else {
        _isProcessing = true;
        Timer(const Duration(milliseconds: 800), () {
          setState(() {
            _cardFlips[_previousIndex!] = false;
            _cardFlips[index] = false;
            _previousIndex = null;
            _isProcessing = false;
          });
        });
      }
    }
  }

  void _checkWin() {
    if (_cardFlips.every((flipped) => flipped)) {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (_) => AlertDialog(
          title: const Text('🎉 অভিনন্দন!'),
          content: Text('আপনি বিজয়ী হয়েছেন!\nআপনার মোট স্কোর: $_score'),
          actions: [
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                _startNewGame();
              },
              child: const Text('আবার খেলুন'),
            )
          ],
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.deepPurple.shade50,
      appBar: AppBar(
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
        title: const Text('Brain Master Game', style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _startNewGame,
            tooltip: 'রিস্টার্ট করুন',
          )
        ],
      ),
      body: Column(
        children: [
          const SizedBox(height: 25),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.deepPurple,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              'Score: $_score',
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white),
            ),
          ),
          const SizedBox(height: 20),
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.all(16),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
              ),
              itemCount: _emojis.length,
              itemBuilder: (context, index) {
                return GestureDetector(
                  onTap: () => _onCardClick(index),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    decoration: BoxDecoration(
                      color: _cardFlips[index] ? Colors.amber.shade400 : Colors.deepPurple,
                      borderRadius: BorderRadius.circular(15),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.15),
                          blurRadius: 5,
                          offset: const Offset(2, 4),
                        )
                      ],
                    ),
                    child: Center(
                      child: Text(
                        _cardFlips[index] ? _emojis[index] : '❓',
                        style: const TextStyle(fontSize: 38),
                      ),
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
}
