# Firestore Integration - Complete Setup Guide

## ✅ What's Already Implemented

Your app now has **full Firestore integration** with automatic data persistence! Here's what works:

### 🔄 Automatic Data Sync

1. **On Login** (Google Sign-In)
   - User document is created in Firestore (if first time)
   - All previous data is automatically loaded
   - Points, activities, and badges are restored

2. **On Activity Completion**
   - Data is saved immediately to Firestore
   - No data loss even if app crashes

3. **On "Save Selected" Button**
   - All selected activities are saved
   - Data syncs to Firestore automatically

4. **On Logout**
   - All current progress is saved to Firestore
   - User can login from any device and continue

---

## 📊 Firestore Data Structure

```
users (collection)
  └── {userId} (document)
      ├── email: "user@gmail.com"
      ├── displayName: "John Doe"
      ├── photoURL: "https://..."
      ├── points: 150
      ├── activities: [
      │     {
      │       id: "recycle",
      │       date: "2024-11-01T10:30:00.000Z"
      │     },
      │     {
      │       id: "tree",
      │       date: "2024-11-01T14:20:00.000Z"
      │     }
      │   ]
      ├── badges: ["bronze", "silver"]
      ├── createdAt: Timestamp
      └── updatedAt: Timestamp
```

---

## 🔧 Firebase Console Setup

### Step 1: Enable Firestore Database

1. Go to [Firebase Console](https://console.firebase.google.com/)
2. Select your project
3. Click **Firestore Database** in the left menu
4. Click **Create Database**
5. Choose **Start in production mode**
6. Select your preferred location (closest to your users)
7. Click **Enable**

### Step 2: Set Security Rules

1. In Firestore Database, go to the **Rules** tab
2. Copy the rules from `firestore.rules` file
3. Or paste this directly:

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    // Users can only access their own data
    match /users/{userId} {
      allow read, write: if request.auth != null && request.auth.uid == userId;
    }
    
    // Deny all other access
    match /{document=**} {
      allow read, write: if false;
    }
  }
}
```

4. Click **Publish**

### Step 3: Test the Integration

1. Run your app: `flutter run`
2. Sign in with Google
3. Complete some activities
4. Go to Firebase Console → Firestore Database
5. You should see a `users` collection with your user data!

---

## 🎯 How It Works

### When User Completes an Activity:

```dart
// In app_controller.dart
Future<void> completeActivity(String activityId) async {
  // Add to local memory
  history.add(completedActivity);
  points += activity.points;
  
  // ✅ Immediately save to Firestore
  await _saveUserDataToFirestore();
  update();
}
```

### When User Clicks "Save Selected":

```dart
Future<void> saveSelectedToday() async {
  for (final activityId in selectedActivitiesToday.toList()) {
    await completeActivity(activityId); // Each saves to Firestore
  }
  selectedActivitiesToday.clear();
  
  // ✅ Final sync to Firestore
  await _saveUserDataToFirestore();
  update();
}
```

### When User Logs In:

```dart
_auth.authStateChanges().listen((User? firebaseUser) async {
  user = firebaseUser;
  if (firebaseUser != null) {
    // ✅ Automatically load all saved data
    await _loadUserDataFromFirestore();
  }
  update();
});
```

### When User Logs Out:

```dart
Future<void> logout() async {
  // ✅ Save everything before logout
  await _saveUserDataToFirestore();
  await _googleSignIn.signOut();
  await _auth.signOut();
}
```

---

## 🔒 Security Features

✅ **User Isolation**: Each user can only access their own data  
✅ **Authentication Required**: Must be logged in to read/write  
✅ **Server Timestamps**: Accurate time tracking  
✅ **Error Handling**: Graceful failures with console logs  

---

## 📱 User Experience

### First Time User:
1. Signs in with Google
2. New document created in Firestore
3. Starts with 0 points
4. Empty activity history

### Returning User:
1. Signs in with Google
2. App automatically loads their data
3. All points restored
4. All activity history restored
5. All badges restored

### Multi-Device Support:
- User can login on Phone A, complete activities
- Logout and login on Phone B
- All data is there! 🎉

---

## 🐛 Troubleshooting

### Data Not Saving?

1. **Check Firebase Console**
   - Go to Firestore Database
   - Look for `users` collection
   - Check if your user document exists

2. **Check App Logs**
   - Look for error messages in console
   - Errors are prefixed with "Error saving/loading..."

3. **Verify Internet Connection**
   - Firestore requires internet to sync
   - Data is cached locally until connection is restored

### Data Not Loading?

1. **Check Security Rules**
   - Make sure rules allow authenticated users
   - Verify `request.auth.uid == userId`

2. **Check User Authentication**
   - User must be logged in
   - Check if `user` is not null

---

## 🚀 What's Next?

### Optional Enhancements:

1. **Offline Support**
   ```dart
   // Enable offline persistence
   FirebaseFirestore.instance.settings = const Settings(
     persistenceEnabled: true,
   );
   ```

2. **Real-time Sync**
   - Use `.snapshots()` instead of `.get()` for live updates
   - Data updates automatically across devices

3. **Backup & Export**
   - Add feature to export user data as JSON
   - Allow users to download their activity history

4. **Analytics**
   - Track most popular activities
   - Show user statistics over time

---

## ✅ Summary

Your app now has **complete Firestore integration**:

- ✅ Data saves automatically on every activity
- ✅ Data loads automatically on login
- ✅ Data persists across app restarts
- ✅ Data syncs across multiple devices
- ✅ Secure user-specific data storage
- ✅ Proper error handling

**You're all set!** 🎉
