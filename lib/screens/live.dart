import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:scorelite/models.dart';
import 'package:scorelite/theme.dart';

enum InningsType { first, second }

class LiveScreen extends StatefulWidget {
  final Match match;
  const LiveScreen({required this.match, super.key});
  @override State<LiveScreen> createState() => _LiveScreenState();
}

class _LiveScreenState extends State<LiveScreen> {
  // --- Core mutable state (kept in sync with a copy of Match) ---
  int _score = 0;
  int _wickets = 0;
  int _ballsBowled = 0; // legal balls only
  Over _currentOver = Over();
  int _wides = 0;
  int _noBalls = 0;
  int _byes = 0;

  // --- Innings tracking ---
  InningsType _innings = InningsType.first;
  bool _matchEnded = false;
  String? _winner;

  // --- Undo history: store Match JSON snapshots ---
  final List<String> _history = [];
  int _historyIdx = -1;

  // --- Helpers / derived values ---
  int get _target {
    final firstTotal = widget.match.innings1.fold(0, (s, o) => s + o.totalRuns);
    return firstTotal + 1;
  }
  int get _runsNeeded => _target - _score;
  int get _ballsRemaining =>
      (widget.match.overs * 6 - _ballsBowled).clamp(0, widget.match.overs * 6);
  bool get _oversFinished => _ballsBowled >= widget.match.overs * 6;
  bool get _allOut => _wickets >= widget.match.playersPerSide - 1;
  String get _battingTeam =>
      _innings == InningsType.first ? widget.match.battingFirst : _currentBattingTeam2();
  String _currentBattingTeam2() {
    // In 2nd innings, the batting team is the one chasing
    return _innings == InningsType.second
        ? (widget.match.battingFirst == widget.match.teamA ? widget.match.teamB : widget.match.teamA)
        : widget.match.battingFirst;
  }
  String get _fieldingTeam =>
      _innings == InningsType.first
          ? (widget.match.battingFirst == widget.match.teamA ? widget.match.teamB : widget.match.teamA)
          : widget.match.battingFirst;

  // Save state to history (JSON string of Match fields we care about)
  void _saveState() {
    final snap = {
      'score': _score,
      'wickets': _wickets,
      'ballsBowled': _ballsBowled,
      'wides': _wides,
      'noBalls': _noBalls,
      'byes': _byes,
      'innings': _innings == InningsType.first ? 1 : 2,
      'currentOver': _currentOver.balls.map((b) => b.toJson()).toList(),
    };
    _history.add(jsonEncode(snap));
    _historyIdx++;
    if (_history.length > 60) {
      _history.removeRange(0, _history.length - 60);
      _historyIdx = _history.length - 1;
    }
  }

  // Apply a ball, updating all state. ball.countsAsBall determines if it counts toward over completion.
  void _applyBall(Ball ball) {
    _saveState();

    setState(() {
      _score += ball.totalRuns;
      if (ball.isWicket) _wickets++;
      if (ball.countsAsBall) _ballsBowled++;
      _currentOver.add(ball);

      // If 6 legal balls bowled, the over is complete -> save current over, start fresh
      if (_ballsBowled > 0 && _ballsBowled % 6 == 0) {
        if (_innings == InningsType.first) {
          if (_currentOver.balls.isNotEmpty) widget.match.innings1.add(_currentOver);
        } else {
          if (_currentOver.balls.isNotEmpty) widget.match.innings2.add(_currentOver);
        }
        _currentOver = Over();
      }

      _checkInningsEnd();
    });
  }

  void _checkInningsEnd() {
    final ended = _allOut || _oversFinished;
    if (!ended) return;

    // 1st innings ends -> start 2nd innings
    if (_innings == InningsType.first) {
      // Save the last over if it has balls
      if (_currentOver.balls.isNotEmpty) {
        widget.match.innings1.add(_currentOver);
      }
      // Reset for 2nd innings
      setState(() {
        _innings = InningsType.second;
        _score = 0;
        _wickets = 0;
        _ballsBowled = 0;
        _currentOver = Over();
        _wides = 0;
        _noBalls = 0;
        _byes = 0;
      });
    } else {
      // 2nd innings ends -> determine winner
      _determineWinner();
    }
  }

  void _determineWinner() {
    if (_score >= _target) {
      _winner = _battingTeam; // chasing team reached target
    } else if (_allOut || _oversFinished) {
      _winner = _fieldingTeam; // defending team wins
    }
    _matchEnded = true;
  }

  // --- Button actions ---

  void _scoreRun(int runs) {
    if (_matchEnded) return;
    _applyBall(Ball(
      runs: runs,
      isWide: false,
      isNoBall: false,
      isBye: false,
      isWicket: false,
      countsAsBall: true,
    ));
  }

  void _wideBall() {
    if (_matchEnded) return;
    _applyBall(Ball(
      runs: 0,
      isWide: true,
      isNoBall: false,
      isBye: false,
      isWicket: false,
      countsAsBall: false,
    ));
  }

  void _noBall() {
    if (_matchEnded) return;
    _applyBall(Ball(
      runs: 0,
      isWide: false,
      isNoBall: true,
      isBye: false,
      isWicket: false,
      countsAsBall: false,
    ));
  }

  void _bye() {
    if (_matchEnded) return;
    _applyBall(Ball(
      runs: 0,
      isWide: false,
      isNoBall: false,
      isBye: true,
      isWicket: false,
      countsAsBall: false,
    ));
  }

  void _out() {
    if (_matchEnded) return;
    _applyBall(Ball(
      runs: 0,
      isWide: false,
      isNoBall: false,
      isBye: false,
      isWicket: true,
      countsAsBall: true, // OUT counts as a ball
    ));
  }

