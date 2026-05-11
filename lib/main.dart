import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:quiz/database/app_database.dart';
import 'package:quiz/database/quiz_dao.dart';
import 'package:quiz/new_quiz_view.dart';
import 'package:quiz/quiz_list_view.dart';
import 'package:quiz/take_quiz_view.dart';
import 'package:quiz/models/quiz.dart';
import 'package:quiz/history_view.dart';

GoRouter createRouter(QuizDao dao) {
  return GoRouter(
    initialLocation: '/',
    routes: [
      GoRoute(
        path: '/',
        pageBuilder: (context, state) =>
        NoTransitionPage(child: QuizListView(title: 'Quizzer', quizDao: dao))
      ),
      GoRoute(
        path: '/NewQuizView',
        pageBuilder: (context, state) =>
        NoTransitionPage(child: NewQuizView(quizDao: dao, onQuizCreated: () => context.go('/')))
      ),
      GoRoute(
        path: '/TakeQuizView',
        pageBuilder: (context, state) {
          final quiz = state.extra as Quiz;
          return NoTransitionPage( child: TakeQuizView(quiz: quiz, quizDao: dao));
        }
      ),
      GoRoute(
        path: '/HistoryView',
        pageBuilder: (context, state) =>
        NoTransitionPage(child: HistoryView(quizDao: dao))
      ),
    ],
  );
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final database = await $FloorAppDatabase.databaseBuilder('quizDB.db').build();
  final dao = database.quizDao;
  final router = createRouter(dao);
  runApp(MyApp(router: router));
}

class MyApp extends StatelessWidget {
  final GoRouter router;
  const MyApp({super.key, required this.router});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      routerConfig: router,
      title: 'Quiz',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
    );
  }
}
