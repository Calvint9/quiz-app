import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class BottomNavBar extends StatelessWidget {
  final int currentIndex;
  const BottomNavBar({super.key, required this.currentIndex});

  @override
  Widget build(BuildContext context) {
    return BottomNavigationBar(
      type: BottomNavigationBarType.fixed,
      currentIndex: currentIndex,
      backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      onTap: (index) {
        switch(index){
          case 0: context.go('/'); break;
          case 1: context.go('/NewQuizView'); break;
          case 2: context.go('/HistoryView'); break;
        }
      },
      items: const [
        BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
        BottomNavigationBarItem(icon: Icon(Icons.add), label: 'New Quiz'),
        BottomNavigationBarItem(icon: Icon(Icons.history), label: 'Quiz History')
      ]
    );
  }
}
