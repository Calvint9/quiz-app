class Question{
  String question;
  String answer;
  List<String> incorrectAnswers;

  Question({
    required this.question,
    required this.answer,
    required this.incorrectAnswers
});
}

class Quiz{
  String title;
  String description;
  int numOfQuestions;
  DateTime date;
  List<Question> questions;

  Quiz({
    required this.title,
    required this.description,
    required this.numOfQuestions,
    required this.date,
    required this.questions
  });
}