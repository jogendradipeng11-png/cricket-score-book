import 'package:flutter/material.dart';

enum BallType { normal, wide, noBall, legBye, bye, wicket }

class Ball {
  final int runs;
  final BallType type;
  final String batsman;
  final String bowler;

  Ball({
    required this.runs,
    required this.type,
    required this.batsman,
    required this.bowler,
  });
}

class Player {
  final String name;
  int runs = 0;
  int ballsFaced = 0;
  int wicketsTaken = 0;

  Player(this.name);
}

class Team {
  final String name;
  final List<Player> players;

  Team(this.name, this.players);
}

class Innings {
  final Team battingTeam;
  final Team bowlingTeam;
  int runs = 0;
  int wickets = 0;
  int oversPlayed = 0;
  int ballsInOver = 0;
  List<Ball> balls = [];

  Innings(this.battingTeam, this.bowlingTeam);

  void addBall(Ball ball) {
    if (ball.type != BallType.wide && ball.type != BallType.noBall) {
      ballsInOver++;
    }
    
    runs += ball.runs;
    
    if (ball.type == BallType.wide || ball.type == BallType.noBall) {
      runs += 1;
    }

    if (ball.type == BallType.wicket) {
      wickets++;
    }

    if (ballsInOver >= 6) {
      oversPlayed++;
      ballsInOver = 0;
    }

    balls.add(ball);
  }
}

class Match {
  final Team teamA;
  final Team teamB;
  final int oversPerInnings;
  final DateTime date;
  final List<Innings> innings;

  Match(this.teamA, this.teamB, this.oversPerInnings, this.date)
      : innings = [
          Innings(teamA, teamB),
          Innings(teamB, teamA),
        ];
}

class CricketScoreModel extends ChangeNotifier {
  List<Match> matchHistory = [];
  Match? currentMatch;
  int _currentInningsIndex = 0;
  bool _isDarkTheme = false;

  ThemeMode get themeMode => _isDarkTheme ? ThemeMode.dark : ThemeMode.light;

  void toggleTheme(bool value) {
    _isDarkTheme = value;
    notifyListeners();
  }

  void startMatch(Team a, Team b, int overs) {
    currentMatch = Match(a, b, overs, DateTime.now());
    _currentInningsIndex = 0;
    notifyListeners();
  }

  void addBall(Ball ball) {
    if (currentMatch != null) {
      currentMatch!.innings[_currentInningsIndex].addBall(ball);
      notifyListeners();
    }
  }

  void switchInnings() {
    if (_currentInningsIndex == 0) {
      _currentInningsIndex = 1;
    } else {
      matchHistory.add(currentMatch!);
      currentMatch = null;
    }
    notifyListeners();
  }
}