class LeaderboardUser {
  final String name;
  final int points;
  final int rank;
  LeaderboardUser({
    required this.name,
    required this.points,
    required this.rank,
  });

  factory LeaderboardUser.fromMap(Map<String, dynamic> map, int rank) {
    return LeaderboardUser(
      name: map['displayName'] ?? 'Unknown',
      points: map['points'] ?? 0,
      rank: rank,
    );
  }
}
