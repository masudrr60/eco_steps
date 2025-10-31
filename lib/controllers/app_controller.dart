import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:cloud_firestore/cloud_firestore.dart'; // ✅ Added Firestore
import '../models/activity.dart';
import '../models/completed_activity.dart';
import '../models/badge.dart';
import '../services/tips_service.dart';
import '../models/tip.dart';

/// Leaderboard user model
class LeaderboardUser {
  final String name;
  final int points;
  final int rank;

  const LeaderboardUser({
    required this.name,
    required this.points,
    required this.rank,
  });
}

/// AppController manages all app state and business logic
class AppController extends GetxController {
  final TipsService tipsService;
  AppController({required this.tipsService});

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance; // ✅ Firestore instance

  // App state
  User? user;
  int points = 0;
  bool _isInitialized = false;
  final Set<String> selectedActivitiesToday = <String>{};
  String historyFilter = 'day';
  DateTime selectedDay = DateTime.now();
  DateTime selectedMonth = DateTime(DateTime.now().year, DateTime.now().month, 1);
  int selectedYear = DateTime.now().year;

  @override
  bool get initialized => _isInitialized;

  final List<LeaderboardUser> leaderboard = [];
  final List<ActivityDef> activities = const [
    ActivityDef(id: 'recycle', title: 'Recycling', points: 4),
    ActivityDef(id: 'tree', title: 'Tree Planting', points: 5),
    ActivityDef(id: 'bags', title: 'Reusable Bags', points: 2),
    ActivityDef(id: 'compost', title: 'Composting', points: 1),
    ActivityDef(id: 'water', title: 'Water Saving', points: 5),
    ActivityDef(id: 'energy', title: 'Energy Saving', points: 4),
    ActivityDef(id: 'no_plastic', title: 'No Plastic Use', points: 5),
    ActivityDef(id: 'carpool', title: 'Carpooling', points: 2),
  ];

  final List<CompletedActivity> history = <CompletedActivity>[];
  final List<EcoTip> tips = <EcoTip>[];

  String get _todayKey => DateFormat('yyyy-MM-dd').format(DateTime.now());

  /// Initialize app and listen for auth changes
  Future<void> load() async {
    _auth.authStateChanges().listen((User? firebaseUser) async {
      user = firebaseUser;
      if (firebaseUser == null) {
        points = 0;
        history.clear();
        selectedActivitiesToday.clear();
      } else {
        await _loadUserDataFromFirestore(); // ✅ Load user data automatically
      }
      update();
    });

    final loadedTips = await tipsService.loadTips();
    tips
      ..clear()
      ..addAll(loadedTips);

    _initializeLeaderboard();

    _isInitialized = true;
    update();
  }

  void _initializeLeaderboard() {
    leaderboard.clear();
    leaderboard.addAll([
      const LeaderboardUser(name: 'Sarah Green', points: 450, rank: 1),
      const LeaderboardUser(name: 'Eco Warrior', points: 320, rank: 2),
      const LeaderboardUser(name: 'Nature Lover', points: 280, rank: 3),
      const LeaderboardUser(name: 'Planet Saver', points: 210, rank: 4),
      const LeaderboardUser(name: 'Green Hero', points: 185, rank: 5),
    ]);
  }

  List<LeaderboardUser> get topFiveUsers => leaderboard.take(5).toList();

  /// Google Sign-In
  Future<String?> signInWithGoogle() async {
    try {
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
      if (googleUser == null) return 'Sign in cancelled';

      final GoogleSignInAuthentication googleAuth = await googleUser.authentication;
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      await _auth.signInWithCredential(credential);
      user = _auth.currentUser;

      // ✅ After login, load or create user document
      await _initializeUserInFirestore();

      update();
      return null;
    } on FirebaseAuthException catch (e) {
      return e.message ?? 'Google sign in failed';
    } catch (e) {
      return 'An error occurred during Google sign in';
    }
  }

  /// Logout user
  Future<void> logout() async {
    await _saveUserDataToFirestore(); // ✅ Save progress before logout
    await _googleSignIn.signOut();
    await _auth.signOut();
  }

  // ✅ Firestore: Initialize user doc if missing
  Future<void> _initializeUserInFirestore() async {
    try {
      final userDoc = _firestore.collection('users').doc(user!.uid);
      final snapshot = await userDoc.get();

      if (!snapshot.exists) {
        await userDoc.set({
          'email': user!.email,
          'displayName': user!.displayName ?? 'EcoSteps User',
          'photoURL': user!.photoURL,
          'points': 0,
          'activities': [],
          'badges': [],
          'createdAt': FieldValue.serverTimestamp(),
        });
      }
    } catch (e) {
      print('Error initializing user in Firestore: $e');
    }
  }

