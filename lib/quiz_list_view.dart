import 'package:flutter/material.dart';
import 'package:quiz/models/quiz.dart';
import 'package:go_router/go_router.dart';
import 'package:quiz/bottom_nav_bar.dart';
import 'package:quiz/database/quiz_dao.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:quiz/services/user_service.dart';

class QuizListView extends StatefulWidget {
  final String title;
  final QuizDao quizDao;
  final UserService userService;

  const QuizListView({super.key, required this.title, required this.userService, required this.quizDao});

  @override
  State<QuizListView> createState() => _QuizListViewState();
}
  class _QuizListViewState extends State<QuizListView> {
    bool showPublic = false;

    Future<List<Quiz>> _loadCloudQuizzes() async {
      final snapshot = await FirebaseFirestore.instance.collection('quizzes').get();
      final remote = snapshot.docs.map((doc) => Quiz.fromFirestore(doc.id, doc.data())).toList();
      return [...remote];
    }

    @override
    Widget build(BuildContext context) {
      return Scaffold(
        appBar: AppBar(
          title: Text(widget.title),
          backgroundColor: Theme.of(context).colorScheme.inversePrimary
        ),
        body: Column(
          children: [ Row(
            children: [
              const Text('Private'),
              Switch(
                value: showPublic,
                onChanged: (bool value) {
                  setState(() {
                    showPublic = value;
                  });
                },
              ),
              const Text('Public'),
            ]
          ),
          FutureBuilder<List<Quiz>>(
            future: showPublic ? _loadCloudQuizzes() : widget.quizDao.findAllQuizzes(),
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
                  final date = DateTime.tryParse(quiz.date) ?? DateTime.now();
                  final owner = showPublic ? 'By: ${quiz.username}' : 'Private';
                  return Card(color: Theme.of(context).colorScheme.inversePrimary,
                    child: ListTile(
                      title: Text('Title: ${quiz.title}'),
                      subtitle: Text(
                          '$owner\nDescription: ${quiz.description}'),
                      trailing: Text(
                          '${date.month}-${date.day}-${date.year} '
                              '\nNumber of Questions: ${quiz
                              .numOfQuestions}'),
                      onTap: () {
                        context.go('/TakeQuizView', extra: quiz);
                      }
                    )
                  );
                }
              );
            }
          )
        ]
      ),
      bottomNavigationBar: BottomNavBar(currentIndex: 0)
    );
  }
}
