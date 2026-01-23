import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:intl/intl.dart';

// App models - data structures
import '../models/activity.dart';
import '../models/badge.dart';
import '../models/completed_activity.dart';
import '../models/tip.dart';
import '../services/tips_service.dart';


class AppController extends GetxController {
  final TipsService tipsService;
  AppController({required this.tipsService});

  // Firebase services - these connect to Google's servers
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // App state - these variables store current app data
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

  // Used by: Home screen to show activity cards, Dashboard to show history
  final List<ActivityDef> activities = const [
    ActivityDef(id: 'recycle', title: 'Recycling', points: 4),
    ActivityDef(id: 'tree', title: 'Tree Planting', points: 5),
    ActivityDef(id: 'bags', title: 'Reusable Bags', points: 2),
    ActivityDef(id: 'compost', title: 'Composting', points: 1),
    ActivityDef(id: 'water', title: 'Water Saving', points: 5),
    ActivityDef(id: 'energy', title: 'Energy Saving', points: 4),
    ActivityDef(id: 'no_plastic', title: 'No Plastic Use',points: 5),
    ActivityDef(id: 'carpool', title: 'Carpooling', points: 2),
  ];

  // User's data that gets saved to database
  final List<CompletedActivity> history = <CompletedActivity>[];
  final List<EcoTip> tips = <EcoTip>[];

  // Used by: isActivityDoneToday() to check if activity was done today
  String get _todayKey => DateFormat('yyyy-MM-dd').format(DateTime.now());

  /// Called when app starts - sets up everything
  Future<void> load() async {
    _auth.authStateChanges().listen((User? firebaseUser) async {
      user = firebaseUser;   // Update current user
      if (firebaseUser == null) {
        points = 0;
        history.clear();
        selectedActivitiesToday.clear();
      } else {
        await _loadUserDataFromFirestore(); // Load user data automatically
      }
      update();
    });
    final loadedTips = await tipsService.loadTips();
    tips
      ..clear()
      ..addAll(loadedTips);

    _isInitialized = true;
  }

  // Handle Google Sign-In process
  Future<String?> signInWithGoogle() async {
    try {
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
      if (googleUser == null) return 'Sign in cancelled';

      // Step 2: Get authentication tokens from Google
      final GoogleSignInAuthentication googleAuth = await googleUser.authentication;
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      // Step 3: Sign in to Firebase with Google credentials
      await _auth.signInWithCredential(credential);
      user = _auth.currentUser; // Store the logged-in user

      // Step 4: Create user document in database if first time
      await _initializeUserInFirestore();

      update(); // Refresh UI to show home screen
      return null; // Success - no error
    } on FirebaseAuthException catch (e) {
      return e.message ?? 'Google sign in failed'; // Firebase error
    } catch (e) {
      return 'An error occurred during Google sign in'; // Other errors
    }
  }

  /// Log out current user
  Future<void> logout() async {
    await _saveUserDataToFirestore();
    await _googleSignIn.signOut();
    await _auth.signOut();
  }

  /// Create user document in database for first-time users
  Future<void> _initializeUserInFirestore() async {
    if (user == null) return; // No user logged in
    
    try {
      // Get reference to user's document in 'users' collection
      final userDoc = _firestore.collection('users').doc(user!.uid);
      final snapshot = await userDoc.get();

      if (!snapshot.exists) {
        // First time user - create new document with default data
        await userDoc.set({
          'email': user!.email ?? '',
          'displayName': user!.displayName ?? 'EcoSteps User',
          'points': 0,
          'activities': <Map<String, dynamic>>[],        // No completed activities yet
          'badges': <String>[],
          'createdAt': FieldValue.serverTimestamp(),
          'updatedAt': FieldValue.serverTimestamp(),
        });
        debugPrint('User document initialized successfully');
      }
    } catch (e) {
      // debugPrint('Error initializing user in Firestore: $e');
      // Don't crash app if database fails - user can still use app offline
    }
  }

  /// Save user's current progress to database
  Future<void> _saveUserDataToFirestore() async {
    if (user == null) return;
    int retryCount = 0;
    const maxRetries = 3; // Try 3 times if network fails
    
    while (retryCount < maxRetries) {
      try {
        // Prepare data to save
        final data = {
          'email': user!.email,
          'displayName': user!.displayName ?? 'EcoSteps User',
          'points': points,
          'activities': history.map((a) => {
            'id': a.activityId,
            'date': a.date.toIso8601String(),
          }).toList(),
          'badges': badges.map((b) => b.tier.name).toList(),
          'updatedAt': FieldValue.serverTimestamp(),
        };

        // Save to database (merge: true means update existing data, don't replace)
        await _firestore.collection('users').doc(user!.uid).set(
          data, 
          SetOptions(merge: true), // Don't delete other fields
        );
        return;
      } catch (e) {
        retryCount++;
        // debugPrint('Error saving user data to Firestore (attempt $retryCount): $e');
        if (retryCount >= maxRetries) {
          // debugPrint('Failed to save user data after $maxRetries attempts');
          return; // Give up after 3 attempts
        }
        
        // Wait before trying again (1s, 2s, 3s)
        await Future.delayed(Duration(seconds: retryCount));
      }
    }
  }


