import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../model/cricket_match.dart';
import 'add_cricket_screen.dart';

class CricketScreen extends StatefulWidget {
  const CricketScreen({super.key});

  @override
  State<CricketScreen> createState() => _CricketScreenState();
}

class _CricketScreenState extends State<CricketScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Stream<List<CricketMatch>> _getMatches() {
    return FirebaseFirestore.instance
        .collection('cricket')
        .snapshots()
        .map((snapshot) => snapshot.docs
        .map((doc) => CricketMatch.fromJson(doc.data(), doc.id))
        .toList());
  }

  List<CricketMatch> _filterMatches(List<CricketMatch> matches, int tabIndex) {
    switch (tabIndex) {
      case 0:
        return matches.where((m) => m.isRunning).toList();
      case 1:
        return matches
            .where((m) => !m.isRunning && m.winnerTeam.isEmpty)
            .toList();
      case 2:
        return matches
            .where((m) => !m.isRunning && m.winnerTeam.isNotEmpty)
            .toList();
      default:
        return matches;
    }
  }

  void _deleteMatch(String id) async {
    await FirebaseFirestore.instance.collection('cricket').doc(id).delete();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1A1A2E),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.green,
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const AddCricketScreen(),
            ),
          );
        },
        child: const Icon(Icons.add, color: Colors.white),
      ),
      body: Column(
        children: [
          Container(
            color: const Color(0xFF1A1A2E),
            child: TabBar(
              controller: _tabController,
              indicatorColor: Colors.orange,
              labelColor: Colors.orange,
              unselectedLabelColor: Colors.white54,
              tabs: const [
                Tab(text: '🔴 Live'),
                Tab(text: '🕐 Upcoming'),
                Tab(text: '✅ Completed'),
              ],
            ),
          ),
          Expanded(
            child: StreamBuilder<List<CricketMatch>>(
              stream: _getMatches(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(
                    child: CircularProgressIndicator(color: Colors.green),
                  );
                }
                if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return _buildEmpty();
                }

                return TabBarView(
                  controller: _tabController,
                  children: [0, 1, 2].map((tabIndex) {
                    final filtered = _filterMatches(snapshot.data!, tabIndex);
                    if (filtered.isEmpty) {
                      return _buildEmpty();
                    }
                    return ListView.builder(
                      padding: const EdgeInsets.all(12),
                      itemCount: filtered.length,
                      itemBuilder: (context, index) {
                        final match = filtered[index];
                        return _buildMatchCard(match, context);
                      },
                    );
                  }).toList(),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmpty() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.sports_cricket, size: 60, color: Colors.white24),
          SizedBox(height: 12),
          Text(
            'কোনো match নেই',
            style: TextStyle(color: Colors.white38, fontSize: 16),
          ),
        ],
      ),
    );
  }

  Widget _buildMatchCard(CricketMatch match, BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF16213E),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: match.isRunning ? Colors.green : Colors.white12,
          width: match.isRunning ? 1.5 : 1,
        ),
      ),
      child: Column(
        children: [
          if (match.isRunning)
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.green.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.circle, color: Colors.green, size: 8),
                      SizedBox(width: 4),
                      Text('LIVE',
                          style: TextStyle(
                              color: Colors.green,
                              fontSize: 12,
                              fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
              ],
            ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              Expanded(
                child: Column(
                  children: [
                    Text(
                      match.team1Name,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      match.team1Score,
                      style: const TextStyle(
                          color: Colors.orange,
                          fontSize: 18,
                          fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),
              const Text(
                'VS',
                style: TextStyle(
                    color: Colors.white38,
                    fontSize: 16,
                    fontWeight: FontWeight.bold),
              ),
              Expanded(
                child: Column(
                  children: [
                    Text(
                      match.team2Name,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      match.team2Score,
                      style: const TextStyle(
                          color: Colors.orange,
                          fontSize: 18,
                          fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (match.winnerTeam.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              '🏆 Winner: ${match.winnerTeam}',
              style: const TextStyle(color: Colors.amber, fontSize: 13),
            ),
          ],
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              IconButton(
                icon: const Icon(Icons.edit, color: Colors.blue, size: 20),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => AddCricketScreen(match: match),
                    ),
                  );
                },
              ),
              IconButton(
                icon: const Icon(Icons.delete, color: Colors.red, size: 20),
                onPressed: () => _deleteMatch(match.id),
              ),
            ],
          ),
        ],
      ),
    );
  }
}