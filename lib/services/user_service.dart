import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class UserService {
  late FirebaseFirestore _db;
  late FirebaseAuth _auth;

  UserService({FirebaseFirestore? db, FirebaseAuth? auth}) {
    _db = db ?? FirebaseFirestore.instance;
    _auth = auth ?? FirebaseAuth.instance;
  }

  User? get currentUser => _auth.currentUser;
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  // Aligned with user_service.dart and signup_view.dart creation flow
  Future<UserCredential> signUp(String email, String password, String username) async {
    username = username.trim();
    email = email.trim();

    // 1. Initial existence checks (passing a placeholder or empty string for uid during creation)
    if (await isUsernameTaken(username, '')) {
      throw Exception('Username is already taken.');
    }

    if (await isEmailTaken(email, '')) {
      throw Exception('Email is already taken.');
    }

    // 2. Create the credentials within Firebase Authentication
    UserCredential creds = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );

    final uid = creds.user!.uid;

    // 3. Keep display name properties updated
    await creds.user!.updateDisplayName(username);

    // 4. Save the payload to your Firestore users collection
    final payload = <String, dynamic>{
      'username': username,
      'lower_username': username.toLowerCase(),
      'email': email,
      'lower_email': email.toLowerCase(),
    };

    await _db.collection('users').doc(uid).set(payload);

    return creds;
  }

  Future<UserCredential> signIn(String email, String password) async {
    return await _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
  }

  Future<void> signOut() async {
    await _auth.signOut();
  }

  Future<void> publishQuizToCloud(Map<String, dynamic> quizData) async {
    final user = _auth.currentUser;
    if (user == null) {
      throw Exception('User not logged in.');
    }

    final docRef = _db.collection('quizzes').doc();

    final payload = <String, dynamic>{
      'id': docRef.id,
      'userId': user.uid,
      'username': user.displayName ?? 'Anonymous',
      'title': quizData['title'],
      'description': quizData['description'],
      'timeLimit': quizData['timeLimit'],
      'date': DateTime.now().toString(),
      'questions': quizData['questions'],
      'totalAttempts': 0,
      'sumRatings': 0,
      'totalRatings': 0,
      'sumScores': 0,
    };
    await docRef.set(payload);
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> getPublicQuizzes() {
    return _db.collection('quizzes').snapshots();
  }

  Future<void> recordCloudAttemptAndRating(String quizId, int score, double rating) async {
    final docRef = _db.collection('quizzes').doc(quizId);

    await _db.runTransaction((transaction) async {
      final snapshot = await transaction.get(docRef);
      if (!snapshot.exists) {
        throw Exception('Target cloud quiz structural log record does not exist.');
      }

      final data = snapshot.data();
      final int currentAttempts = data?['totalAttempts'] ?? 0;
      final int currentTotalRatings = data?['totalRatings'] ?? 0;
      final num currentSumRatings = data?['sumRatings'] ?? 0;
      final num currentSumScores = data?['sumScores'] ?? 0;

      transaction.update(docRef, {
        'totalAttempts': currentAttempts + 1,
        'totalRatings': currentTotalRatings + 1,
        'sumRatings': currentSumRatings + rating,
        'sumScores': currentSumScores + score,
      });
    });
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> getMyPublishedStats() {
    final user = _auth.currentUser;
    if (user == null) {
      throw Exception('User must be authenticated to pull personal cloud metrics.');
    }

    return _db.collection('quizzes')
        .where('authorId', isEqualTo: user.uid)
        .snapshots();
  }

  Future<bool> isEmailTaken(String email, String uid) async {
    final lowerEmail = email.trim().toLowerCase();
    final result = await _db.collection('users').where('lower_email', isEqualTo: lowerEmail).limit(1).get();

    if (result.docs.isEmpty) {
      return false;
    }

    return result.docs.first.id != uid;
  }

  Future<bool> isUsernameTaken(String username, String uid) async {
    final lowerUsername = username.trim().toLowerCase();
    final result = await _db.collection('users').where('lower_username', isEqualTo: lowerUsername).limit(1).get();

    if (result.docs.isEmpty) {
      return false;
    }

    return result.docs.first.id != uid;
  }
}