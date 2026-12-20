import 'dart:math';
import 'package:flutter/material.dart';

class QwixxScreen extends StatefulWidget {
  const QwixxScreen({super.key});
  @override
  State<QwixxScreen> createState() => _QwixxScreenState();
}

class _QwixxScreenState extends State<QwixxScreen> {
  final Random _random = Random();
  static const List<int> _red = [2,3,4,5,6,7,8,9,10,11,12];
  static const List<int> _green = [12,11,10,9,8,7,6,5,4,3,2];
  static const List<String> _names = ['Rouge','Jaune','Vert','Bleu'];
  static const List<Color> _colors = [Color(0xFFE64B4B),Color(0xFFE8C94A),Color(0xFF42A66B),Color(0xFF4389D6)];
  final List<Set<int>> _marked = List.generate(4, (_) => <int>{});
  final List<bool> _locked = List.filled(4, false);
  final Set<int> _markedThisTurn = <int>{};
  final List<int> _dice = List.filled(6, 1);
  int _penalties = 0;
  bool _rolled = false;
  bool _whiteDone = false;
  bool _madeMark = false;
  bool _finished = false;
  String _message = 'Lance les six dés pour commencer.';

  int get _whiteSum => _dice[0] + _dice[1];
  int get _score => _marked.fold<int>(0, (sum, row) => sum + row.length * (row.length - 1) ~/ 2) - _penalties * 5;
  int get _lockedCount => _locked.where((v) => v).length;
  List<int> _rowValues(int row) => row < 2 ? _red : _green;

  bool _canMark(int row, int value) {
    if (_locked[row] || _marked[row].contains(value)) return false;
    if (_rolled && _markedThisTurn.contains(row)) return false;
    final values = _rowValues(row);
    if (value == values.last && _marked[row].length < 5) return false;
    final last = values.where(_marked[row].contains).lastOrNull;
    if (last == null) return true;
    return row < 2 ? value > last : value < last;
  }

  List<(int,int)> _whiteOptions() {
    final result = <(int,int)>[];
    for (var row=0; row<4; row++) {
      if (_canMark(row, _whiteSum)) result.add((row,_whiteSum));
    }
    return result;
  }

  List<(int,int)> _colorOptions() {
    final result = <(int,int)>[];
    for (var row=0; row<4; row++) {
      final colorDie = _dice[row + 2];
      for (final white in [_dice[0],_dice[1]]) {
        final value = white + colorDie;
        if (_canMark(row,value) && !result.contains((row,value))) result.add((row,value));
      }
    }
    return result;
  }

  void _roll() {
    if (_finished || _rolled) return;
    setState(() {
      for (var i=0;i<6;i++) { _dice[i] = _random.nextInt(6)+1; }
      _rolled = true; _whiteDone = false; _madeMark = false; _markedThisTurn.clear();
      _message = 'Choisis d’abord la somme des deux dés blancs, ou passe cette étape.';
    });
  }

  void _mark(int row, int value, {required bool white}) {
    if (!_rolled || _finished || !_canMark(row,value)) return;
    setState(() {
      _marked[row].add(value);
      _markedThisTurn.add(row);
      _madeMark = true;
      _lockRow(row);
      if (white) {
        _whiteDone = true;
        _message = 'Case cochée. Tu peux maintenant choisir un dé blanc + le dé de couleur, ou terminer le tour.';
      } else {
        _finishTurn('Case cochée. Tour terminé.');
      }
      _checkEnd();
    });
  }

  void _skipWhite() {
    if (!_rolled || _whiteDone || _finished) return;
    setState(() { _whiteDone = true; _message = 'Étape blanche passée. Choisis une somme blanc + couleur, ou termine le tour.'; });
  }

  void _finishTurn([String message = 'Tour terminé.']) {
    if (!_madeMark) _penalties++;
    _rolled = false; _whiteDone = false; _madeMark = false; _markedThisTurn.clear(); _message = message;
    _checkEnd();
  }

  void _checkEnd() {
    if (_lockedCount >= 2 || _penalties >= 4) {
      _finished = true;
      _message = 'Partie terminée ! Score final : $_score points.';
    }
  }

  void _lockRow(int row) {
    final values = _rowValues(row);
    final last = values.last;
    if (_marked[row].contains(last) && _marked[row].length >= 6) _locked[row] = true;
  }

