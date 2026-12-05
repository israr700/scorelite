import 'package:flutter/material.dart';
import 'package:scorelite/theme.dart';
import 'package:scorelite/models.dart';
import 'package:scorelite/storage.dart';

class NewMatchScreen extends StatefulWidget {
  const NewMatchScreen({super.key});
  @override
  State<NewMatchScreen> createState() => _NewMatchScreenState();
}

class _NewMatchScreenState extends State<NewMatchScreen> {
  final _teamA = TextEditingController();
  final _teamB = TextEditingController();
  int _overs = 5;
  int _players = 5;
  String _battingFirst = 'Team A';

  @override
  void dispose() {
    _teamA.dispose();
    _teamB.dispose();
    super.dispose();
  }

  Future<void> _createMatch(BuildContext context) async {
    if (_teamA.text.isEmpty ||
        _teamB.text.isEmpty ||
        _teamA.text.trim() == _teamB.text.trim()) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Team names must be different and non-empty')),
      );
      return;
    }
    final match = Match(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      teamA: _teamA.text.trim(),
      teamB: _teamB.text.trim(),
      overs: _overs,
      playersPerSide: _players,
      battingFirst: _battingFirst,
    );
    await Storage.saveMatch(match);
    await Storage.saveActiveMatch(match);
    if (!mounted) return;
    Navigator.pushNamedAndRemoveUntil(
      context, '/', (route) => false,
    );
  }

  Widget _selector(String label, int min, int max, int value, void Function(int?) onChanged) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: ScoreLiteColors.text)),
        DropdownButtonFormField<int>(
          decoration: InputDecoration(
            border: OutlineInputBorder(
              borderSide: BorderSide(color: ScoreLiteColors.border),
            ),
          ),
          value: value,
          items:
              List.generate(max - min + 1, (i) => min + i)
                  .map((v) => DropdownMenuItem<int>(value: v, child: Text('$v')))
                  .toList(),
          onChanged: onChanged,
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ScoreLiteColors.background,
      appBar: AppBar(title: const Text('New Match')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                controller: _teamA,
                decoration: const InputDecoration(labelText: 'Team A name'),
                style: const TextStyle(color: ScoreLiteColors.text),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _teamB,
                decoration: const InputDecoration(labelText: 'Team B name'),
                style: const TextStyle(color: ScoreLiteColors.text),
              ),
              const SizedBox(height: 12),
              _selector('Overs', 2, 20, _overs, (v) => setState(() => _overs = v!)),
              const SizedBox(height: 12),
              _selector('Players per side', 2, 11, _players, (v) => setState(() => _players = v!)),
              const SizedBox(height: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Who bats first', style: TextStyle(color: ScoreLiteColors.text)),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      ChoiceChip(
                        label: Text(_teamA.text.isEmpty ? 'Team A' : _teamA.text),
                        selected: _battingFirst == 'Team A',
                        onSelected: (_) => setState(() => _battingFirst = 'Team A'),
                        selectedColor: ScoreLiteColors.accent,
                        checkmarkColor: ScoreLiteColors.background,
                      ),
                      const SizedBox(width: 12),
                      ChoiceChip(
                        label: Text(_teamB.text.isEmpty ? 'Team B' : _teamB.text),
                        selected: _battingFirst == 'Team B',
                        onSelected: (_) => setState(() => _battingFirst = 'Team B'),
                        selectedColor: ScoreLiteColors.accent,
                        checkmarkColor: ScoreLiteColors.background,
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => _createMatch(context),
                  child: const Text('Create Match'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
