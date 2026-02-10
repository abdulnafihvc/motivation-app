import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../firebase_options.dart';

/// Firebase service wrapper for centralized Firebase access
class FirebaseService {
  static FirebaseService? _instance;
  static FirebaseService get instance => _instance!;

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  FirebaseService._({
    required FirebaseAuth auth,
    required FirebaseFirestore firestore,
  })  : _auth = auth,
        _firestore = firestore;

  /// Initialize Firebase
  static Future<FirebaseService> initialize() async {
    if (_instance != null) return _instance!;

    try {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
    } catch (e) {
      // If Firebase initialization fails (mock mode), continue anyway
      print('⚠️ Firebase initialization failed (using mock mode): $e');
    }

    _instance = FirebaseService._(
      auth: FirebaseAuth.instance,
      firestore: FirebaseFirestore.instance,
    );

    // Configure Firestore settings
    try {
      _instance!._firestore.settings = const Settings(
        persistenceEnabled: true,
        cacheSizeBytes: Settings.CACHE_SIZE_UNLIMITED,
      );
    } catch (e) {
      print('⚠️ Firestore settings failed (mock mode): $e');
    }

    return _instance!;
  }

  /// Get FirebaseAuth instance
  FirebaseAuth get auth => _auth;

  /// Get FirebaseFirestore instance
  FirebaseFirestore get firestore => _firestore;

  /// Get current user ID
  String? get currentUserId => _auth.currentUser?.uid;

  /// Check if user is signed in
  bool get isSignedIn => _auth.currentUser != null;

  /// Collection references
  CollectionReference get usersCollection => _firestore.collection('users');
  CollectionReference get habitsCollection => _firestore.collection('habits');
  CollectionReference get seasonsCollection => _firestore.collection('seasons');
  CollectionReference get seasonHistoryCollection =>
      _firestore.collection('seasonHistory');
  CollectionReference get weeklyGroupsCollection =>
      _firestore.collection('weeklyGroups');
  CollectionReference get dailyCoinsCollection =>
      _firestore.collection('dailyCoins');
  CollectionReference get supportActionsCollection =>
      _firestore.collection('supportActions');
  CollectionReference get notificationsCollection =>
      _firestore.collection('notifications');

  /// Sign out
  Future<void> signOut() async {
    await _auth.signOut();
  }
}
