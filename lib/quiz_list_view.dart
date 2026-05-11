import 'package:flutter/material.dart';
import 'package:quiz/models/quiz.dart';
import 'package:go_router/go_router.dart';
import 'package:quiz/bottom_nav_bar.dart';
import 'package:quiz/database/quiz_dao.dart';

class QuizListView extends StatelessWidget {
  final String title;
  final QuizDao quizDao;

  const QuizListView({super.key, required this.title, required this.quizDao});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary
      ),
      body: FutureBuilder<List<Quiz>>(
        future: quizDao.findAllQuizzes(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: Text('Loading'));
          }
          final quizzes = snapshot.data ?? [];
          if (quizzes.isEmpty) {
            return const Center(child: Text('No quizzes'));
          }
          return ListView.builder(
            shrinkWrap: true,
            itemCount: quizzes.length,
            itemBuilder: (BuildContext context, int index) {
              final quiz = quizzes[index];
              final date = DateTime.parse(quiz.date);
              return Card(
                color: Theme.of(context).colorScheme.inversePrimary,
                child: ListTile(
                  title: Text('Title: ${quiz.title}'),
                  subtitle: Text('Description: ${quiz.description}'),
                  trailing: Text('${date.month}-${date.day}-${date.year} '
                      '\nNumber of Questions: ${quiz.numOfQuestions}'),
                  onTap: () {
                    context.go('/TakeQuizView', extra: quiz);
                  }
                )
              );
            }
          );
        }
      ),
      bottomNavigationBar: BottomNavBar(currentIndex: 0)
    );
  }
}
