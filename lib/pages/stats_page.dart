import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/firebase_service.dart';
import '../models/focus_session.dart';

class StatsPage extends StatefulWidget {
  const StatsPage({super.key});

  @override
  State<StatsPage> createState() => _StatsPageState();
}

class _StatsPageState extends State<StatsPage> {
  final FirebaseService _firebaseService = FirebaseService();

  List<FocusSession> _sessions = [];
  bool _isLoading = true;
  String _selectedPeriod = 'semaine';

  @override
  void initState() {
    super.initState();
    _loadSessions();
  }

  Future<void> _loadSessions() async {
    setState(() => _isLoading = true);

    try {
      String userId = FirebaseAuth.instance.currentUser?.uid ?? '';
      if (userId.isNotEmpty) {
        final sessions = await _firebaseService.getUserSessions(userId);
        setState(() {
          _sessions = sessions;
          _isLoading = false;
        });
      }
    } catch (e) {
      print('Erreur chargement sessions: $e');
      setState(() => _isLoading = false);
    }
  }

  List<FocusSession> _getFilteredSessions() {
    DateTime now = DateTime.now();
    DateTime startDate;

    switch (_selectedPeriod) {
      case 'jour':
        startDate = DateTime(now.year, now.month, now.day);
        break;
      case 'semaine':
        startDate = now.subtract(Duration(days: 7));
        break;
      case 'mois':
        startDate = DateTime(now.year, now.month, 1);
        break;
      default:
        startDate = now.subtract(Duration(days: 7));
    }

    return _sessions
        .where((session) => session.startTime.isAfter(startDate))
        .toList();
  }

