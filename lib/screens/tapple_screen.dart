import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Tapple — jeu de rapidité alphabétique par catégorie (proche Scattegories).
class TappleScreen extends StatefulWidget {
  const TappleScreen({super.key});
  @override
  State<TappleScreen> createState() => _TappleScreenState();
}

class _TappleScreenState extends State<TappleScreen> {
  static const _gold = Color(0xFFFFD783);
  final _random = Random();
  final _categories = [
    'Animal', 'Fruit', 'Pays', 'Métier', 'Couleur', 'Sport',
    'Ville', 'Nourriture', 'Marque', 'Film', 'Prénom', 'Objet',
  ];
  late String category;
  late List<String> letters;
  late List<bool> used;
  int current = 0;
  int score = 0;
  int timeLeft = 60;
  Timer? timer;
  bool running = false;
  final _controller = TextEditingController();
  final List<String> answers = [];

  @override
  void initState() {
    super.initState();
    _reset();
  }

  void _reset() {
    timer?.cancel();
    category = _categories[_random.nextInt(_categories.length)];
    letters = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ'.split('')..shuffle(_random);
    letters = letters.take(10).toList()..sort();
    used = List.filled(letters.length, false);
    current = 0;
    score = 0;
    timeLeft = 60;
    running = false;
    answers.clear();
    _controller.clear();
    setState(() {});
  }

  void _start() {
    running = true;
    timer?.cancel();
    timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() {
        timeLeft--;
        if (timeLeft <= 0) {
          running = false;
          timer?.cancel();
        }
      });
    });
    setState(() {});
  }

  void _submit() {
    if (!running || timeLeft <= 0) return;
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    final letter = letters[current];
    if (!text.toUpperCase().startsWith(letter)) {
      setState(() {});
      return;
    }
    setState(() {
      used[current] = true;
      answers.add('$letter: $text');
      score++;
      _controller.clear();
      final next = used.indexWhere((u) => !u);
      if (next < 0) {
        running = false;
        timer?.cancel();
      } else {
        current = next;
      }
    });
  }

  @override
  void dispose() {
    timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0D14),
      appBar: AppBar(
        title: Text('TAPPLE', style: GoogleFonts.cinzel(color: _gold, fontWeight: FontWeight.bold)),
        backgroundColor: const Color(0xFF10131D),
        actions: [IconButton(icon: const Icon(Icons.refresh, color: _gold), onPressed: _reset)],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Text(category, style: TextStyle(color: _gold, fontSize: 28, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Text('$timeLeft s  •  Score $score', style: const TextStyle(color: Colors.white70)),
              const SizedBox(height: 16),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: List.generate(letters.length, (i) {
                  final active = i == current && running;
                  return Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: used[i]
                          ? const Color(0xFF2E7D32)
                          : active
                              ? _gold
                              : const Color(0xFF1A2030),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.white24),
                    ),
                    child: Center(
                      child: Text(letters[i],
                          style: TextStyle(
                            color: active ? Colors.black : Colors.white,
                            fontWeight: FontWeight.bold,
                          )),
                    ),
                  );
                }),
              ),
              const SizedBox(height: 20),
              if (!running && timeLeft > 0)
                FilledButton(
                  onPressed: _start,
                  style: FilledButton.styleFrom(backgroundColor: _gold, foregroundColor: Colors.black, minimumSize: const Size(double.infinity, 48)),
                  child: const Text('START', style: TextStyle(fontWeight: FontWeight.bold)),
                )
              else if (running) ...[
                Text('Lettre: ${letters[current]}', style: TextStyle(color: _gold, fontSize: 22)),
                const SizedBox(height: 10),
                TextField(
                  controller: _controller,
                  style: const TextStyle(color: Colors.white, fontSize: 18),
                  decoration: InputDecoration(
                    hintText: 'Mot en ${letters[current]}…',
                    hintStyle: const TextStyle(color: Colors.white38),
                    filled: true,
                    fillColor: const Color(0xFF171D2A),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                  ),
                  onSubmitted: (_) => _submit(),
                ),
                const SizedBox(height: 10),
                FilledButton(
                  onPressed: _submit,
                  style: FilledButton.styleFrom(backgroundColor: _gold, foregroundColor: Colors.black, minimumSize: const Size(double.infinity, 44)),
                  child: const Text('VALIDER'),
                ),
              ],
              const SizedBox(height: 12),
              Expanded(
                child: ListView(
                  children: answers.map((a) => Text(a, style: const TextStyle(color: Colors.white54))).toList(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
