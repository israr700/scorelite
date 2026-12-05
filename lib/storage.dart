import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:scorelite/models.dart';

const String _matchesKey = 'scorelite_matches';
const String _activeMatchKey = 'scorelite_active_match';

class Storage {
  static Future<void> saveMatch(Match match) async {
    final prefs = await SharedPreferences.getInstance();
    final list = await _loadMatchesList(prefs);
    final idx = list.indexWhere((m) => m.id == match.id);
    if (idx >= 0) {
      list[idx] = match;
    } else {
      list.insert(0, match);
    }
    await prefs.setString(_matchesKey, jsonEncode(list.map((m) => m.toJson()).toList()));
  }

  static Future<List<Match>> loadMatches() async {
    final prefs = await SharedPreferences.getInstance();
    return _loadMatchesList(prefs);
  }

  static Future<List<Match>> _loadMatchesList(SharedPreferences prefs) async {
    final str = prefs.getString(_matchesKey);
    if (str == null || str.isEmpty) return [];
    try {
      final list = jsonDecode(str) as List;
      return list.map((e) => Match.fromJson(e as Map<String, dynamic>)).toList();
    } catch (_) {
      return [];
    }
  }

  static Future<void> deleteMatch(String id) async {
    final prefs = await SharedPreferences.getInstance();
    final list = await _loadMatchesList(prefs);
    list.removeWhere((m) => m.id == id);
    await prefs.setString(_matchesKey, jsonEncode(list.map((m) => m.toJson()).toList()));
  }

  static Future<void> saveActiveMatch(Match match) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_activeMatchKey, jsonEncode(match.toJson()));
  }

  static Future<Match?> loadActiveMatch() async {
    final prefs = await SharedPreferences.getInstance();
    final str = prefs.getString(_activeMatchKey);
    if (str == null || str.isEmpty) return null;
    try {
      return Match.fromJson(jsonDecode(str) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  static Future<void> clearActiveMatch() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_activeMatchKey);
  }
}
