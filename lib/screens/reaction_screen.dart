import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class ReactionScreen extends StatefulWidget {
  const ReactionScreen({super.key});
  @override
  State<ReactionScreen> createState() => _ReactionScreenState();
}

class _ReactionScreenState extends State<ReactionScreen> {
  static const _gold = Color(0xFFFFD783);
  final _random = Random();
  String _phase = 'ready'; // ready, wait, go, result
  String _message = 'Appuie sur START';
  DateTime? _goTime;
  int? _ms;
  Timer? _timer;
  final List<int> _scores = [];

  void _start() {
    _timer?.cancel();
    setState(() {
      _phase = 'wait';
      _message = 'Attends le vert…';
      _ms = null;
    });
    final delay = 1500 + _random.nextInt(3000);
    _timer = Timer(Duration(milliseconds: delay), () {
      if (!mounted) return;
      setState(() {
        _phase = 'go';
        _message = 'TAPE !';
        _goTime = DateTime.now();
      });
    });
  }

  void _tap() {
    if (_phase == 'wait') {
      _timer?.cancel();
      setState(() {
        _phase = 'result';
        _message = 'Trop tôt !';
        _ms = null;
      });
      return;
    }
    if (_phase == 'go' && _goTime != null) {
      final ms = DateTime.now().difference(_goTime!).inMilliseconds;
      _scores.add(ms);
      setState(() {
        _phase = 'result';
        _ms = ms;
        _message = ms < 200 ? 'Éclair ! ${ms} ms' : ms < 350 ? 'Rapide ! ${ms} ms' : '${ms} ms';
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    Color bg;
    switch (_phase) {
      case 'wait': bg = const Color(0xFFB71C1C); break;
      case 'go': bg = const Color(0xFF1B5E20); break;
      default: bg = const Color(0xFF0A0D14);
    }
    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        title: Text('RÉACTION', style: GoogleFonts.cinzel(color: _gold, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.black26,
      ),
      body: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _phase == 'wait' || _phase == 'go' ? _tap : null,
        child: SafeArea(
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(_message, style: TextStyle(color: _gold, fontSize: 28, fontWeight: FontWeight.bold), textAlign: TextAlign.center),
                if (_scores.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  Text('Meilleur : ${_scores.reduce((a, b) => a < b ? a : b)} ms', style: const TextStyle(color: Colors.white70)),
                ],
                const SizedBox(height: 40),
                if (_phase == 'ready' || _phase == 'result')
                  FilledButton(
                    onPressed: _start,
                    style: FilledButton.styleFrom(backgroundColor: _gold, foregroundColor: Colors.black, padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 16)),
                    child: Text(_phase == 'ready' ? 'START' : 'RECOMMENCER', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
