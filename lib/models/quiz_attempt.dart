import 'package:floor/floor.dart';

class Result {
  final String question;
  final bool isCorrect;

  Result({required this.question, required this.isCorrect});

  Map<String, dynamic> toJson() => {
    'question': question,
    'isCorrect': isCorrect
  };

  factory Result.fromJson(Map<String, dynamic> json) => Result(
    question: json['question'],
    isCorrect: json['isCorrect']
  );
}

@entity
class QuizAttempt {
  @PrimaryKey(autoGenerate: true)
  final int? id;
  String title;
  String date;
  int score;
  int totalQuestions;
  int timeTaken;
  List<Result> results;

  QuizAttempt({
    this.id,
    required this.title,
    required this.date,
    required this.score,
    required this.totalQuestions,
    required this.timeTaken,
    required this.results
  });
}
