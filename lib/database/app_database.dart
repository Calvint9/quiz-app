import 'dart:async';
import 'package:floor/floor.dart';
import 'package:sqflite/sqflite.dart' as sqflite;
import 'package:quiz/database/quiz_dao.dart';
import 'package:quiz/models/quiz.dart';
import 'package:quiz/models/quiz_attempt.dart';
import 'dart:convert';

part 'app_database.g.dart';

class QuestionListConverter extends TypeConverter<List<Question>, String>
{
  @override
  List<Question> decode(String databaseValue) {
    final List<dynamic> decoded = jsonDecode(databaseValue);
    return decoded.map((item) => Question.fromJson(item)).toList();
  }

  @override
  String encode(List<Question> value) {
    return jsonEncode(value.map((item) => item.toJson()).toList());
  }
}

class ResultConverter extends TypeConverter<List<Result>, String> {
  @override
  List<Result> decode(String databaseValue) {
    final List<dynamic> decoded = jsonDecode(databaseValue);
    return decoded.map((item) => Result.fromJson(item)).toList();
  }

  @override
  String encode(List<Result> value) {
    return jsonEncode(value.map((item) => item.toJson()).toList());
  }
}

@TypeConverters([QuestionListConverter, ResultConverter])
@Database(version: 1, entities: [Quiz, QuizAttempt])
abstract class AppDatabase extends FloorDatabase {
  QuizDao get quizDao;
}