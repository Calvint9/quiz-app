import 'package:flutter/material.dart';
import 'package:quiz/models/quiz.dart';
import 'package:quiz/bottom_nav_bar.dart';
import 'package:quiz/database/quiz_dao.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:quiz/services/user_service.dart';

class NewQuizView extends StatefulWidget {
  final QuizDao quizDao;
  final UserService userService;
  final VoidCallback onQuizCreated;
  const NewQuizView({super.key, required this.quizDao, required this.userService, required this.onQuizCreated});

  @override
  State<NewQuizView> createState() => _NewQuizViewState();
}

class _NewQuizViewState extends State<NewQuizView> {
  String title = '';
  String description = '';
  String timeLimit = '';
  List<Question> questions = [];
  bool isPublic = false;

  final _formKey = GlobalKey<FormState>();

  String? validateNotEmpty(String? value){
    if(value == null || value.isEmpty) {
      return 'Please enter some text';
    }
    return null;
  }

  void _addQuestionPopup(){
    final popUpFormKey = GlobalKey<FormState>();
    final qController = TextEditingController();
    final aController = TextEditingController();
    final w1Controller = TextEditingController();
    final w2Controller = TextEditingController();
    final w3Controller = TextEditingController();

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('Add Question'),
          content: SizedBox(
            width: double.maxFinite,
            child: Form(
            key: popUpFormKey,
            child: ListView(
              shrinkWrap: true,
              children: [
                TextFormField(decoration: InputDecoration(labelText: 'Question Prompt'),
                  controller: qController,
                  validator: validateNotEmpty,),
                TextFormField(decoration: InputDecoration(labelText: 'Correct Answer'),
                    controller: aController,
                    validator: validateNotEmpty),
                TextFormField(decoration: InputDecoration(labelText: 'Wrong Answer 1'),
                    controller: w1Controller,
                    validator: validateNotEmpty),
                TextFormField(decoration: InputDecoration(labelText: 'Wrong Answer 2'),
                    controller: w2Controller,
                    validator: validateNotEmpty),
                TextFormField(decoration: InputDecoration(labelText: 'Wrong Answer 3'),
                    controller: w3Controller,
                    validator: validateNotEmpty)
                ]
              )
            ),
          ),
          actions: [
            ElevatedButton(
              onPressed: () {
                if (popUpFormKey.currentState!.validate()){
                  setState((){
                    questions.add(Question(
                        question: qController.text, answer: aController.text,
                        incorrectAnswers: [w1Controller.text, w2Controller.text,
                        w3Controller.text]));
                  });
                  popUpFormKey.currentState!.reset();
                  qController.clear();
                  aController.clear();
                  w1Controller.clear();
                  w2Controller.clear();
                  w3Controller.clear();
                  Navigator.pop(context);
                  _addQuestionPopup();
                }
              },
              child: const Text('Add More Questions')
            ),
            ElevatedButton(
              onPressed: () async {
                if (qController.text.isNotEmpty && popUpFormKey.currentState!.validate()) {
                  setState((){
                    questions.add(Question(
                        question: qController.text, answer: aController.text,
                        incorrectAnswers: [w1Controller.text, w2Controller.text,
                          w3Controller.text]));
                  });
                }
                if (questions.isEmpty){
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('No questions currently!'))
                  );
                  return;
                }

                int? timeLimitInt;
                if (timeLimit.isNotEmpty){
                  final minutes = double.tryParse(timeLimit);
                  if (minutes != null){
                    timeLimitInt = (minutes * 60).toInt();
                  }
                }

                final currentUser = widget.userService.currentUser;
                final createdQuiz = Quiz(
                  title: title,
                  description: description,
                  numOfQuestions: questions.length,
                  date: DateTime.now().toIso8601String(),
                  questions: questions,
                  timeLimit: timeLimitInt,
                  isPublic: isPublic,
                  userId: isPublic ? currentUser?.uid: null,
                  username: isPublic ? (currentUser?.displayName?? 'Anonymous') : null
                );
                if(isPublic && currentUser != null){
                  await FirebaseFirestore.instance.collection('quizzes').add(createdQuiz.toFirestore());
                } else {
                  await widget.quizDao.insertQuiz(createdQuiz);
                }
                Navigator.pop(context);
                widget.onQuizCreated();
              },
              child: const Text('Submit Quiz')
            )
          ]
        );
      }
    );
  }

  @override
  Widget build(BuildContext context) {
    final isLoggedIn = widget.userService.currentUser != null;
    return Scaffold(
      appBar: AppBar(
          title: Text('Create New Quiz'),
          backgroundColor: Theme.of(context).colorScheme.inversePrimary
      ),
      body: Form(
        key: _formKey,
        child: Card(
          child: Column(
            children: [
              TextFormField(decoration: InputDecoration(labelText: 'Title'),
                onChanged: (x) => title = x, validator: validateNotEmpty),
              TextFormField(decoration: InputDecoration(labelText: 'Description'),
                onChanged: (x) => description = x, validator: validateNotEmpty),
              TextFormField(decoration: InputDecoration(labelText: 'Time Limit (Minutes) (Optional)'),
                onChanged: (x) => timeLimit = x),
              if (isLoggedIn)
                Row(
                  children: [
                    const Text('Make Public'),
                    Switch(
                      value: isPublic,
                      onChanged: (bool value) {
                        setState(() {
                          isPublic = value;
                        });
                      },
                    ),
                  ],
                ),
              ElevatedButton(
                onPressed:() {
                  if (_formKey.currentState!.validate()){
                    _addQuestionPopup();
                  }
                },
                child: const Text('Next')
              )
            ]
          )
        )
      ),
      bottomNavigationBar: BottomNavBar(currentIndex: 1)
    );
  }
}
