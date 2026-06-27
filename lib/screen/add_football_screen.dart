import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../model/football_match.dart';

class AddFootballScreen extends StatefulWidget {
  final FootballMatch? match;

  const AddFootballScreen({super.key, this.match});

  @override
  State<AddFootballScreen> createState() => _AddFootballScreenState();
}

class _AddFootballScreenState extends State<AddFootballScreen> {
  final team1Controller = TextEditingController();
  final team2Controller = TextEditingController();
  final score1Controller = TextEditingController();
  final score2Controller = TextEditingController();
  final winnerController = TextEditingController();
  bool isRunning = true;
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    if (widget.match != null) {
      team1Controller.text = widget.match!.team1Name;
      team2Controller.text = widget.match!.team2Name;
      score1Controller.text = widget.match!.team1Score.toString();
      score2Controller.text = widget.match!.team2Score.toString();
      winnerController.text = widget.match!.winnerTeam;
      isRunning = widget.match!.isRunning;
    } else {
      score1Controller.text = '0';
      score2Controller.text = '0';
    }
  }

  @override
  void dispose() {
    team1Controller.dispose();
    team2Controller.dispose();
    score1Controller.dispose();
    score2Controller.dispose();
    winnerController.dispose();
    super.dispose();
  }

  Future<void> _saveMatch() async {
    if (team1Controller.text.isEmpty || team2Controller.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Team name দিন!')),
      );
      return;
    }

    setState(() => isLoading = true);

    final isEdit = widget.match != null;
    final docId = isEdit
        ? widget.match!.id
        : FirebaseFirestore.instance.collection('football').doc().id;

    final newMatch = FootballMatch(
      id: docId,
      team1Name: team1Controller.text.trim(),
      team2Name: team2Controller.text.trim(),
      team1Score: int.tryParse(score1Controller.text) ?? 0,
      team2Score: int.tryParse(score2Controller.text) ?? 0,
      winnerTeam: winnerController.text.trim(),
      isRunning: isRunning,
    );

    try {
      await FirebaseFirestore.instance
          .collection('football')
          .doc(docId)
          .set(newMatch.toJson(), SetOptions(merge: true));

      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    }

    setState(() => isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.match != null;

    return Scaffold(
      backgroundColor: const Color(0xFF1A1A2E),
      appBar: AppBar(
        backgroundColor: const Color(0xFF16213E),
        foregroundColor: Colors.white,
        title: Text(isEdit ? 'Update Match' : 'Add Football Match'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _buildTextField(team1Controller, 'Team 1 Name', Icons.sports_soccer),
            const SizedBox(height: 12),
            _buildTextField(team2Controller, 'Team 2 Name', Icons.sports_soccer),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _buildTextField(
                      score1Controller, 'Team 1 Score', Icons.scoreboard,
                      isNumber: true),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildTextField(
                      score2Controller, 'Team 2 Score', Icons.scoreboard,
                      isNumber: true),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _buildTextField(winnerController, 'Winner Team (optional)', Icons.emoji_events),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: const Color(0xFF16213E),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Match Running?',
                      style: TextStyle(color: Colors.white, fontSize: 16)),
                  Switch(
                    value: isRunning,
                    activeColor: Colors.green,
                    onChanged: (value) => setState(() => isRunning = value),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: isLoading ? null : _saveMatch,
                child: isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : Text(isEdit ? 'Update Match' : 'Add Match',
                    style: const TextStyle(fontSize: 16)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField(
      TextEditingController controller, String label, IconData icon,
      {bool isNumber = false}) {
    return TextField(
      controller: controller,
      keyboardType: isNumber ? TextInputType.number : TextInputType.text,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: Colors.white54),
        prefixIcon: Icon(icon, color: Colors.green),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.white24),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.green),
        ),
        filled: true,
        fillColor: const Color(0xFF16213E),
      ),
    );
  }
}