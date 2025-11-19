import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/leaderboard_user.dart';

Stream<List<LeaderboardUser>> topUsersStream() {
  return FirebaseFirestore.instance
      .collection('users')
      .orderBy('points', descending: true)
      .limit(5)
      .snapshots()
      .map((snapshot) {
    final docs = snapshot.docs;
    return docs.asMap().entries.map((entry) {
      final index = entry.key;
      final data = entry.value.data();
      return LeaderboardUser.fromMap(data, index + 1);
    }).toList();
  });
}
