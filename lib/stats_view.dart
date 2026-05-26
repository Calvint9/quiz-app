import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:quiz/services/user_service.dart';
import 'package:quiz/bottom_nav_bar.dart';

class StatsView extends StatelessWidget {
  final UserService userService;
  const StatsView({super.key, required this.userService});

  Future<List<Map<String, dynamic>>> _getStats() async {
    final uid = userService.currentUser?.uid;
    if (uid == null) return [];

    final quizzes = await FirebaseFirestore.instance
        .collection('quizzes')
        .where('userId', isEqualTo: uid)
        .get();

    List<Map<String, dynamic>> results = [];

    for (var doc in quizzes.docs) {
      final data = doc.data();
      final targetQuizId = data['id'] ?? doc.id;

      final attempts = await FirebaseFirestore.instance
        .collection('attempts')
        .where('quizId', isEqualTo: targetQuizId)
        .where('quizCreatorId', isEqualTo: uid)
        .get();

      int count = attempts.docs.length;
      int ratingCount = 0;
      double totalRating = 0;
      double totalScore = 0;

      for (var att in attempts.docs) {
        final attData = att.data();
        if (attData['rating'] != null) {
          totalRating += (attData['rating'] as num).toDouble();
          ratingCount++;
        }
        totalScore += ((attData['score'] ?? 0) / (attData['totalQuestions'] ?? 1)) * 100;
      }

      results.add({
        'title': data['title'] ?? 'Untitled Quiz',
        'date': data['date'] ?? '',
        'count': count,
        'avgRating': ratingCount > 0 ? (totalRating / ratingCount).toStringAsFixed(1) : null,
        'avgScore': count > 0 ? (totalScore / count).toStringAsFixed(1) : '0.0',
      });
    }
    return results;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Quiz Stats'), backgroundColor: Theme.of(context).colorScheme.inversePrimary),
      body: userService.currentUser == null
          ? Center(child: Text('Please Log In'))
          : FutureBuilder<List<Map<String, dynamic>>>(
        future: _getStats(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) return Center(child: Text('Loading'));
          final items = snapshot.data ?? [];
          if (items.isEmpty) return Center(child: Text('No stats'));
          return ListView.builder(
            itemCount: items.length,
            itemBuilder: (context, i) {
              final item = items[i];
              final ratingDisplay = item['avgRating'] != null ? '${item['avgRating']}' : 'No ratings';
              final date = DateTime.tryParse(item['date']) ?? DateTime.now();
              return ListTile(
                title: Text(item['title']),
                subtitle: Text('Published: ${date.month}-${date.day}-${date.year} \n'
                    'Attempts: ${item['count']} | Avg Rating: $ratingDisplay | Avg Score: ${item['avgScore']}%'),
              );
            }
          );
        },
      ),
      bottomNavigationBar: BottomNavBar(currentIndex: 3),
    );
  }
}