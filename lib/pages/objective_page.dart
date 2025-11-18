import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/firebase_service.dart';
import '../models/focus_session.dart';

class ObjectivePage extends StatefulWidget {
  const ObjectivePage({super.key});

  @override
  State<ObjectivePage> createState() => _ObjectivePageState();
}

class _ObjectivePageState extends State<ObjectivePage> {
  final FirebaseService _firebaseService = FirebaseService();

  int _selectedDuration = 30; // minutes
  bool _isLoading = false;
  bool _hasActiveSession = false;

  final List<int> _durations = [15, 30, 45, 60, 90, 120];

  @override
  void initState() {
    super.initState();
    _checkActiveSession();
  }

  Future<void> _checkActiveSession() async {
    String userId = FirebaseAuth.instance.currentUser?.uid ?? '';
    if (userId.isNotEmpty) {
      final session = await _firebaseService.getCurrentSession(userId);
      setState(() {
        _hasActiveSession = session != null;
      });
    }
  }

  Future<void> _startFocusSession() async {
    setState(() => _isLoading = true);

    try {
      String userId = FirebaseAuth.instance.currentUser?.uid ?? '';
      if (userId.isEmpty) return;

      // Créer une nouvelle session
      FocusSession newSession = FocusSession(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        userId: userId,
        startTime: DateTime.now(),
        targetDuration: _selectedDuration,
        actualDuration: 0,
        distractionCount: 0,
        concentrationScore: 1.0,
        distractingSites: [],
        isCompleted: false,
      );

      await _firebaseService.saveFocusSession(newSession);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Session de concentration démarrée!'),
          backgroundColor: Colors.green,
        ),
      );

      Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur: $e'), backgroundColor: Colors.red),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: const Text('Définir un objectif'),
        backgroundColor: Colors.blue[600],
        foregroundColor: Colors.white,
      ),
      body: _hasActiveSession
          ? _buildActiveSessionMessage()
          : _buildObjectiveForm(),
    );
  }

  Widget _buildActiveSessionMessage() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.timer, size: 80, color: Colors.orange[600]),
            const SizedBox(height: 20),
            Text(
              'Session en cours',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.orange[600],
              ),
            ),
            const SizedBox(height: 10),
            const Text(
              'Vous avez déjà une session de concentration active.\nTerminez-la avant d\'en commencer une nouvelle.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16, color: Colors.grey),
            ),
            const SizedBox(height: 30),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue[600],
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text('Retour au dashboard'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildObjectiveForm() {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header
          Icon(Icons.flag, size: 80, color: Colors.blue[600]),
          const SizedBox(height: 20),
          Text(
            'Choisissez votre objectif',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: Colors.blue[800],
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'Sélectionnez la durée de votre session de concentration',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 16, color: Colors.grey[600]),
          ),
          const SizedBox(height: 40),

          // Durée sélectionnée
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 10,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: Column(
              children: [
                const Text(
                  'Durée sélectionnée',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 15),
                Text(
                  '$_selectedDuration minutes',
                  style: TextStyle(
                    fontSize: 36,
                    fontWeight: FontWeight.bold,
                    color: Colors.blue[600],
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  _getDurationDescription(_selectedDuration),
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                ),
              ],
            ),
          ),
          const SizedBox(height: 30),

          // Options de durée
          const Text(
            'Choisissez une durée:',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 15),

          // Grid de durées
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              childAspectRatio: 1.5,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
            ),
            itemCount: _durations.length,
            itemBuilder: (context, index) {
              int duration = _durations[index];
              bool isSelected = duration == _selectedDuration;

              return GestureDetector(
                onTap: () => setState(() => _selectedDuration = duration),
                child: Container(
                  decoration: BoxDecoration(
                    color: isSelected ? Colors.blue[600] : Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isSelected ? Colors.blue[600]! : Colors.grey[300]!,
                    ),
                  ),
                  child: Center(
                    child: Text(
                      '$duration min',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: isSelected ? Colors.white : Colors.black,
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 30),

          // Bouton démarrer
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _isLoading ? null : _startFocusSession,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green[600],
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: _isLoading
                  ? const CircularProgressIndicator(color: Colors.white)
                  : const Text(
                      'Démarrer la session',
                      style: TextStyle(fontSize: 18),
                    ),
            ),
          ),
        ],
      ),
    );
  }

  String _getDurationDescription(int minutes) {
    switch (minutes) {
      case 15:
        return 'Courte session - Idéal pour une tâche rapide';
      case 30:
        return 'Session standard - Bon équilibre concentration/repos';
      case 45:
        return 'Session prolongée - Pour les tâches complexes';
      case 60:
        return 'Session d\'une heure - Travail profond';
      case 90:
        return 'Session longue - Projets importants';
      case 120:
        return 'Session marathon - Pour les défis majeurs';
      default:
        return 'Session personnalisée';
    }
  }
}
