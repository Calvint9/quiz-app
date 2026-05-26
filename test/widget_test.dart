import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:quiz/history_view.dart';
import 'package:quiz/new_quiz_view.dart';
import 'package:quiz/quiz_list_view.dart';
import 'package:quiz/take_quiz_view.dart';
import 'package:quiz/models/quiz.dart';
import 'package:quiz/models/quiz_attempt.dart';
import 'package:quiz/database/quiz_dao.dart';
import 'package:quiz/services/user_service.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'widget_test.mocks.dart';
import 'dart:math';

@GenerateMocks([QuizDao, Random, UserService])
void main() {
  late MockUserService mockUserService;
  setUp(() {
    mockUserService = MockUserService();
    when(mockUserService.currentUser).thenReturn(null);
  });

  testWidgets('When I enter two questions in quiz view, those questions should be inserted'
    'into the database after pressing submit question', (WidgetTester tester) async {
    // Arrange
    final mockDao = MockQuizDao();
    await tester.pumpWidget(MaterialApp(home: NewQuizView(quizDao: mockDao, userService: mockUserService, onQuizCreated: () {})));
    // Act
    await tester.enterText(find.widgetWithText(TextFormField, 'Title'), 'Test Title 1');
    await tester.enterText(find.widgetWithText(TextFormField, 'Description'), 'Test Description 1');
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextFormField, 'Question Prompt'), 'Question 1?');
    await tester.enterText(find.widgetWithText(TextFormField, 'Correct Answer'), 'answer 1');
    await tester.enterText(find.widgetWithText(TextFormField, 'Wrong Answer 1'), 'wAnswer1');
    await tester.enterText(find.widgetWithText(TextFormField, 'Wrong Answer 2'), 'wAnswer2');
    await tester.enterText(find.widgetWithText(TextFormField, 'Wrong Answer 3'), 'wAnswer3');
    await tester.tap(find.text('Add More Questions'));
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextFormField, 'Question Prompt'), 'Question 2?');
    await tester.enterText(find.widgetWithText(TextFormField, 'Correct Answer'), 'answer 2');
    await tester.enterText(find.widgetWithText(TextFormField, 'Wrong Answer 1'), 'wAnswer4');
    await tester.enterText(find.widgetWithText(TextFormField, 'Wrong Answer 2'), 'wAnswer5');
    await tester.enterText(find.widgetWithText(TextFormField, 'Wrong Answer 3'), 'wAnswer6');
    await tester.tap(find.text('Submit Quiz'));
    await tester.pumpAndSettle();
    // Assert
    verify(mockDao.insertQuiz(any)).called(1);
  });

  testWidgets('When I have 2 quizzes stored in the database, 2 quizzes should be '
      'displayed in quiz list view', (WidgetTester tester) async {
    // Arrange
    final mockDao = MockQuizDao();
    final quizzes = [Quiz(title: 'Test Title 1', description: 'Test Description 1',
    numOfQuestions: 0, date: DateTime.now().toString(), questions: []),
      Quiz(title: 'Test Title 2', description: 'Test Description 2',
        numOfQuestions: 0, date: DateTime.now().toString(), questions: [])];
    when(mockDao.findAllQuizzes()).thenAnswer((_) async => quizzes);
    // Act
    await tester.pumpWidget(MaterialApp(home: QuizListView(title: 'Quizzer', quizDao: mockDao, userService: mockUserService)));
    await tester.pumpAndSettle();
    // Assert
    expect(find.text('Title: Test Title 1'), findsOneWidget);
    expect(find.text('Title: Test Title 2'), findsOneWidget);
  });

  testWidgets('When there are no quizzes display, there is a message about no quizzes '
      'and new quiz button exists in the bottom nav bar', (WidgetTester tester) async {
    // Arrange
    final mockDao = MockQuizDao();
    when(mockDao.findAllQuizzes()).thenAnswer((_) async => []);
    // Act
    await tester.pumpWidget(MaterialApp(home: QuizListView(title: 'Quizzer', quizDao: mockDao, userService: mockUserService,)));
    await tester.pumpAndSettle();
    // Assert
    expect(find.text('No quizzes'), findsOneWidget);
    expect(find.text('New Quiz'), findsOneWidget);
  });

  testWidgets('When viewing a quiz with two questions, the order of questions is randomized based on mock '
  'random generator that return 0, so the top question should be question 2', (WidgetTester tester) async {
    // Arrange
    final mockDao = MockQuizDao();
    final mockRandom = MockRandom();
    when(mockRandom.nextInt(any)).thenReturn(0);
    final quiz = Quiz(title: 'Test Title 1', description: 'Test Description 1',
      numOfQuestions: 1, date: DateTime.now().toString(), questions: [
        Question(question: 'Question 1?', answer: 'a1', incorrectAnswers: ['w1', 'w2', 'w3']),
        Question(question: 'Question 2?', answer: 'a2', incorrectAnswers: ['w4', 'w5', 'w6'])
      ]);
    // Act
    await tester.pumpWidget(MaterialApp(home: TakeQuizView(quiz: quiz, quizDao: mockDao, userService: mockUserService, random: mockRandom)));
    await tester.pumpAndSettle();
    // Assert
    final firstQuestion = find.byType(Card).first;
    expect(find.descendant(of: firstQuestion, matching: find.text('Question 2?')), findsOneWidget);
  });

  testWidgets('When user submits their quiz in take quiz view, the results is saved to '
    'mock database', (WidgetTester tester) async {
    // Arrange
    final mockDao = MockQuizDao();
    final quiz = Quiz(title: 'Test Title 1', description: 'Test Description 1',
      numOfQuestions: 1, date: DateTime.now().toString(), questions: [
        Question(question: 'Question 1?', answer: 'a', incorrectAnswers: ['w1', 'w2', 'w3'])
      ]);
    await tester.pumpWidget(MaterialApp(home: TakeQuizView(quiz: quiz, quizDao: mockDao, userService: mockUserService)));
    // Act
    await tester.tap(find.text('a'));
    await tester.tap(find.text('Submit Quiz'));
    await tester.pumpAndSettle();
    // Assert
    verify(mockDao.insertAttempt(any)).called(1);
  });

  testWidgets('When user submits their quiz in take quiz view after getting 1 of the 2'
      'questions right, the results show 50.00%', (WidgetTester tester) async {
    // Arrange
    final mockDao = MockQuizDao();
    final quiz = Quiz(title: 'Test Title 1', description: 'Test Description 1',
        numOfQuestions: 1, date: DateTime.now().toString(), questions: [
          Question(question: 'Question 1?', answer: 'a1', incorrectAnswers: ['w1', 'w2', 'w3']),
          Question(question: 'Question 2?', answer: 'a2', incorrectAnswers: ['w4', 'w5', 'w6'])
        ]);
    await tester.pumpWidget(MaterialApp(home: TakeQuizView(quiz: quiz, quizDao: mockDao, userService: mockUserService)));
    // Act
    await tester.tap(find.text('a1'));
    await tester.tap(find.text('w5'));
    await tester.tap(find.text('Submit Quiz'));
    await tester.pumpAndSettle();
    // Assert
    expect(find.text('Number of Correct Answers: 1'), findsOneWidget);
    expect(find.textContaining('50.00%'), findsOneWidget);
  });

  testWidgets('When visiting the history view after completing 2 attempts for a quiz,'
      'both attempts should be visible', (WidgetTester tester) async {
    // Arrange
    final mockDao = MockQuizDao();
    final fakeFirestore = FakeFirebaseFirestore();
    await fakeFirestore.collection('quizzes').get();
    final quiz = Quiz(title: 'Test Title 1', description: 'Test Description 1',
      numOfQuestions: 1, date: DateTime.now().toString(), questions: [
        Question(question: 'Question 1?', answer: 'a1', incorrectAnswers: ['w1', 'w2', 'w3'])
      ]);
    final attempts = [
      QuizAttempt(title: quiz.title, score: 1, totalQuestions: 1, date: DateTime.now().toString(),
        timeTaken: 10, results: [Result(question: 'Question 1?', isCorrect: true)]),
      QuizAttempt(title: quiz.title, score: 1, totalQuestions: 1, date: DateTime.now().toString(),
        timeTaken: 10, results: [Result(question: 'Question 1?', isCorrect: true)])
    ];
    when(mockDao.findAllQuizzes()).thenAnswer((_) async => [quiz]);
    when(mockDao.findAttemptsByQuizTitle('Test Title 1')).thenAnswer((_) async => attempts);
    await tester.pumpWidget(MaterialApp(home: HistoryView(quizDao: mockDao, firestore: fakeFirestore)));
    await tester.pumpAndSettle();
    // Act
    await tester.tap(find.text('Title: Test Title 1'));
    await tester.pumpAndSettle();
    // Assert
    expect(find.byType(Card), findsNWidgets(3));
    expect(find.text('Test Title 1 Attempts'), findsOneWidget);
  });
}