  void _undo() {
    if (_historyIdx <= 0) return;
    _historyIdx--;
    final snap = jsonDecode(_history[_historyIdx]);
    setState(() {
      _score = snap['score'];
      _wickets = snap['wickets'];
      _ballsBowled = snap['ballsBowled'];
      _wides = snap['wides'];
      _noBalls = snap['noBalls'];
      _byes = snap['byes'];
      _innings = snap['innings'] == 1 ? InningsType.first : InningsType.second;
      // Restore current over
      final ballsList = snap['currentOver'] as List;
      _currentOver = Over();
      for (final e in ballsList) {
        _currentOver.add(Ball.fromJson(e as Map<String, dynamic>));
      }
    });
  }

  @override
  void initState() {
    super.initState();
    _score = widget.match.score;
    _wickets = widget.match.wickets;
    _ballsBowled = widget.match.ballsBowled;
    _currentOver = widget.match.currentOver ?? Over();
    _wides = widget.match.wides ?? 0;
    _noBalls = widget.match.noBalls ?? 0;
    _byes = widget.match.byes ?? 0;
    _innings = widget.match.currentInnings == 2 ? InningsType.second : InningsType.first;
  }

  @override
  Widget build(BuildContext context) {
    if (_matchEnded) {
      return _buildResultScreen(_winner ?? 'Match tied');
    }

    return Scaffold(
      backgroundColor: ScoreLiteColors.background,
      appBar: AppBar(
        title: Text(_innings == InningsType.first ? 'Innings 1' : 'Innings 2'),
      ),
      body: Column(
        children: [
          _buildScorePanel(),
          const SizedBox(height: 8),
          _buildOversPanel(),
          const SizedBox(height: 16),
          _buildOverCircles(),
          const SizedBox(height: 24),
          _buildTargetPanel(),
          const SizedBox(height: 24),
          _buildButtonGrid(),
        ],
      ),
    );
  }

  Widget _buildScorePanel() {
    return Text(
      '$_score/$_wickets',
      style: TextStyle(
        color: ScoreLiteColors.text,
        fontSize: 72,
        fontWeight: FontWeight.bold,
      ),
    );
  }

  Widget _buildOversPanel() {
    final o = _ballsBowled ~/ 6;
    final b = _ballsBowled % 6;
    return Text(
      '$o.$b',
      style: TextStyle(
        color: ScoreLiteColors.text,
        fontSize: 36,
      ),
    );
  }

  Widget _buildOverCircles() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(6, (i) {
        final hasBall = i < _currentOver.balls.length;
        final b = hasBall ? _currentOver.balls[i] : Ball();
        Color getColor() {
          if (!hasBall) return ScoreLiteColors.border;
          if (b.isWicket) return ScoreLiteColors.wicketRed;
          if (b.isWide) return ScoreLiteColors.accent;
          if (b.isNoBall) return ScoreLiteColors.accent;
          if (b.isBye) return ScoreLiteColors.green;
          if (b.runs == 4 || b.runs == 6) return ScoreLiteColors.accent;
          if (b.runs >= 1 && b.runs <= 3) return ScoreLiteColors.accent;
          return ScoreLiteColors.border;
        }
        return Container(
          margin: const EdgeInsets.symmetric(horizontal: 2),
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: getColor(),
            shape: BoxShape.circle,
          ),
        );
      }),
    );
  }

  Widget _buildTargetPanel() {
    if (_innings == InningsType.first) {
      return const SizedBox.shrink();
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Target: $_target',
          style: TextStyle(
            color: ScoreLiteColors.accent,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          'Need $_runsNeeded off $_ballsRemaining balls',
          style: TextStyle(
            color: ScoreLiteColors.wicketRed,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Widget _buildButtonGrid() {
    return GridView.count(
      crossAxisCount: 5,
      crossAxisSpacing: 8,
      mainAxisSpacing: 8,
      shrinkWrap: true,
      children: [
        _BuildButton(label: '0', onTap: () => _scoreRun(0)),
        _BuildButton(label: '1', onTap: () => _scoreRun(1)),
        _BuildButton(label: '2', onTap: () => _scoreRun(2)),
        _BuildButton(label: '3', onTap: () => _scoreRun(3)),
        _BuildButton(label: '4', onTap: () => _scoreRun(4)),
        _BuildButton(label: '6', onTap: () => _scoreRun(6)),
        _BuildButton(
            label: 'OUT', color: ScoreLiteColors.wicketRed, onTap: _out),
        _BuildButton(label: 'W', color: ScoreLiteColors.accent, onTap: _wideBall),
        _BuildButton(label: 'NB', color: ScoreLiteColors.accent, onTap: _noBall),
        _BuildButton(label: 'B', color: ScoreLiteColors.green, onTap: _bye),
        _BuildButton(label: '↩', color: ScoreLiteColors.border, onTap: _undo),
      ],
    );
  }

  Widget _buildResultScreen(String result) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            result,
            style: TextStyle(
              color: ScoreLiteColors.text,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () {
              Navigator.popAndPushNamed(context, '/');
            },
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }
}

class _BuildButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  final Color? color;

  const _BuildButton({required this.label, required this.onTap, this.color});

  @override
  Widget build(BuildContext context) {
    final bgColor = color ?? ScoreLiteColors.accent;
    final fgColor = bgColor == ScoreLiteColors.wicketRed
        ? ScoreLiteColors.background
        : ScoreLiteColors.background;
    return Container(
      decoration: BoxDecoration(
        color: bgColor,
        shape: BoxShape.circle,
      ),
      child: Material(
        color: Colors.transparent,
        child: Ink(
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(32),
            child: Container(
              width: 48,
              height: 48,
              alignment: Alignment.center,
              child: Text(
                label,
                style: TextStyle(
                  color: fgColor,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
