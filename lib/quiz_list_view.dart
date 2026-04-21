import 'package:flutter/material.dart';
import 'quiz.dart';
import 'take_quiz_view.dart';

class QuizListView extends StatelessWidget {
  final String title;
  final List<Quiz> quizzes;

  const QuizListView({super.key, required this.title, required this.quizzes});

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      shrinkWrap: true,
      itemCount: quizzes.length,
      itemBuilder: (BuildContext context, int index) {
        final quiz = quizzes[index];
        return Card(
          color: Theme.of(context).colorScheme.inversePrimary,
          child: ListTile(
            title: Text('Title: ${quiz.title}'),
            subtitle: Text('Description: ${quiz.description}'),
            trailing: Text('${quiz.date.month}-${quiz.date.day}-${quiz.date.year} '
                '\nNumber of Questions: ${quiz.numOfQuestions}'),
            onTap:() {
              Navigator.push(context,
                  MaterialPageRoute(builder: (context) => TakeQuizView(quiz: quiz))
              );
            }
          )
        );
      }
    );
  }
}