  Future<void> _loadUserDataFromFirestore() async {
    if (user == null) return;
    try {
      final snapshot = await _firestore.collection('users').doc(user!.uid).get();
      if (!snapshot.exists) {
        // First time user - create new document
        await _initializeUserInFirestore();
        return;
      }
      
      final data = snapshot.data();
      if (data == null) {
        // debugPrint('User document exists but has no data');
        await _initializeUserInFirestore();
        return;
      }
      points = (data['points'] as num?)?.toInt() ?? 0;
      history.clear();

      // Load completed activities from database
      if (data['activities'] != null && data['activities'] is List) {
        try {
          final activitiesList = data['activities'] as List<dynamic>;
          for (final activityData in activitiesList) {
            // Check if activity data is valid before adding
            if (activityData is Map<String, dynamic> && 
                activityData['id'] != null && 
                activityData['date'] != null) {
              history.add(CompletedActivity(
                activityId: activityData['id'] as String,        // Activity type
                date: DateTime.parse(activityData['date'] as String), // When completed
              ));
            }
          }
        } catch (e) {
          // debugPrint('Error parsing activities data: $e');
        }
      }
      update();
    } catch (e) {
      // debugPrint('Error loading user data from Firestore: $e');
      points = 0;
      history.clear();
      update();
    }
  }

  /// Check if user already completed this activity today
  bool isActivityDoneToday(String activityId) {
    return history.any((activity) =>
    activity.activityId == activityId &&
        DateFormat('yyyy-MM-dd').format(activity.date) == _todayKey);
  }

  /// Mark an activity as completed and award points
  Future<void> completeActivity(String activityId) async {
    if (isActivityDoneToday(activityId)) return;

    // Find the activity definition to get point value
    final activity = activities.firstWhere((a) => a.id == activityId);
    final completedActivity = CompletedActivity(activityId: activityId, date: DateTime.now());

    history.add(completedActivity);
    points += activity.points;

    await _saveUserDataToFirestore();
    update();
  }

  /// Toggle activity selection
  void toggleSelect(String activityId) {
    if (isActivityDoneToday(activityId)) return;
    if (selectedActivitiesToday.contains(activityId)) {
      selectedActivitiesToday.remove(activityId); // Deselect if already selected
    } else {
      selectedActivitiesToday.add(activityId);    // Select if not selected
    }
    update();
  }
  bool isSelected(String activityId) => selectedActivitiesToday.contains(activityId);

  /// Complete all selected activities at once
  Future<bool> saveSelectedToday() async {
    if (selectedActivitiesToday.isEmpty) return false;
    // final activitiesCount = selectedActivitiesToday.length;

    // Complete each selected activity
    for (final activityId in selectedActivitiesToday.toList()) {
      if (!isActivityDoneToday(activityId)) {
        await completeActivity(activityId);
      }
    }
    selectedActivitiesToday.clear();
    await _saveUserDataToFirestore();
    update();
    
    return true; // Successfully saved activities
  }

  /// Show activities from different time periods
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

  ///Dashboard screen date picker
  void setHistoryDay(DateTime day) {
    selectedDay = DateTime(day.year, day.month, day.day);
    update();
  }
  void setHistoryMonth(DateTime month) {
    selectedMonth = DateTime(month.year, month.month, 1);
    update(); // Refresh dashboard to show activities from selected month
  }
  void setHistoryYear(int year) {
    selectedYear = year;
    update(); // Refresh dashboard to show activities from selected year
  }

  /// Calculate which badges user has earned based on points
  List<BadgeModel> get badges {
    final earnedBadges = <BadgeModel>[];
    if (points >= 250) earnedBadges.add(const BadgeModel(tier: BadgeTier.bronze, threshold: 250));
    if (points >= 600) earnedBadges.add(const BadgeModel(tier: BadgeTier.silver, threshold: 600));
    if (points >= 1000) earnedBadges.add(const BadgeModel(tier: BadgeTier.gold, threshold: 1000));
    return earnedBadges;
  }

  /// Get personalized eco tips based on user's completed activities
  List<EcoTip> personalizedTips() {
    // Get list of activities user completed today
    final completedToday = activities
        .where((activity) => isActivityDoneToday(activity.id))
        .map((activity) => activity.id)
        .toSet();

    if (completedToday.isEmpty) return tips.take(3).toList();

    // Find tips that match user's completed activities
    final matchingTips = tips.where((tip) =>
        tip.tags.any((tag) => completedToday.contains(_mapTagToActivity(tag)))).toList();

    return matchingTips.isNotEmpty
        ? matchingTips.take(3).toList()
        : tips.take(3).toList();
  }

  ///personalizedTips() to match tips with completed activities
  String _mapTagToActivity(String tag) {
    switch (tag) {
      case 'bags':
      case 'reusable':
        return 'bags';
      case 'tree':
        return 'tree';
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
