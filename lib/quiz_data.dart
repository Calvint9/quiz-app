import 'quiz.dart';

List<Quiz> _quizzes = [
  Quiz(
    title: 'Temp title',
    description: "Temp Description",
    numOfQuestions: 1,
    date: DateTime.now(),
    questions: [
      Question(
          question: 'Temp question',
          answer: 'Temp answer',
          incorrectAnswers: ['1', '2', '3']
      )
    ]
  )
];

List<Quiz> getQuizzes() {
  List<Quiz> sorted = List.from(_quizzes);
  sorted.sort((a,b) => b.date.compareTo(a.date));
  return sorted;
}

void addQuiz(Quiz newQuiz){
  _quizzes.add(newQuiz);
}