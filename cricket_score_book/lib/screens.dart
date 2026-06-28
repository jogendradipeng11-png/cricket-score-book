import 'package:flutter/material.dart';
import 'widgets.dart';
import 'models.dart';
import 'package:provider/provider.dart';

// Home Screen with Bottom Navigation
class HomeScreen extends StatefulWidget {
  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;

  final List<Widget> _screens = [
    LiveScoringScreen(),
    ScorecardScreen(),
    PlayerStatsScreen(),
    MatchHistoryScreen(),
    SettingsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Cricket Score Book'),
        backgroundColor: Color(0xFF4CAF50),
      ),
      body: _screens[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
        selectedItemColor: Color(0xFF4CAF50),
        items: [
          BottomNavigationBarItem(icon: Icon(Icons.sports_cricket), label: 'Live'),
          BottomNavigationBarItem(icon: Icon(Icons.scoreboard), label: 'Scorecard'),
          BottomNavigationBarItem(icon: Icon(Icons.bar_chart), label: 'Stats'),
          BottomNavigationBarItem(icon: Icon(Icons.history), label: 'History'),
          BottomNavigationBarItem(icon: Icon(Icons.settings), label: 'Settings'),
        ],
      ),
      floatingActionButton: _currentIndex == 0
          ? FloatingActionButton(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => MatchSetupScreen()),
              ),
              backgroundColor: Color(0xFF4CAF50),
              child: Icon(Icons.add),
            )
          : null,
    );
  }
}

// Match Setup Screen
class MatchSetupScreen extends StatefulWidget {
  @override
  _MatchSetupScreenState createState() => _MatchSetupScreenState();
}

class _MatchSetupScreenState extends State<MatchSetupScreen> {
  TextEditingController _teamAName = TextEditingController();
  TextEditingController _teamBName = TextEditingController();
  int _overs = 20;
  List<String> teamAPlayers = [];
  List<String> teamBPlayers = [];

  void addPlayer(bool isTeamA) {
    TextEditingController _controller = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Add Player'),
        content: TextField(
          controller: _controller,
          decoration: InputDecoration(hintText: 'Player Name'),
        ),
        actions: [
          TextButton(
            onPressed: () {
              if (_controller.text.isNotEmpty) {
                setState(() {
                  if (isTeamA) {
                    teamAPlayers.add(_controller.text);
                  } else {
                    teamBPlayers.add(_controller.text);
                  }
                });
              }
              Navigator.pop(context);
            },
            child: Text('Add'),
          )
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Match Setup'),
        backgroundColor: Color(0xFF4CAF50),
      ),
      body: Padding(
        padding: EdgeInsets.all(16),
        child: ListView(
          children: [
            TextField(
              controller: _teamAName,
              decoration: InputDecoration(
                labelText: 'Team A Name',
                border: OutlineInputBorder(),
              ),
            ),
            SizedBox(height: 10),
            Wrap(
              spacing: 8,
              children: [
                ...teamAPlayers.map((p) => Chip(label: Text(p))).toList(),
                ActionChip(
                  label: Icon(Icons.add, size: 20),
                  onPressed: () => addPlayer(true),
                )
              ],
            ),
            SizedBox(height: 20),
            TextField(
              controller: _teamBName,
              decoration: InputDecoration(
                labelText: 'Team B Name',
                border: OutlineInputBorder(),
              ),
            ),
            SizedBox(height: 10),
            Wrap(
              spacing: 8,
              children: [
                ...teamBPlayers.map((p) => Chip(label: Text(p))).toList(),
                ActionChip(
                  label: Icon(Icons.add, size: 20),
                  onPressed: () => addPlayer(false),
                )
              ],
            ),
            SizedBox(height: 20),
            Text('Overs: $_overs', style: TextStyle(fontSize: 18)),
            Slider(
              value: _overs.toDouble(),
              min: 1,
              max: 50,
              divisions: 49,
              activeColor: Color(0xFF4CAF50),
              onChanged: (v) => setState(() => _overs = v.toInt()),
            ),
            SizedBox(height: 30),
            ElevatedButton(
              onPressed: () {
                Team teamA = Team(
                  _teamAName.text.isEmpty ? 'Team A' : _teamAName.text,
                  teamAPlayers.isEmpty ? [Player('Player 1'), Player('Player 2')] : teamAPlayers.map((e) => Player(e)).toList(),
                );
                Team teamB = Team(
                  _teamBName.text.isEmpty ? 'Team B' : _teamBName.text,
                  teamBPlayers.isEmpty ? [Player('Player 1'), Player('Player 2')] : teamBPlayers.map((e) => Player(e)).toList(),
                );
                context.read<CricketScoreModel>().startMatch(teamA, teamB, _overs);
                Navigator.pop(context);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Color(0xFF4CAF50),
                padding: EdgeInsets.all(16),
              ),
              child: Text('Start Match', style: TextStyle(fontSize: 18)),
            ),
          ],
        ),
      ),
    );
  }
}

