import 'package:flutter/material.dart';
import 'quiz.dart';

class TakeQuizView extends StatefulWidget {
  final Quiz quiz;
  const TakeQuizView({super.key, required this.quiz});

  @override
  State<TakeQuizView> createState() => _TakeQuizViewState();
}

class _TakeQuizViewState extends State<TakeQuizView> {
  int finalScore = 0;
  bool finished = false;
  Map<int, String?> selectedAnswers = {};
  late List<List<String>> shuffleAnswers;

  @override
  void initState() {
    super.initState();
    shuffleAnswers = widget.quiz.questions.map((question) {
      List<String> answers = List.from(question.incorrectAnswers);
      answers.add(question.answer);
      answers.shuffle();
      return answers;
    }).toList();
  }

  void submitQuiz(){
    int numOfCorrect = 0;
    for(int i = 0; i < widget.quiz.questions.length; i++) {
      if (selectedAnswers[i] == widget.quiz.questions[i].answer) {
        numOfCorrect++;
      }
    }
    setState(() {
      finalScore = numOfCorrect;
      finished = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (finished){
      double percentage = finalScore / widget.quiz.questions.length * 100;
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
                  Navigator.pop(context);
                },
                child: Text('Home')
              )
            ]
          )
        )
      );
    }
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: Column(
          children: [
            Text(widget.quiz.title),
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
