import 'package:floor/floor.dart';
import 'package:quiz/models/quiz.dart';
import 'package:quiz/models/quiz_attempt.dart';
@dao
abstract class QuizDao {
  @Query('SELECT * FROM Quiz ORDER BY date DESC')
  Future<List<Quiz>> findAllQuizzes();

  @insert
  Future<void> insertQuiz(Quiz quiz);

  @Query('SELECT * FROM QuizAttempt WHERE title = :title ORDER BY date DESC')
  Future<List<QuizAttempt>> findAttemptsByQuizTitle(String title);

  @insert
  Future<void> insertAttempt(QuizAttempt attempt);
}