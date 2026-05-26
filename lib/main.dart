import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:quiz/database/app_database.dart';
import 'package:quiz/database/quiz_dao.dart';
import 'package:quiz/new_quiz_view.dart';
import 'package:quiz/quiz_list_view.dart';
import 'package:quiz/take_quiz_view.dart';
import 'package:quiz/models/quiz.dart';
import 'package:quiz/history_view.dart';
import 'package:quiz/profile_view.dart';
import 'package:quiz/stats_view.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:quiz/services/user_service.dart';
import 'firebase_options.dart';

GoRouter createRouter(QuizDao dao, UserService userService) {
  return GoRouter(
    initialLocation: '/',
    routes: [
      GoRoute(
        path: '/',
        pageBuilder: (context, state) =>
        NoTransitionPage(child: QuizListView(title: 'Quizzer', quizDao: dao, userService: userService))
      ),
      GoRoute(
        path: '/NewQuizView',
        pageBuilder: (context, state) =>
        NoTransitionPage(child: NewQuizView(quizDao: dao, userService: userService, onQuizCreated: () => context.go('/')))
      ),
      GoRoute(
        path: '/TakeQuizView',
        pageBuilder: (context, state) {
          final quiz = state.extra as Quiz;
          return NoTransitionPage( child: TakeQuizView(quiz: quiz, quizDao: dao, userService: userService));
        }
      ),
      GoRoute(
        path: '/HistoryView',
        pageBuilder: (context, state) =>
        NoTransitionPage(child: HistoryView(quizDao: dao))
      ),
      GoRoute(
          path: '/ProfileView',
          pageBuilder: (context, state) =>
              NoTransitionPage(child: ProfileView(userService: userService))
      ),
      GoRoute(
          path: '/StatsView',
          pageBuilder: (context, state) =>
              NoTransitionPage(child: StatsView(userService: userService))
      )
    ],
  );
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final database = await $FloorAppDatabase.databaseBuilder('quizDB.db').build();
  final dao = database.quizDao;
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  final userService = UserService();
  final router = createRouter(dao, userService);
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
