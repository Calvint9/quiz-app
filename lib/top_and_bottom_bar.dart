import 'package:flutter/material.dart';
import 'quiz_list_view.dart';
import 'new_quiz_view.dart';
import 'quiz_data.dart';
class TopAndBottomBar extends StatefulWidget {
  const TopAndBottomBar({super.key});

  @override
  State<TopAndBottomBar> createState() => _TopAndBottomBarState();
}

class _TopAndBottomBarState extends State<TopAndBottomBar> {
  int currentPageIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: Text('Quizzer'),
      ),
      bottomNavigationBar: NavigationBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        selectedIndex: currentPageIndex,
        destinations: const <Widget>[
          NavigationDestination(icon: Icon(Icons.home), label: 'Home'),
          NavigationDestination(icon: Icon(Icons.add), label: 'New Quiz')
        ],
        onDestinationSelected: (int index) {
          setState(() {
            currentPageIndex = index;
          });
        },
      ),
      body: <Widget>[
        QuizListView(
          title: 'Quizzer',
          quizzes: getQuizzes()
        ),
        NewQuizView(
          onQuizCreated: (){
            setState((){
              currentPageIndex = 0;
            });
          }
        )
      ][currentPageIndex]
    );
  }
}
