import 'package:cloud_firestore/cloud_firestore.dart';

class UserStore {
  static final _db = FirebaseFirestore.instance;

  // Add activity
  static Future<void> addActivity(Map<String, dynamic> activity) async {
    try {
      print("🔥 Attempting to write activity: $activity");
      await _db.collection('activities').add(activity);
      print("✅ Firestore write success!");
    } catch (e) {
      print("❌ Firestore write failed: $e");
    }  }

  // Fetch all activities
  static Future<List<Map<String, dynamic>>> getActivities() async {
    try {
      final snapshot = await _db.collection('activities').get();
      print("📡 Loaded ${snapshot.docs.length} docs from Firestore");
      return snapshot.docs.map((doc) => doc.data()).toList();
    } catch (e) {
      print("❌ Firestore read failed: $e");
      return [];
    }
  }

  // Real-time stream (optional)
  static Stream<List<Map<String, dynamic>>> activityStream() {
    return _db.collection('activities').snapshots().map(
            (snapshot) => snapshot.docs.map((doc) => doc.data()).toList());
  }
}
