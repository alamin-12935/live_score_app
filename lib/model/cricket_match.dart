class CricketMatch {
  final String id;
  final String team1Name;
  final String team2Name;
  final String team1Score;
  final String team2Score;
  final String winnerTeam;
  final bool isRunning;

  CricketMatch({
    required this.id,
    required this.team1Name,
    required this.team2Name,
    required this.team1Score,
    required this.team2Score,
    required this.winnerTeam,
    required this.isRunning,
  });

  factory CricketMatch.fromJson(Map<String, dynamic> json, String id) {
    return CricketMatch(
      id: id,
      team1Name: json['team1Name'] ?? '',
      team2Name: json['team2Name'] ?? '',
      team1Score: json['team1Score'] ?? '0/0',
      team2Score: json['team2Score'] ?? '0/0',
      winnerTeam: json['winnerTeam'] ?? '',
      isRunning: json['isRunning'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'team1Name': team1Name,
      'team2Name': team2Name,
      'team1Score': team1Score,
      'team2Score': team2Score,
      'winnerTeam': winnerTeam,
      'isRunning': isRunning,
    };
  }
}