import 'package:flutter/material.dart';
import 'package:scorelite/theme.dart';
import 'package:scorelite/models.dart';
import 'package:scorelite/storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Match> _matches = [];
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final matches = await Storage.loadMatches();
    setState(() {
      _matches = matches;
      _loaded = true;
    });
  }

  Future<void> _onNewMatch() async {
    await SharedPreferences.remove('scorelite_active_match');
    Navigator.pushNamed(context, '/new');
  }

  Future<void> _openMatch(BuildContext context, Match match) async {
    await Storage.saveActiveMatch(match);
    Navigator.pushNamed(context, '/scorecard', arguments: match);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ScoreLiteColors.background,
      appBar: AppBar(
        title: const Text('ScoreLite'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _BigButton(
              label: 'New match',
              onTap: _onNewMatch,
            ),
            const SizedBox(height: 20),
            if (!_loaded)
              const CircularProgressIndicator()
            else if (_matches.isEmpty)
              const Text(
                'No saved matches. Create a new match to get started.',
                style: TextStyle(color: ScoreLiteColors.text, fontSize: 16),
              )
            else
              Expanded(
                child: ListView.builder(
                  itemCount: _matches.length,
                  itemBuilder: (context, index) {
                    final m = _matches[index];
                    return _MatchCard(match: m, onTap: () => _openMatch(context, m));
                  },
                ),
              ),
            const SizedBox(height: 8),
            const Padding(
              padding: EdgeInsets.only(bottom: 16),
              child: Text(
                'Developed by Israr',
                style: TextStyle(color: ScoreLiteColors.text, fontSize: 12),
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BigButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  const _BigButton({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: onTap,
        child: Text(label, style: const TextStyle(fontSize: 18)),
      ),
    );
  }
}

class _MatchCard extends StatelessWidget {
  final Match match;
  final VoidCallback onTap;
  const _MatchCard({required this.match, required this.onTap});

  @override
  Widget build(BuildContext context) {
    String result;
    if (match.matchEnded) {
      result = match.winner;
    } else {
      result = 'Match in progress';
    }
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: ScoreLiteColors.card,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: ScoreLiteColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              match.teamA,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: ScoreLiteColors.text,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              'vs ${match.teamB}',
              style: const TextStyle(
                fontSize: 14,
                color: ScoreLiteColors.text,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              result,
              style: const TextStyle(
                fontSize: 14,
                color: ScoreLiteColors.accent,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Updated ${match.updatedAt.toLocal()}',
              style: const TextStyle(
                fontSize: 12,
                color: ScoreLiteColors.text,
                opacity: 0.7,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
