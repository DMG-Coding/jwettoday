import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:math';

void main() => runApp(MaterialApp(home: HangmanGame()));

class HangmanGame extends StatefulWidget {
  @override
  _HangmanGameState createState() => _HangmanGameState();
}

class _HangmanGameState extends State<HangmanGame> {
  final words = [
    {'word': 'BONJOU', 'hint': 'Se yon mo ki itilize pou salye moun'},
    {'word': 'AYITI', 'hint': 'Non peyi nou an'},
    {'word': 'SOLEY', 'hint': 'Li klere nan syèl la'},
    {'word': 'LANMÈ', 'hint': 'Gen anpil dlo ladan l'},
    {'word': 'MANJE', 'hint': 'Ou fè sa pou w pa grangou'},
  ];

  String word = '', hint = '';
  List<String> guessed = [];
  int chances = 5;
  
  @override
  void initState() {
    super.initState();
    _newGame();
  }

  void _newGame() {
    var selected = words[Random().nextInt(words.length)];
    setState(() {
      word = selected['word']!;
      hint = selected['hint']!;
      guessed = [];
      chances = 5;
    });
  }

  String _display() {
    String display = '';
    for (int i = 0; i < word.length; i++) {
      display += guessed.contains(word[i]) ? word[i] + ' ' : '* ';
    }
    return display;
  }

  void _guess(String letter) {
    if (guessed.contains(letter)) return;
    setState(() {
      guessed.add(letter);
      if (!word.contains(letter)) chances--;
    });

    if (_won()) {
      _result(true);
    } else if (chances == 0) {
      _result(false);
    }
  }

  bool _won() {
    for (int i = 0; i < word.length; i++) {
      if (!guessed.contains(word[i])) return false;
    }
    return true;
  }

  void _result(bool won) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ResultScreen(won: won, word: word, onRestart: () {
          Navigator.pop(context);
          _newGame();
        }),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('jwet'),
        backgroundColor: Colors.purple,
        actions: [
          Padding(
            padding: EdgeInsets.only(right: 20),
            child: Row(
              children: [
                Text('$chances ', style: TextStyle(fontSize: 20)),
                Icon(Icons.star, color: Colors.yellow),
              ],
            ),
          ),
        ],
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.purple[100]!, Colors.blue[100]!, Colors.pink[100]!],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            Text(_display(), style: TextStyle(fontSize: 36, fontWeight: FontWeight.bold)),
            Text(hint, textAlign: TextAlign.center, style: TextStyle(fontSize: 18)),
            _keyboard(),
          ],
        ),
      ),
    );
  }

  Widget _keyboard() {
    List<List<String>> keys = [
      ['Q', 'W', 'E', 'R', 'T', 'Y', 'U', 'I', 'O', 'P'],
      ['A', 'S', 'D', 'F', 'G', 'H', 'J', 'K', 'L'],
      ['Z', 'X', 'C', 'V', 'B', 'N', 'M'],
    ];

    return Container(
      padding: EdgeInsets.all(10),
      color: Colors.grey[300],
      child: Column(
        children: [
          ...keys.take(2).map((row) => Padding(
            padding: EdgeInsets.symmetric(vertical: 3),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: row.map((l) => _key(l)).toList(),
            ),
          )),
          Padding(
            padding: EdgeInsets.symmetric(vertical: 3),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _specialKey(Icons.arrow_upward),
                ...keys[2].map((l) => _key(l)),
                _specialKey(Icons.backspace_outlined),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _key(String letter) {
    bool isGuessed = guessed.contains(letter);
    bool isCorrect = word.contains(letter);
    
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 2),
      child: InkWell(
        onTap: isGuessed ? null : () => _guess(letter),
        child: Container(
          width: 32,
          height: 42,
          decoration: BoxDecoration(
            color: isGuessed ? (isCorrect ? Colors.green[300] : Colors.red[300]) : Colors.white,
            borderRadius: BorderRadius.circular(5),
            border: Border.all(color: Colors.grey[400]!),
          ),
          child: Center(
            child: Text(letter, style: TextStyle(fontSize: 18, color: isGuessed ? Colors.white : Colors.black87)),
          ),
        ),
      ),
    );
  }

  Widget _specialKey(IconData icon) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 2),
      child: Container(
        width: 42,
        height: 42,
        decoration: BoxDecoration(
          color: Colors.grey[400],
          borderRadius: BorderRadius.circular(5),
          border: Border.all(color: Colors.grey[500]!),
        ),
        child: Icon(icon, size: 20),
      ),
    );
  }
}

class ResultScreen extends StatelessWidget {
  final bool won;
  final String word;
  final VoidCallback onRestart;

  ResultScreen({required this.won, required this.word, required this.onRestart});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: won ? [Colors.green[200]!, Colors.green[100]!] : [Colors.red[200]!, Colors.red[100]!],
          ),
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(won ? Icons.emoji_events : Icons.sentiment_dissatisfied, size: 100, color: won ? Colors.green : Colors.red),
              SizedBox(height: 20),
              Text(won ? 'Genyen' : 'Pèdi', style: TextStyle(fontSize: 48, fontWeight: FontWeight.bold)),
              SizedBox(height: 10),
              Text(won ? 'FELISITASYON!' : 'ESEYE ANKÒ!', style: TextStyle(fontSize: 32)),
              SizedBox(height: 20),
              Text('Mo a te: $word', style: TextStyle(fontSize: 24)),
              SizedBox(height: 40),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  ElevatedButton(onPressed: onRestart, child: Text('Rejwe', style: TextStyle(fontSize: 20))),
                  SizedBox(width: 20),
                  ElevatedButton(
                    onPressed: () {
                      showDialog(
                        context: context,
                        builder: (context) => AlertDialog(
                          title: Text('O REVWA', textAlign: TextAlign.center, style: TextStyle(fontSize: 24)),
                          actions: [
                            TextButton(
                              onPressed: () => SystemNavigator.pop(),
                              child: Text('Al_dodo_baz'),
                            ),
                          ],
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.grey),
                    child: Text('Kite', style: TextStyle(fontSize: 20)),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}