// Live Scoring Screen
class LiveScoringScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final model = context.watch<CricketScoreModel>();
    final innings = model.currentMatch?.innings[0];

    return Scaffold(
      body: model.currentMatch == null
          ? Center(
              child: Text('No match in progress\nTap + to start', textAlign: TextAlign.center),
            )
          : Column(
              children: [
                ScoreDisplay(innings!),
                Padding(
                  padding: EdgeInsets.all(16),
                  child: Text(
                    '${model.currentMatch!.teamA.name} vs ${model.currentMatch!.teamB.name}',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                ),
                Expanded(
                  child: GridView.count(
                    crossAxisCount: 3,
                    padding: EdgeInsets.all(20),
                    mainAxisSpacing: 15,
                    crossAxisSpacing: 15,
                    children: [
                      for (var i = 0; i <= 6; i++)
                        RunButton(
                          run: i,
                          onPressed: (runs) {
                            model.addBall(Ball(
                              runs: runs,
                              type: BallType.normal,
                              batsman: "Batsman",
                              bowler: "Bowler",
                            ));
                          },
                        ),
                    ],
                  ),
                ),
                Padding(
                  padding: EdgeInsets.all(16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      ElevatedButton.icon(
                        onPressed: () => model.addBall(Ball(
                          runs: 0,
                          type: BallType.wide,
                          batsman: "Batsman",
                          bowler: "Bowler",
                        )),
                        icon: Icon(Icons.warning),
                        label: Text("Wide"),
                        style: ElevatedButton.styleFrom(backgroundColor: Color(0xFF2196F3)),
                      ),
                      ElevatedButton.icon(
                        onPressed: () => model.addBall(Ball(
                          runs: 0,
                          type: BallType.noBall,
                          batsman: "Batsman",
                  bowler: "Bowler",
                        )),
                        icon: Icon(Icons.bubble_chart),
                        label: Text("No Ball"),
                        style: ElevatedButton.styleFrom(backgroundColor: Color(0xFF2196F3)),
                      ),
                      ElevatedButton.icon(
                        onPressed: () => model.addBall(Ball(
                          runs: 0,
                          type: BallType.wicket,
                          batsman: "Batsman",
                          bowler: "Bowler",
                        )),
                        icon: Icon(Icons.sports_cricket),
                        label: Text("Wicket"),
                        style: ElevatedButton.styleFrom(backgroundColor: Color(0xFFF44336)),
                      ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}

// Scorecard Screen
class ScorecardScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final model = context.watch<CricketScoreModel>();
    final match = model.currentMatch;

    return Scaffold(
      body: match == null
          ? Center(child: Text('No match in progress'))
          : DefaultTabController(
              length: 2,
              child: Column(
                children: [
                  TabBar(
                    tabs: [
                      Tab(text: match.teamA.name),
                      Tab(text: match.teamB.name),
                    ],
                  ),
                  Expanded(
                    child: TabBarView(
                      children: [
                        ListView(
                          children: [
                            Padding(
                              padding: EdgeInsets.all(16),
                              child: Text(
                                '${match.teamA.name}: ${match.innings[0].runs}/${match.innings[0].wickets} in ${match.innings[0].oversPlayed}.${match.innings[0].ballsInOver} overs',
                                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                              ),
                            ),
                            ...match.innings[0].battingTeam.players.map((p) => PlayerCard(p)).toList(),
                          ],
                        ),
                        ListView(
                          children: [
                            Padding(
                              padding: EdgeInsets.all(16),
                              child: Text(
                                '${match.teamB.name}: ${match.innings[1].runs}/${match.innings[1].wickets} in ${match.innings[1].oversPlayed}.${match.innings[1].ballsInOver} overs',
                                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                              ),
                            ),
                            ...match.innings[1].battingTeam.players.map((p) => PlayerCard(p)).toList(),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}

// Player Stats Screen
class PlayerStatsScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final model = context.watch<CricketScoreModel>();
    
    return Scaffold(
      body: ListView(
        children: model.matchHistory
            .expand((match) => match.innings.expand((i) => i.battingTeam.players))
            .map((p) => PlayerCard(p, showWickets: false))
            .toSet()
            .toList(),
      ),
    );
  }
}

// Match History Screen
class MatchHistoryScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final model = context.watch<CricketScoreModel>();
    
    return Scaffold(
      body: model.matchHistory.isEmpty
          ? Center(child: Text('No completed matches'))
          : ListView.builder(
              itemCount: model.matchHistory.length,
              itemBuilder: (context, index) {
                final match = model.matchHistory[index];
                return Card(
                  margin: EdgeInsets.all(8),
                  child: ListTile(
                    title: Text('${match.teamA.name} vs ${match.teamB.name}'),
                    subtitle: Text('${match.date.day}/${match.date.month}/${match.date.year}'),
                    trailing: Icon(Icons.arrow_forward),
                    onTap: () {
                      // Could show detailed scorecard here
                    },
                  ),
                );
              },
            ),
    );
  }
}

// Settings Screen
class SettingsScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final model = context.watch<CricketScoreModel>();
    return Scaffold(
      body: ListView(
        children: [
          SwitchListTile(
            title: Text('Dark Theme'),
            value: model._isDarkTheme,
            onChanged: (v) => model.toggleTheme(v),
            secondary: Icon(Icons.dark_mode),
          ),
          ListTile(
            title: Text('About'),
            subtitle: Text('Cricket Score Book v1.0'),
            leading: Icon(Icons.info),
          ),
        ],
      ),
    );
  }
}