  void _reset() {
    setState(() {
      for (final row in _marked) { row.clear(); }
      for (var i=0;i<4;i++) { _locked[i] = false; }
      _penalties=0; _rolled=false; _whiteDone=false; _madeMark=false; _markedThisTurn.clear(); _finished=false;
      _message='Nouvelle partie. Lance les six dés !';
    });
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: const Color(0xFF0B111B),
    appBar: AppBar(title: const Text('QWIXX',style: TextStyle(fontWeight: FontWeight.w900,letterSpacing:2)),backgroundColor: const Color(0xFF111B2A)),
    body: SafeArea(child: Column(children: [
      Padding(padding: const EdgeInsets.fromLTRB(16,14,16,8),child: Column(children: [
        Text(_message,textAlign: TextAlign.center,style: const TextStyle(color: Color(0xFFFFD783),fontWeight: FontWeight.bold)),
        const SizedBox(height:8),
        Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly,children: [Text('SCORE  $_score',style: const TextStyle(color:Colors.white,fontWeight:FontWeight.bold)),Text('PÉNALITÉS  $_penalties / 4',style: const TextStyle(color:Colors.white70))]),
      ])),
      _dicePanel(),
      if (_rolled && !_whiteDone) Padding(padding: const EdgeInsets.symmetric(horizontal:12),child: Wrap(spacing:6,runSpacing:6,alignment:WrapAlignment.center,children: [
        ..._whiteOptions().map((o)=>_optionButton(o.$1,o.$2,true)),
        OutlinedButton(onPressed:_skipWhite,child:const Text('PASSER LES BLANCS')),
      ])),
      if (_rolled && _whiteDone) Padding(padding: const EdgeInsets.symmetric(horizontal:12),child: Wrap(spacing:6,runSpacing:6,alignment:WrapAlignment.center,children: [
        ..._colorOptions().map((o)=>_optionButton(o.$1,o.$2,false)),
        OutlinedButton(onPressed:()=>setState(()=>_finishTurn()),child:const Text('TERMINER LE TOUR')),
      ])),
      const SizedBox(height:8),
      Expanded(child: ListView(padding:const EdgeInsets.fromLTRB(12,4,12,12),children:List.generate(4,(row)=>_rowWidget(row)))),
      Padding(padding:const EdgeInsets.fromLTRB(16,4,16,14),child:Row(children:[
        Expanded(child:FilledButton.icon(onPressed:!_rolled&&!_finished?_roll:null,icon:const Icon(Icons.casino),label:const Text('LANCER LES DÉS'),style:FilledButton.styleFrom(backgroundColor:const Color(0xFFFFD783),foregroundColor:Colors.black,padding:const EdgeInsets.symmetric(vertical:14)))),
        const SizedBox(width:10),IconButton(onPressed:_reset,icon:const Icon(Icons.refresh,color:Color(0xFFFFD783)),tooltip:'Nouvelle partie'),
      ])),
    ])),
  );

  Widget _dicePanel() => Padding(padding:const EdgeInsets.all(12),child:Row(mainAxisAlignment:MainAxisAlignment.center,children:List.generate(6,(i){
    final color = i<2 ? Colors.white : _colors[i-2];
    return Container(width:42,height:46,margin:const EdgeInsets.all(3),decoration:BoxDecoration(color:color,borderRadius:BorderRadius.circular(9),boxShadow:const [BoxShadow(color:Colors.black45,blurRadius:4,offset:Offset(1,2))]),child:Center(child:Text('${_dice[i]}',style:TextStyle(color:i<2?Colors.black:Colors.white,fontSize:23,fontWeight:FontWeight.w900))));
  })));

  Widget _optionButton(int row,int value,bool white) => FilledButton(
    onPressed:()=>_mark(row,value,white:white),
    style:FilledButton.styleFrom(backgroundColor:_colors[row],foregroundColor:row==1?Colors.black:Colors.white,padding:const EdgeInsets.symmetric(horizontal:10,vertical:8)),
    child:Text('${_names[row]} $value'),
  );

  Widget _rowWidget(int row) {
    final values = _rowValues(row);
    return Container(margin:const EdgeInsets.symmetric(vertical:5),padding:const EdgeInsets.all(9),decoration:BoxDecoration(color:_colors[row].withOpacity(.12),borderRadius:BorderRadius.circular(13),border:Border.all(color:_colors[row].withOpacity(.55))),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
      Row(children:[Expanded(child:Text(_names[row].toUpperCase(),style:TextStyle(color:_colors[row],fontWeight:FontWeight.w900,letterSpacing:1.2))),Text('${_marked[row].length*( _marked[row].length-1)~/2} pts',style:const TextStyle(color:Colors.white70)),if(_locked[row])const Padding(padding:EdgeInsets.only(left:6),child:Icon(Icons.lock,color:Colors.white70,size:16))]),
      const SizedBox(height:7),
      Wrap(spacing:4,runSpacing:4,children:values.map((v){final marked=_marked[row].contains(v);return Container(width:27,height:32,decoration:BoxDecoration(color:marked?_colors[row]:const Color(0xFF172437),borderRadius:BorderRadius.circular(6),border:Border.all(color:_colors[row].withOpacity(.7))),child:Center(child:Text(marked?'✓':'$v',style:TextStyle(color:marked?(row==1?Colors.black:Colors.white):Colors.white,fontWeight:FontWeight.bold,fontSize:12))));}).toList()),
    ]));
  }
}

extension _LastOrNull<T> on Iterable<T> {
  T? get lastOrNull => isEmpty ? null : last;
}
