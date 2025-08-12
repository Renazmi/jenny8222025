import 'package:flutter/material.dart';
import 'dart:math';

class GameScreen extends StatefulWidget {
  const GameScreen({Key? key}) : super(key: key);

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  String _playerChoice = '';
  String _computerChoice = '';
  String _result = '';
  bool _gamePlayed = false;
  int _playerScore = 0;
  int _computerScore = 0;
  int _ties = 0;

  final List<String> _choices = ['Rock', 'Paper', 'Scissors'];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFF9B5A2E),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            children: [
              // Header
              Row(
                children: [
                  IconButton(
                    icon: Icon(Icons.arrow_back, color: Colors.white),
                    onPressed: () => Navigator.pushReplacementNamed(context, '/dashboard'),
                  ),
                  SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Rock, Paper, Scissors',
                          style: TextStyle(
                            fontSize: 24,
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          'Play against the computer',
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              
              SizedBox(height: 32),
              
              // Score board
              Container(
                padding: EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: Colors.white.withOpacity(0.2),
                    width: 1,
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildScoreCard('You', _playerScore, Colors.green),
                    _buildScoreCard('Computer', _computerScore, Colors.red),
                    _buildScoreCard('Ties', _ties, Colors.orange),
                  ],
                ),
              ),
              
              SizedBox(height: 40),
              
              // Result display
              if (_gamePlayed) ...[
                Container(
                  padding: EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: Colors.white.withOpacity(0.2),
                      width: 1,
                    ),
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          _buildChoiceDisplay('You', _playerChoice, Icons.person),
                          Text(
                            'VS',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          _buildChoiceDisplay('Computer', _computerChoice, Icons.computer),
                        ],
                      ),
                      SizedBox(height: 20),
                      Container(
                        padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                        decoration: BoxDecoration(
                          color: _getResultColor(),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          _result,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 40),
              ],
              
              // Choice buttons
              Text(
                'Choose your move:',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _buildChoiceButton('Rock', Icons.sports_martial_arts),
                  _buildChoiceButton('Paper', Icons.pan_tool),
                  _buildChoiceButton('Scissors', Icons.content_cut),
                ],
              ),
              
              SizedBox(height: 40),
              
              // Play button
              SizedBox(
                width: 200,
                height: 50,
                child: ElevatedButton(
                  onPressed: () {
                    _playGame();
                  },
                  child: Text(
                    'Play Game',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              
              SizedBox(height: 20),
              
              // Reset button
              TextButton(
                onPressed: () {
                  _resetGame();
                },
                child: Text(
                  'Reset Scores',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 16,
                  ),
                ),
              ),
              
              SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildScoreCard(String title, int score, Color color) {
    return Column(
      children: [
        Text(
          title,
          style: TextStyle(
            color: Colors.white70,
            fontSize: 14,
          ),
        ),
        SizedBox(height: 8),
        Text(
          '$score',
          style: TextStyle(
            color: color,
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Widget _buildChoiceDisplay(String player, String choice, IconData icon) {
    return Column(
      children: [
        Icon(icon, color: Colors.white, size: 32),
        SizedBox(height: 8),
        Text(
          player,
          style: TextStyle(
            color: Colors.white70,
            fontSize: 14,
          ),
        ),
        SizedBox(height: 4),
        Text(
          choice,
          style: TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Widget _buildChoiceButton(String choice, IconData icon) {
    return GestureDetector(
      onTap: () {
        setState(() {
          _playerChoice = choice;
        });
      },
      child: Container(
        width: 80,
        height: 80,
        decoration: BoxDecoration(
          color: _playerChoice == choice 
              ? Color(0xFFED7B2F) 
              : Colors.white.withOpacity(0.1),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: _playerChoice == choice 
                ? Color(0xFFED7B2F) 
                : Colors.white.withOpacity(0.2),
            width: 2,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              color: Colors.white,
              size: 32,
            ),
            SizedBox(height: 4),
            Text(
              choice,
              style: TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _playGame() {
    if (_playerChoice.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Please select your choice first!'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    final random = Random();
    final computerIndex = random.nextInt(3);
    
    setState(() {
      _computerChoice = _choices[computerIndex];
      _gamePlayed = true;
      
      // Determine result
      final playerIndex = _choices.indexOf(_playerChoice);
      if (playerIndex == computerIndex) {
        _result = 'Tie!';
        _ties++;
      } else if ((playerIndex == 0 && computerIndex == 2) ||
                 (playerIndex == 1 && computerIndex == 0) ||
                 (playerIndex == 2 && computerIndex == 1)) {
        _result = 'You Win!';
        _playerScore++;
      } else {
        _result = 'Computer Wins!';
        _computerScore++;
      }
    });
  }

  void _resetGame() {
    setState(() {
      _playerScore = 0;
      _computerScore = 0;
      _ties = 0;
      _gamePlayed = false;
      _playerChoice = '';
      _computerChoice = '';
      _result = '';
    });
  }

  Color _getResultColor() {
    if (_result == 'You Win!') {
      return Colors.green;
    } else if (_result == 'Computer Wins!') {
      return Colors.red;
    } else {
      return Colors.orange;
    }
  }
} 