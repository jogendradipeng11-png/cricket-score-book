import 'package:flutter/material.dart';

class RunButton extends StatelessWidget {
  final int run;
  final Function(int) onPressed;
  final IconData? icon;

  RunButton({required this.run, required this.onPressed, this.icon});

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: () => onPressed(run),
      style: ElevatedButton.styleFrom(
        padding: EdgeInsets.all(20),
        shape: CircleBorder(),
        backgroundColor: icon != null 
            ? run >= 4 ? Color(0xFFF44336) : Color(0xFF2196F3)
            : run >= 4 ? Color(0xFFF44336) : Color(0xFF4CAF50),
      ),
      child: icon != null 
          ? Icon(icon, color: Colors.white) 
          : Text('$run', style: TextStyle(fontSize: 24, color: Colors.white)),
    );
  }
}

class ScoreDisplay extends StatelessWidget {
  final Innings innings;

  ScoreDisplay(this.innings);

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.all(16),
      child: Padding(
        padding: EdgeInsets.all(20),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            Column(
              children: [
                Text('Runs', style: TextStyle(color: Colors.grey)),
                Text('0', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold))
              ],
            ),
            Column(
              children: [
                Text('Wickets', style: TextStyle(color: Colors.grey)),
                Text('${innings.wickets}', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold))
              ],
            ),
            Column(
              children: [
                Text('Overs', style: TextStyle(color: Colors.grey)),
                Text('${innings.oversPlayed}.${innings.ballsInOver}', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold))
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class PlayerCard extends StatelessWidget {
  final Player player;
  final bool showWickets;

  PlayerCard(this.player, {this.showWickets = false});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: ListTile(
        title: Text(player.name),
        subtitle: Text(showWickets 
            ? 'Wkts: ${player.wicketsTaken}' 
            : 'Runs: ${player.runs} • Balls: ${player.ballsFaced}'),
        trailing: showWickets
            ? null
            : player.ballsFaced > 0
                ? Text('SR: ${(player.runs / player.ballsFaced * 100).toStringAsFixed(1)}')
                : null,
      ),
    );
  }
}