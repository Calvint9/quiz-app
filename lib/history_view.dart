import 'package:flutter/material.dart';
import 'package:quiz/bottom_nav_bar.dart';
import 'package:quiz/database/quiz_dao.dart';
import 'package:quiz/models/quiz.dart';
import 'package:quiz/models/quiz_attempt.dart';

class HistoryView extends StatelessWidget {
  final QuizDao quizDao;
  const HistoryView({super.key, required this.quizDao});

  String _format(int secs) {
    int mins = secs ~/ 60;
    int seconds = (secs % 60) - 1;
    String secString = seconds.toString();
    if(seconds < 10) {
      secString = '0$seconds';
    }
    return '$mins:$secString';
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
                    final date = DateTime.parse(attempt.date);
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
        future: quizDao.findAllQuizzes(),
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
              final date = DateTime.parse(quiz.date);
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
