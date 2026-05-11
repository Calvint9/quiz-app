import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:quiz/models/quiz.dart';
import 'package:quiz/bottom_nav_bar.dart';
import 'package:quiz/models/quiz_attempt.dart';
import 'package:quiz/database/quiz_dao.dart';
import 'dart:async';

class TakeQuizView extends StatefulWidget {
  final Quiz quiz;
  final QuizDao quizDao;
  const TakeQuizView({super.key, required this.quiz, required this.quizDao});

  @override
  State<TakeQuizView> createState() => _TakeQuizViewState();
}

class _TakeQuizViewState extends State<TakeQuizView> {
  int finalScore = 0;
  bool finished = false;
  Map<int, String?> selectedAnswers = {};
  late List<List<String>> shuffleAnswers;
  Timer? _timer;
  int? _secondsRemaining;
  late DateTime startTime;

  void _startTimer() {
    _timer = Timer.periodic(Duration(seconds: 1), (timer) {
      if (_secondsRemaining != null && _secondsRemaining! > 0) {
        setState((){
          _secondsRemaining = _secondsRemaining! - 1;
        });
      } else {
        _timer?.cancel();
        submitQuiz();
      }
    });
  }

  @override
  void initState() {
    super.initState();
    shuffleAnswers = widget.quiz.questions.map((question) {
      List<String> answers = List.from(question.incorrectAnswers);
      answers.add(question.answer);
      answers.shuffle();
      return answers;
    }).toList();
    startTime = DateTime.now();
    if (widget.quiz.timeLimit != null) {
      _secondsRemaining = widget.quiz.timeLimit;
      _startTimer();
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void submitQuiz() async{
    _timer?.cancel();
    List<Result> results = [];
    int numOfCorrect = 0;
    int timeTaken = DateTime.now().difference(startTime).inSeconds;
    bool isCorrect;
    for(int i = 0; i < widget.quiz.questions.length; i++) {
      isCorrect = false;
      if (selectedAnswers[i] == widget.quiz.questions[i].answer) {
        numOfCorrect++;
        isCorrect = true;
      }
      results.add(
        Result(
          question: widget.quiz.questions[i].question,
          isCorrect: isCorrect
        )
      );
    }

    final attempt = QuizAttempt(
      title: widget.quiz.title,
      score: numOfCorrect,
      totalQuestions: widget.quiz.questions.length,
      date: DateTime.now().toString(),
      timeTaken: timeTaken,
      results: results
    );
    await widget.quizDao.insertAttempt(attempt);

    setState(() {
      finalScore = numOfCorrect;
      finished = true;
    });
  }

  String _format(int secs) {
    int mins = secs ~/ 60;
    int seconds = secs % 60;
    String secString = seconds.toString();
    if(seconds < 10) {
      secString = '0$seconds';
    }
    return '$mins:$secString';
  }

  @override
  Widget build(BuildContext context) {
    if (finished){
      final percentage = (finalScore / widget.quiz.questions.length * 100).toStringAsFixed(2);
      return Scaffold(
        appBar: AppBar(
          title: Text('Results'),
          backgroundColor: Theme.of(context).colorScheme.inversePrimary
        ),
        body: Center(
          child: Column(
            children: [
              Text('Number of Correct Answers: $finalScore'),
              Text('Percentage: $percentage%'),
              ElevatedButton(
                onPressed: () {
                  context.go('/');
                },
                child: Text('Home')
              )
            ]
          )
        ),
        bottomNavigationBar: BottomNavBar(currentIndex: 0)
      );
    }
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: Column(
          children: [
            Text(widget.quiz.title),
            if (_secondsRemaining != null)
              Text('Time Remaining: ${_format(_secondsRemaining!)}')
          ]
        ),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: Column(
        children: [
          Text('Description: ${widget.quiz.description}'),
          Expanded(
            child: ListView.builder(
              itemCount: widget.quiz.questions.length,
              itemBuilder: (context, index) {
                final item = widget.quiz.questions[index];
                return Card(
                  child: RadioGroup<String> (
                    groupValue: selectedAnswers[index],
                    onChanged: (value) {
                      setState(() {
                        selectedAnswers[index] = value;
                      });
                    },
                    child: Column(
                      children: [
                        Text(item.question),
                        ...shuffleAnswers[index].map((answer) {
                          return RadioListTile<String>(
                            title: Text(answer),
                            value: answer
                          );
                        })
                      ]
                    )
                  )
                );
              }
            )
          ),
          ElevatedButton(
            onPressed: submitQuiz,
            child: Text('Submit Quiz')
          ),
          SizedBox(height: 20)
        ]
      )
    );
  }
}
