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

  factory Question.fromJson(Map<dynamic, dynamic> json) => Question(
    question: json['question'] as String? ?? '',
    answer: json['answer'] as String? ?? '',
    incorrectAnswers: List<String>.from(json['incorrectAnswers'] ?? []),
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

  @ignore
  final String? firestoreId;
  final String? userId;
  bool isPublic;
  String? username;

  Quiz({
    this.id,
    required this.title,
    required this.description,
    required this.numOfQuestions,
    required this.date,
    required this.questions,
    this.timeLimit,
    this.firestoreId,
    this.userId,
    this.isPublic = false,
    this.username
  });

  Map<String, dynamic> toFirestore() => {
    'title': title,
    'description': description,
    'numOfQuestions': numOfQuestions,
    'date': date,
    'questions': questions.map((q) => q.toJson()).toList(),
    'timeLimit': timeLimit,
    'userId': userId,
    'username': username,
  };

  factory Quiz.fromFirestore(String id, Map<String, dynamic> json) => Quiz(
    firestoreId: id,
    isPublic: true,
    title: json['title'] as String? ?? '',
    description: json['description'] as String? ?? '',
    numOfQuestions: json['numOfQuestions'] as int? ?? 0,
    date: json['date'] as String? ?? '',
    questions: (json['questions'] as List?)
        ?.map((q) => Question.fromJson(q as Map))
        .toList() ?? [],
    timeLimit: json['timeLimit'] as int?,
    userId: json['userId'] as String?,
    username: json['username'] as String?,
  );
}