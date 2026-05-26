import 'package:flutter/material.dart';
import 'package:quiz/bottom_nav_bar.dart';
import 'package:quiz/database/quiz_dao.dart';
import 'package:quiz/models/quiz.dart';
import 'package:quiz/models/quiz_attempt.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class HistoryView extends StatelessWidget {
  final QuizDao quizDao;
  final FirebaseFirestore firestore;
  HistoryView({super.key, required this.quizDao, FirebaseFirestore? firestore})
      : firestore = firestore ?? FirebaseFirestore.instance;

  String _format(int secs) {
    int mins = secs ~/ 60;
    int seconds = (secs % 60) - 1;
    String secString = seconds.toString();
    if(seconds < 10) {
      secString = '0$seconds';
    }
    return '$mins:$secString';
  }

  Future<List<Quiz>> _loadAllCombinedQuizzes() async {
    final localQuizzesFuture = quizDao.findAllQuizzes();
    final cloudQuizzesFuture = firestore.collection('quizzes').get();

    final results = await Future.wait([localQuizzesFuture, cloudQuizzesFuture]);

    final List<Quiz> localList = results[0] as List<Quiz>;
    final QuerySnapshot<Map<String, dynamic>> cloudSnapshot = results[1] as QuerySnapshot<Map<String, dynamic>>;

    final List<Quiz> cloudList = cloudSnapshot.docs
        .map((doc) => Quiz.fromFirestore(doc.id, doc.data())).toList();

    final Map<String, Quiz> uniqueQuizzes = {};
    for (var quiz in localList) {
      uniqueQuizzes[quiz.title] = quiz;
    }
    for (var quiz in cloudList) {
      uniqueQuizzes[quiz.title] = quiz;
    }
    final combinedList = uniqueQuizzes.values.toList();
    final List<Quiz> quizzesWithAttempts = [];
    for (var quiz in combinedList) {
      final attempts = await quizDao.findAttemptsByQuizTitle(quiz.title);
      if (attempts.isNotEmpty) {
        quizzesWithAttempts.add(quiz);
      }
    }

    quizzesWithAttempts.sort((a, b) {
      final dateA = DateTime.tryParse(a.date) ?? DateTime.now();
      final dateB = DateTime.tryParse(b.date) ?? DateTime.now();
      return dateB.compareTo(dateA);
    });
    return quizzesWithAttempts;
  }

  void _showDetails(BuildContext context, QuizAttempt attempt) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('${attempt.title} Details'),
          content: SizedBox(
            width: double.maxFinite,
            height: 400,
            child:
              ListView.builder(
                shrinkWrap: true,
                itemCount: attempt.results.length,
                itemBuilder: (context, index) {
                  final result = attempt.results[index];
                  return ListTile(
                    title: Text(result.question),
                    subtitle: Text(result.isCorrect ? 'Correct' : 'Incorrect'),
                  );
                }
              )
            ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Close')
            )
          ]
        );
      }
    );
  }

  void _showAttempts(BuildContext context, String title) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('${title} Attempts'),
          content: SizedBox(
            width: double.maxFinite,
            height: 400,
            child: FutureBuilder<List<QuizAttempt>>(
              future: quizDao.findAttemptsByQuizTitle(title),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return Center(child: Text('Loading'));
                }
                final attempts = snapshot.data!;
                return ListView.builder(
                  shrinkWrap: true,
                  itemCount: attempts.length,
                  itemBuilder: (context, index) {
                    final attempt = attempts[index];
                    final date = DateTime.tryParse(attempt.date) ?? DateTime.now();
                    final scorePercent = (attempt.score / attempt.totalQuestions * 100).toStringAsFixed(2);
                    return Card(
                      child: ListTile(
                        leading: Text('$scorePercent%'),
                        title: Text(attempt.title, style: const TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: Text(
                          '${date.month}/${date.day}/${date.year}',
                        ),
                        trailing: Text('Duration: ${_format(attempt.timeTaken)}'),
                        onTap: () {
                          _showDetails(context, attempt);
                        }
                      )
                    );
                  }
                );
              }
            )
          ),
          actions: [
            TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close')
            )
          ]
        );
      }
    );
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Quiz History'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: FutureBuilder<List<Quiz>>(
        future: _loadAllCombinedQuizzes(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: Text('Loading'));
          }
          final quizzes= snapshot.data ?? [];
          if (quizzes.isEmpty) {
            return const Center(child: Text('No quizzes'));
          }
          return ListView.builder(
            itemCount: quizzes.length,
            itemBuilder: (context, index) {
              final quiz = quizzes[index];
              final date = DateTime.tryParse(quiz.date) ?? DateTime.now();
              return Card(
                color: Theme.of(context).colorScheme.inversePrimary,
                child: ListTile(
                    title: Text('Title: ${quiz.title}'),
                    subtitle: Text('Description: ${quiz.description}'),
                    trailing: Text('${date.month}-${date.day}-${date.year} '
                        '\nNumber of Questions: ${quiz.numOfQuestions}'),
                    onTap: () => _showAttempts(context, quiz.title)
                )
              );
            }
          );
        },
      ),
      bottomNavigationBar: const BottomNavBar(currentIndex: 2),
    );
  }
}
