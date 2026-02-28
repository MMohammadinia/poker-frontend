import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

void main() {
  runApp(PokerApp());
}

class PokerApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Poker API Frontend',
      home: PokerHomePage(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class PokerHomePage extends StatefulWidget {
  @override
  _PokerHomePageState createState() => _PokerHomePageState();
}

class _PokerHomePageState extends State<PokerHomePage> {
  final _controllerCards = TextEditingController();
  final _controllerP1 = TextEditingController();
  final _controllerP2 = TextEditingController();
  final _controllerBoard = TextEditingController();
  final _controllerPlayers = TextEditingController(text: '2');
  final _controllerSims = TextEditingController(text: '5000');

  String _result = '';

  final String backendUrl = 'https://poker-api-1x3z.onrender.com';

  Future<void> evaluateHand() async {
    final cards = _controllerCards.text.split(',');
    final response = await http.post(
      Uri.parse('$backendUrl/evaluate'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'cards': cards}),
    );
    setState(() {
      _result = response.body;
    });
  }

  Future<void> compareHands() async {
    final p1 = _controllerP1.text.split(',');
    final p2 = _controllerP2.text.split(',');
    final board = _controllerBoard.text.split(',');
    final response = await http.post(
      Uri.parse('$backendUrl/compare'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'player1': p1, 'player2': p2, 'board': board}),
    );
    setState(() {
      _result = response.body;
    });
  }

  Future<void> probability() async {
    final player = _controllerP1.text.split(',');
    final board = _controllerBoard.text.split(',');
    final players = int.tryParse(_controllerPlayers.text) ?? 2;
    final sims = int.tryParse(_controllerSims.text) ?? 5000;

    final response = await http.post(
      Uri.parse('$backendUrl/probability'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'player': player,
        'board': board,
        'players': players,
        'simulations': sims,
      }),
    );
    setState(() {
      _result = response.body;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Poker API Frontend')),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(controller: _controllerCards, decoration: InputDecoration(labelText: 'Evaluate cards (HA,H7,...)')),
            ElevatedButton(onPressed: evaluateHand, child: Text('Evaluate Hand')),
            Divider(),
            TextField(controller: _controllerP1, decoration: InputDecoration(labelText: 'Player 1 cards (HA,H7,...)')),
            TextField(controller: _controllerP2, decoration: InputDecoration(labelText: 'Player 2 cards (C2,D3,...)')),
            TextField(controller: _controllerBoard, decoration: InputDecoration(labelText: 'Board cards (HQ,HJ,...)')),
            ElevatedButton(onPressed: compareHands, child: Text('Compare Hands')),
            Divider(),
            TextField(controller: _controllerPlayers, decoration: InputDecoration(labelText: 'Number of players')),
            TextField(controller: _controllerSims, decoration: InputDecoration(labelText: 'Number of simulations')),
            ElevatedButton(onPressed: probability, child: Text('Calculate Probability')),
            Divider(),
            Text('Result:', style: TextStyle(fontWeight: FontWeight.bold)),
            SizedBox(height: 10),
            Text(_result),
          ],
        ),
      ),
    );
  }
}