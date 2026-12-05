import 'package:flutter/material.dart';
import 'package:scorelite/theme.dart';
import 'package:scorelite/screens/home.dart';
import 'package:scorelite/screens/new_match.dart';
import 'package:scorelite/screens/live.dart';
import 'package:scorelite/screens/scorecard.dart';
import 'package:scorelite/models.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const ScoreLiteApp());
}

class ScoreLiteApp extends StatelessWidget {
  const ScoreLiteApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ScoreLite',
      debugShowCheckedModeBanner: false,
      theme: darkTheme,
      initialRoute: '/',
      routes: {
        '/': (context) => const HomeScreen(),
        '/new': (context) => const NewMatchScreen(),
      },
      onGenerateRoute: (settings) {
        if (settings.name == '/live') {
          final match = settings.arguments as Match;
          return MaterialPageRoute(
            builder: (context) => LiveScreen(match: match),
          );
        }
        if (settings.name == '/scorecard') {
          final match = settings.arguments as Match;
          return MaterialPageRoute(
            builder: (context) => ScorecardScreen(match: match),
          );
        }
        return null;
      },
    );
  }
}
