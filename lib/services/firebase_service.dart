import 'package:firebase_auth/firebase_auth.dart' as auth;
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/focus_session.dart';
import '../models/sensor_data.dart';

class FirebaseService {
  final auth.FirebaseAuth _auth = auth.FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Authentification
  Future<auth.User?> signInWithEmailAndPassword(
    String email,
    String password,
  ) async {
    try {
      auth.UserCredential result = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      return result.user;
    } catch (e) {
      print('Erreur de connexion: $e');
      return null;
    }
  }

  Future<auth.User?> registerWithEmailAndPassword(
    String email,
    String password,
  ) async {
    try {
      auth.UserCredential result = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      // Créer le document utilisateur
      auth.User? user = result.user;
      if (user != null) {
        await _firestore.collection('users').doc(user.uid).set({
          'uid': user.uid,
          'email': user.email,
          'displayName': user.displayName,
          'createdAt': DateTime.now().toIso8601String(),
        });
      }

      return user;
    } catch (e) {
      print('Erreur d\'inscription: $e');
      return null;
    }
  }

  Future<void> signOut() async {
    try {
      await _auth.signOut();
    } catch (e) {
      print('Erreur de déconnexion: $e');
    }
  }

  auth.User? getCurrentUser() {
    return _auth.currentUser;
  }

  Stream<auth.User?> authStateChanges() {
    return _auth.authStateChanges();
  }

  // Sessions de concentration
  Future<void> saveFocusSession(FocusSession session) async {
    try {
      await _firestore
          .collection('focus_sessions')
          .doc(session.id)
          .set(session.toMap());
    } catch (e) {
      print('Erreur sauvegarde session: $e');
    }
  }

  Future<List<FocusSession>> getUserSessions(String userId) async {
    try {
      QuerySnapshot snapshot = await _firestore
          .collection('focus_sessions')
          .where('userId', isEqualTo: userId)
          .orderBy('startTime', descending: true)
          .get();

      return snapshot.docs
          .map(
            (doc) => FocusSession.fromMap(doc.data() as Map<String, dynamic>),
          )
          .toList();
    } catch (e) {
      print('Erreur récupération sessions: $e');
      return [];
    }
  }

  Future<FocusSession?> getCurrentSession(String userId) async {
    try {
      QuerySnapshot snapshot = await _firestore
          .collection('focus_sessions')
          .where('userId', isEqualTo: userId)
          .where('isCompleted', isEqualTo: false)
          .limit(1)
          .get();

      if (snapshot.docs.isNotEmpty) {
        return FocusSession.fromMap(
          snapshot.docs.first.data() as Map<String, dynamic>,
        );
      }
      return null;
    } catch (e) {
      print('Erreur récupération session active: $e');
      return null;
    }
  }

  // Données des capteurs
  Future<void> saveSensorData(SensorData data) async {
    try {
      await _firestore.collection('sensor_data').add(data.toMap());
    } catch (e) {
      print('Erreur sauvegarde données capteur: $e');
    }
  }

  // Statistiques
  Future<Map<String, dynamic>> getUserStats(String userId) async {
    try {
      // Récupérer les sessions des 7 derniers jours
      DateTime weekAgo = DateTime.now().subtract(Duration(days: 7));

      QuerySnapshot snapshot = await _firestore
          .collection('focus_sessions')
          .where('userId', isEqualTo: userId)
          .where('startTime', isGreaterThanOrEqualTo: weekAgo.toIso8601String())
          .get();

      List<FocusSession> sessions = snapshot.docs
          .map(
            (doc) => FocusSession.fromMap(doc.data() as Map<String, dynamic>),
          )
          .toList();

      int totalFocusTime = sessions.fold(
        0,
        (sum, session) => sum + session.actualDuration,
      );
      int totalDistractions = sessions.fold(
        0,
        (sum, session) => sum + session.distractionCount,
      );
      double avgConcentration = sessions.isEmpty
          ? 0.0
          : sessions.fold(
                  0.0,
                  (sum, session) => sum + session.concentrationScore,
                ) /
                sessions.length;

      return {
        'totalFocusTime': totalFocusTime,
        'totalDistractions': totalDistractions,
        'avgConcentration': avgConcentration,
        'sessionCount': sessions.length,
      };
    } catch (e) {
      print('Erreur récupération statistiques: $e');
      return {
        'totalFocusTime': 0,
        'totalDistractions': 0,
        'avgConcentration': 0.0,
        'sessionCount': 0,
      };
    }
  }
}