  Map<String, dynamic> _calculateStats(List<FocusSession> sessions) {
    if (sessions.isEmpty) {
      return {
        'totalTime': 0,
        'avgSession': 0,
        'totalDistractions': 0,
        'avgConcentration': 0.0,
        'completedSessions': 0,
        'totalSessions': sessions.length,
      };
    }

    int totalTime = sessions.fold(
      0,
      (sum, session) => sum + session.actualDuration,
    );
    double avgSession = totalTime / sessions.length;
    int totalDistractions = sessions.fold(
      0,
      (sum, session) => sum + session.distractionCount,
    );
    double avgConcentration =
        sessions.fold(0.0, (sum, session) => sum + session.concentrationScore) /
        sessions.length;
    int completedSessions = sessions
        .where((session) => session.isCompleted)
        .length;

    return {
      'totalTime': totalTime,
      'avgSession': avgSession.round(),
      'totalDistractions': totalDistractions,
      'avgConcentration': avgConcentration,
      'completedSessions': completedSessions,
      'totalSessions': sessions.length,
    };
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: const Text('Statistiques'),
        backgroundColor: Colors.blue[600],
        foregroundColor: Colors.white,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadSessions,
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Sélecteur de période
                    _buildPeriodSelector(),
                    const SizedBox(height: 20),

                    // Statistiques principales
                    _buildMainStats(),
                    const SizedBox(height: 20),

                    // Graphique de concentration
                    _buildConcentrationChart(),
                    const SizedBox(height: 20),

                    // Historique des sessions
                    _buildSessionHistory(),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildPeriodSelector() {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: ['jour', 'semaine', 'mois'].map((period) {
          bool isSelected = period == _selectedPeriod;
          return Expanded(
            child: GestureDetector(
              onTap: () => setState(() => _selectedPeriod = period),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  color: isSelected ? Colors.blue[600] : Colors.transparent,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  period == 'jour'
                      ? 'Aujourd\'hui'
                      : period == 'semaine'
                      ? '7 jours'
                      : 'Ce mois',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: isSelected ? Colors.white : Colors.grey[600],
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildMainStats() {
    final sessions = _getFilteredSessions();
    final stats = _calculateStats(sessions);

    return Container(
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Statistiques ${_selectedPeriod == 'jour'
                ? 'd\'aujourd\'hui'
                : _selectedPeriod == 'semaine'
                ? 'des 7 derniers jours'
                : 'du mois'}',
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 20),

          Row(
            children: [
              Expanded(
                child: _buildStatCard(
                  'Temps total',
                  '${stats['totalTime']} min',
                  Icons.timer,
                  Colors.blue,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildStatCard(
                  'Session moyenne',
                  '${stats['avgSession']} min',
                  Icons.schedule,
                  Colors.green,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _buildStatCard(
                  'Distractions',
                  '${stats['totalDistractions']}',
                  Icons.notifications_off,
                  Colors.red,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildStatCard(
                  'Concentration',
                  '${(stats['avgConcentration'] * 100).toInt()}%',
                  Icons.psychology,
                  Colors.orange,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _buildStatCard(
                  'Sessions complétées',
                  '${stats['completedSessions']}/${stats['totalSessions']}',
                  Icons.task_alt,
                  Colors.purple,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildStatCard(
                  'Taux de réussite',
                  stats['totalSessions'] > 0
                      ? '${((stats['completedSessions'] / stats['totalSessions']) * 100).toInt()}%'
                      : '0%',
                  Icons.trending_up,
                  Colors.teal,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(
    String title,
    String value,
    IconData icon,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          Text(title, style: TextStyle(fontSize: 12, color: Colors.grey[600])),
        ],
      ),
    );
  }

  Widget _buildConcentrationChart() {
    final sessions = _getFilteredSessions();

    return Container(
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Évolution de la concentration',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 20),

          if (sessions.isEmpty)
            const Text('Aucune session à afficher')
          else
            SizedBox(
              height: 200,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: sessions.length,
                itemBuilder: (context, index) {
                  final session = sessions[index];
                  final concentration = session.concentrationScore;
                  final date = DateFormat('dd/MM').format(session.startTime);

                  return Container(
                    width: 60,
                    margin: const EdgeInsets.only(right: 8),
                    child: Column(
                      children: [
                        Container(
                          height: 150,
                          width: 40,
                          decoration: BoxDecoration(
                            color: Colors.grey[200],
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Align(
                            alignment: Alignment.bottomCenter,
                            child: Container(
                              width: 40,
                              height: 150 * concentration,
                              decoration: BoxDecoration(
                                color: _getConcentrationColor(concentration),
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          date,
                          style: const TextStyle(fontSize: 10),
                          textAlign: TextAlign.center,
                        ),
                        Text(
                          '${(concentration * 100).toInt()}%',
                          style: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildSessionHistory() {
    final sessions = _getFilteredSessions();

    return Container(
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Historique des sessions',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 20),

          if (sessions.isEmpty)
            const Text('Aucune session enregistrée')
          else
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: sessions.length,
              itemBuilder: (context, index) {
                final session = sessions[index];
                return _buildSessionItem(session);
              },
            ),
        ],
      ),
    );
  }

  Widget _buildSessionItem(FocusSession session) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                DateFormat('dd/MM/yyyy HH:mm').format(session.startTime),
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: session.isCompleted
                      ? Colors.green[100]
                      : Colors.orange[100],
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  session.isCompleted ? 'Terminée' : 'En cours',
                  style: TextStyle(
                    color: session.isCompleted
                        ? Colors.green[800]
                        : Colors.orange[800],
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: Text(
                  'Durée: ${session.actualDuration}/${session.targetDuration} min',
                ),
              ),
              Text(
                'Concentration: ${(session.concentrationScore * 100).toInt()}%',
              ),
            ],
          ),
          if (session.distractionCount > 0)
            Text(
              'Distractions: ${session.distractionCount}',
              style: TextStyle(color: Colors.red[600]),
            ),
        ],
      ),
    );
  }

  Color _getConcentrationColor(double score) {
    if (score >= 0.7) return Colors.green;
    if (score >= 0.4) return Colors.orange;
    return Colors.red;
  }
}
