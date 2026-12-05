import 'dart:convert';

class Ball {
  int runs;
  bool isWide;
  bool isNoBall;
  bool isBye;
  bool isWicket;

  Ball({
    this.runs = 0,
    this.isWide = false,
    this.isNoBall = false,
    this.isBye = false,
    this.isWicket = false,
  });

  int get extraRuns => (isWide || isNoBall) ? 1 : 0;
  int get totalRuns => runs + extraRuns;
  bool get countsAsBall => !(isWide || isNoBall);

  Map<String, dynamic> toJson() => {
    'runs': runs,
    'wide': isWide,
    'noball': isNoBall,
    'bye': isBye,
    'wicket': isWicket,
  };

  factory Ball.fromJson(Map<String, dynamic> j) => Ball(
    runs: j['runs'] as int? ?? 0,
    isWide: j['wide'] as bool? ?? false,
    isNoBall: j['noball'] as bool? ?? false,
    isBye: j['bye'] as bool? ?? false,
    isWicket: j['wicket'] as bool? ?? false,
  );
}

class Over {
  final List<Ball> balls = [];

  Over();

  int get ballsCount => balls.length;
  bool get isFull => balls.length >= 6;

  void add(Ball ball) => balls.add(ball);
  void removeLast() { if (balls.isNotEmpty) balls.removeLast(); }

  Map<String, dynamic> toJson() => {
    'balls': balls.map((b) => b.toJson()).toList(),
  };

  factory Over.fromJson(Map<String, dynamic> j) {
    final o = Over();
    final list = j['balls'] as List? ?? [];
    o.balls.addAll(list.map((e) => Ball.fromJson(e as Map<String, dynamic>)));
    return o;
  }

  int get totalRuns => balls.fold(0, (sum, b) => sum + b.totalRuns);
  int get wickets => balls.where((b) => b.isWicket).length;
}

class Match {
  String id;
  String teamA;
  String teamB;
  int overs;
  int playersPerSide;
  String battingFirst;
  int currentInnings;
  int score;
  int wickets;
  int wides;
  int noBalls;
  int byes;
  List<Over> innings1;
  List<Over> innings2;
  bool matchEnded;
  String winner;
  String battingTeam;
  DateTime createdAt;
  DateTime updatedAt;

  Match({
    required this.id,
    required this.teamA,
    required this.teamB,
    required this.overs,
    required this.playersPerSide,
    required this.battingFirst,
    this.currentInnings = 1,
    this.score = 0,
    this.wickets = 0,
    this.wides = 0,
    this.noBalls = 0,
    this.byes = 0,
    List<Over>? innings1,
    List<Over>? innings2,
    this.matchEnded = false,
    this.winner = '',
    DateTime? createdAt,
    DateTime? updatedAt,
  })  : innings1 = innings1 ?? [],
        innings2 = innings2 ?? [],
        battingTeam = battingFirst,
        createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now();

  List<Over> get currentInningsOvers =>
      currentInnings == 1 ? innings1 : innings2;

  Over? get currentOver => currentInningsOvers.isNotEmpty
      ? currentInningsOvers.last
      : null;

  int get innings1Total => innings1.fold(0, (s, o) => s + o.totalRuns);
  int get innings2Score => score;

  int get target => innings1Total + 1;

  int get runsNeeded => (target - score).clamp(0, target);

  int get ballsBowled =>
      currentInningsOvers.fold(0, (s, o) => s + o.ballsCount);

  int get totalBalls => overs * 6;

  int get ballsRemaining => (totalBalls - ballsBowled).clamp(0, totalBalls);

  int get wicketsInCurrentInnings => wickets;

  double get runRate {
    final oversBowled = ballsBowled / 6;
    if (oversBowled <= 0) return 0;
    return score / oversBowled;
  }

  bool get isChasing => currentInnings == 2;

  bool get allOut => wickets >= playersPerSide - 1;

  bool get oversFinished => ballsBowled >= totalBalls;

  String get oversDisplay {
    final o = ballsBowled ~/ 6;
    final b = ballsBowled % 6;
    return '$o.$b';
  }

  String get currentBattingTeam {
    if (currentInnings == 1) return battingFirst;
    return battingFirst == teamA ? teamB : teamA;
  }

  String get currentFieldingTeam {
    if (currentInnings == 1) return battingFirst == teamA ? teamB : teamA;
    return battingFirst;
  }

  bool get secondInningsComplete =>
      isChasing && (score >= target || allOut || oversFinished);

  Map<String, dynamic> toJson() => {
    'id': id,
    'teamA': teamA,
    'teamB': teamB,
    'overs': overs,
    'playersPerSide': playersPerSide,
    'battingFirst': battingFirst,
    'currentInnings': currentInnings,
    'score': score,
    'wickets': wickets,
    'wides': wides,
    'noBalls': noBalls,
    'byes': byes,
    'innings1': innings1.map((o) => o.toJson()).toList(),
    'innings2': innings2.map((o) => o.toJson()).toList(),
    'matchEnded': matchEnded,
    'winner': winner,
    'createdAt': createdAt.toIso8601String(),
    'updatedAt': updatedAt.toIso8601String(),
  };

  factory Match.fromJson(Map<String, dynamic> j) {
    final m = Match(
      id: j['id'] as String? ?? '',
      teamA: j['teamA'] as String? ?? 'Team A',
      teamB: j['teamB'] as String? ?? 'Team B',
      overs: j['overs'] as int? ?? 5,
      playersPerSide: j['playersPerSide'] as int? ?? 5,
      battingFirst: j['battingFirst'] as String? ?? 'Team A',
      currentInnings: j['currentInnings'] as int? ?? 1,
      score: j['score'] as int? ?? 0,
      wickets: j['wickets'] as int? ?? 0,
      wides: j['wides'] as int? ?? 0,
      noBalls: j['noBalls'] as int? ?? 0,
      byes: j['byes'] as int? ?? 0,
      matchEnded: j['matchEnded'] as bool? ?? false,
      winner: j['winner'] as String? ?? '',
      createdAt: j['createdAt'] != null
          ? DateTime.parse(j['createdAt'] as String)
          : DateTime.now(),
      updatedAt: j['updatedAt'] != null
          ? DateTime.parse(j['updatedAt'] as String)
          : DateTime.now(),
    );
    final i1 = j['innings1'] as List? ?? [];
    m.innings1 = i1.map((e) => Over.fromJson(e as Map<String, dynamic>)).toList();
    final i2 = j['innings2'] as List? ?? [];
    m.innings2 = i2.map((e) => Over.fromJson(e as Map<String, dynamic>)).toList();
    return m;
  }
}
