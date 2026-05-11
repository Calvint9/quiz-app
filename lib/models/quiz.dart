import 'package:floor/floor.dart';

class Question{
  String question;
  String answer;
  List<String> incorrectAnswers;

  Question({
    required this.question,
    required this.answer,
    required this.incorrectAnswers
  });

  Map<String, dynamic> toJson() => {
    'question': question,
    'answer': answer,
    'incorrectAnswers': incorrectAnswers
  };

  factory Question.fromJson(Map<String, dynamic> json) => Question(
    question: json['question'],
    answer: json['answer'],
    incorrectAnswers: List<String>.from(json['incorrectAnswers'])
  );
}



@entity
class Quiz{
  @PrimaryKey(autoGenerate: true)
  final int? id;
  String title;
  String description;
  int numOfQuestions;
  String date;
  List<Question> questions;
  int? timeLimit;

  Quiz({
    this.id,
    required this.title,
    required this.description,
    required this.numOfQuestions,
    required this.date,
    required this.questions,
    this.timeLimit
  });
}