  // ✅ Firestore: Save user data
  Future<void> _saveUserDataToFirestore() async {
    if (user == null) return;

    try {
      final data = {
        'email': user!.email,
        'displayName': user!.displayName ?? 'EcoSteps User',
        'photoURL': user!.photoURL,
        'points': points,
        'activities': history.map((a) => {
          'id': a.activityId,
          'date': a.date.toIso8601String(),
        }).toList(),
        'badges': badges.map((b) => b.tier.name).toList(),
        'updatedAt': FieldValue.serverTimestamp(),
      };

      await _firestore.collection('users').doc(user!.uid).set(data, SetOptions(merge: true));
    } catch (e) {
      print('Error saving user data to Firestore: $e');
    }
  }

  // ✅ Firestore: Load user data
  Future<void> _loadUserDataFromFirestore() async {
    if (user == null) return;
    
    try {
      final snapshot = await _firestore.collection('users').doc(user!.uid).get();

      if (!snapshot.exists) {
        // First time user, initialize their document
        await _initializeUserInFirestore();
        return;
      }
      
      final data = snapshot.data()!;

      points = data['points'] ?? 0;
      history.clear();
      
      if (data['activities'] != null) {
        history.addAll((data['activities'] as List<dynamic>).map((a) =>
            CompletedActivity(
              activityId: a['id'],
              date: DateTime.parse(a['date']),
            )));
      }

      update();
    } catch (e) {
      print('Error loading user data from Firestore: $e');
    }
  }

  bool isActivityDoneToday(String activityId) {
    return history.any((activity) =>
    activity.activityId == activityId &&
        DateFormat('yyyy-MM-dd').format(activity.date) == _todayKey);
  }

  Future<void> completeActivity(String activityId) async {
    if (isActivityDoneToday(activityId)) return;

    final activity = activities.firstWhere((a) => a.id == activityId);
    final completedActivity = CompletedActivity(activityId: activityId, date: DateTime.now());

    history.add(completedActivity);
    points += activity.points;

    await _saveUserDataToFirestore(); // ✅ Sync immediately
    update();
  }

  void toggleSelect(String activityId) {
    if (isActivityDoneToday(activityId)) return;
    if (selectedActivitiesToday.contains(activityId)) {
      selectedActivitiesToday.remove(activityId);
    } else {
      selectedActivitiesToday.add(activityId);
    }
    update();
  }

  bool isSelected(String activityId) => selectedActivitiesToday.contains(activityId);

  Future<void> saveSelectedToday() async {
    if (selectedActivitiesToday.isEmpty) return;
    for (final activityId in selectedActivitiesToday.toList()) {
      if (!isActivityDoneToday(activityId)) {
        await completeActivity(activityId);
      }
    }
    selectedActivitiesToday.clear();
    await _saveUserDataToFirestore(); // ✅ Sync after save
    update();
  }

  void setHistoryFilter(String filter) {
    if (filter == historyFilter) return;
    historyFilter = filter;
    final now = DateTime.now();
    if (filter == 'day') {
      selectedDay = DateTime(now.year, now.month, now.day);
    } else if (filter == 'month') {
      selectedMonth = DateTime(now.year, now.month, 1);
    } else if (filter == 'year') {
      selectedYear = now.year;
    }
    update();
  }

  void setHistoryDay(DateTime day) {
    selectedDay = DateTime(day.year, day.month, day.day);
    update();
  }

  void setHistoryMonth(DateTime month) {
    selectedMonth = DateTime(month.year, month.month, 1);
    update();
  }

  void setHistoryYear(int year) {
    selectedYear = year;
    update();
  }

  List<BadgeModel> get badges {
    final earnedBadges = <BadgeModel>[];
    if (points >= 250) earnedBadges.add(const BadgeModel(tier: BadgeTier.bronze, threshold: 250));
    if (points >= 600) earnedBadges.add(const BadgeModel(tier: BadgeTier.silver, threshold: 600));
    if (points >= 1000) earnedBadges.add(const BadgeModel(tier: BadgeTier.gold, threshold: 1000));
    return earnedBadges;
  }

  List<EcoTip> personalizedTips() {
    final completedToday = activities
        .where((activity) => isActivityDoneToday(activity.id))
        .map((activity) => activity.id)
        .toSet();

    if (completedToday.isEmpty) return tips.take(3).toList();

    final matchingTips = tips.where((tip) =>
        tip.tags.any((tag) => completedToday.contains(_mapTagToActivity(tag)))).toList();

    return matchingTips.isNotEmpty
        ? matchingTips.take(3).toList()
        : tips.take(3).toList();
  }

  String _mapTagToActivity(String tag) {
    switch (tag) {
      case 'biking':
        return 'bike';
      case 'bags':
      case 'reusable':
        return 'bags';
      case 'tree':
        return 'tree';
      case 'transport':
      case 'public_transport':
      case 'bus':
      case 'train':
        return 'public_transport';
      case 'compost':
        return 'compost';
      case 'water':
      case 'water_saving':
        return 'water';
      case 'energy':
      case 'power':
      case 'energy_saving':
        return 'energy';
      case 'plastic':
      case 'no_plastic':
        return 'no_plastic';
      case 'carpool':
        return 'carpool';
      default:
        return tag;
    }
  }
}
