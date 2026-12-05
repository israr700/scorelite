import 'package:flutter/material.dart';
import 'package:scorelite/models.dart';
import 'package:scorelite/theme.dart';

class ScorecardScreen extends StatelessWidget {
  final Match match;
  const ScorecardScreen({required this.match, super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ScoreLiteColors.background,
      appBar: AppBar(
        title: Text('${match.teamA} vs ${match.teamB}'),
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildInningsSummary(
                      'Innings 1',
                      match.teamA == match.battingFirst ? match.teamA : match.teamB,
                      match.innings1,
                      match.innings1.fold(0, (s, o) => s + o.totalRuns),
                      match.innings1.fold(0, (s, o) => s + o.wickets),
                      match.innings1.fold(0, (s, o) => s + o.ballsCount),
                      match.wides + match.noBalls + match.byes,
                    ),
                    const SizedBox(height: 16),
                    _buildInningsSummary(
                      'Innings 2',
                      match.teamA == match.battingFirst ? match.teamB : match.teamA,
                      match.innings2,
                      match.score,
                      match.wickets,
                      match.ballsBowled,
                      match.wides + match.noBalls + match.byes,
                    ),
                    const SizedBox(height: 16),
                    _buildOverByOver(match.innings1),
                    const SizedBox(height: 16),
                    _buildOverByOver(match.innings2),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInningsSummary(
    String label,
    String team,
    List<Over> overs,
    int runs,
    int wickets,
    int balls,
    int extras,
  ) {
    return Container(
      width: double.infinity,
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
            '$label - $team',
            style: TextStyle(
              color: ScoreLiteColors.text,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '$runs/$wickets  (${(balls / 6).toStringAsFixed(1)})  Extras: $extras',
            style: TextStyle(color: ScoreLiteColors.text, fontSize: 16),
          ),
        ],
      ),
    );
  }

  Widget _buildOverByOver(List<Over> overs) {
    if (overs.isEmpty) return const SizedBox.shrink();
    return Container(
      width: double.infinity,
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
            'Over by over',
            style: TextStyle(
              color: ScoreLiteColors.text,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          ...overs.asMap().entries.map((e) {
            final idx = e.key + 1;
            final o = e.value;
            final runs = o.totalRuns;
            final wickets = o.wickets;
            final ballsStr = o.balls.map((b) {
              if (b.isWicket) return 'W';
              if (b.isWide) return 'Wd';
              if (b.isNoBall) return 'Nb';
              if (b.isBye) return 'B';
              return '${b.runs}';
            }).join(' ');
            return Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 60,
                    child: Text(
                      'Over $idx:',
                      style: TextStyle(
                        color: ScoreLiteColors.text,
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      '$ballsStr  ($runs runs, $wickets wickets)',
                      style: TextStyle(color: ScoreLiteColors.text, fontSize: 14),
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}