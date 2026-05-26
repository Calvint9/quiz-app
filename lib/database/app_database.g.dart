// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// **************************************************************************
// FloorGenerator
// **************************************************************************

abstract class $AppDatabaseBuilderContract {
  /// Adds migrations to the builder.
  $AppDatabaseBuilderContract addMigrations(List<Migration> migrations);

  /// Adds a database [Callback] to the builder.
  $AppDatabaseBuilderContract addCallback(Callback callback);

  /// Creates the database and initializes it.
  Future<AppDatabase> build();
}

// ignore: avoid_classes_with_only_static_members
class $FloorAppDatabase {
  /// Creates a database builder for a persistent database.
  /// Once a database is built, you should keep a reference to it and re-use it.
  static $AppDatabaseBuilderContract databaseBuilder(String name) =>
      _$AppDatabaseBuilder(name);

  /// Creates a database builder for an in memory database.
  /// Information stored in an in memory database disappears when the process is killed.
  /// Once a database is built, you should keep a reference to it and re-use it.
  static $AppDatabaseBuilderContract inMemoryDatabaseBuilder() =>
      _$AppDatabaseBuilder(null);
}

class _$AppDatabaseBuilder implements $AppDatabaseBuilderContract {
  _$AppDatabaseBuilder(this.name);

  final String? name;

  final List<Migration> _migrations = [];

  Callback? _callback;

  @override
  $AppDatabaseBuilderContract addMigrations(List<Migration> migrations) {
    _migrations.addAll(migrations);
    return this;
  }

  @override
  $AppDatabaseBuilderContract addCallback(Callback callback) {
    _callback = callback;
    return this;
  }

  @override
  Future<AppDatabase> build() async {
    final path = name != null
        ? await sqfliteDatabaseFactory.getDatabasePath(name!)
        : ':memory:';
    final database = _$AppDatabase();
    database.database = await database.open(
      path,
      _migrations,
      _callback,
    );
    return database;
  }
}

class _$AppDatabase extends AppDatabase {
  _$AppDatabase([StreamController<String>? listener]) {
    changeListener = listener ?? StreamController<String>.broadcast();
  }

  QuizDao? _quizDaoInstance;

  Future<sqflite.Database> open(
    String path,
    List<Migration> migrations, [
    Callback? callback,
  ]) async {
    final databaseOptions = sqflite.OpenDatabaseOptions(
      version: 1,
      onConfigure: (database) async {
        await database.execute('PRAGMA foreign_keys = ON');
        await callback?.onConfigure?.call(database);
      },
      onOpen: (database) async {
        await callback?.onOpen?.call(database);
      },
      onUpgrade: (database, startVersion, endVersion) async {
        await MigrationAdapter.runMigrations(
            database, startVersion, endVersion, migrations);

        await callback?.onUpgrade?.call(database, startVersion, endVersion);
      },
      onCreate: (database, version) async {
        await database.execute(
            'CREATE TABLE IF NOT EXISTS `Quiz` (`id` INTEGER PRIMARY KEY AUTOINCREMENT, `title` TEXT NOT NULL, `description` TEXT NOT NULL, `numOfQuestions` INTEGER NOT NULL, `date` TEXT NOT NULL, `questions` TEXT NOT NULL, `timeLimit` INTEGER, `userId` TEXT, `isPublic` INTEGER NOT NULL, `username` TEXT)');
        await database.execute(
            'CREATE TABLE IF NOT EXISTS `QuizAttempt` (`id` INTEGER PRIMARY KEY AUTOINCREMENT, `title` TEXT NOT NULL, `date` TEXT NOT NULL, `score` INTEGER NOT NULL, `totalQuestions` INTEGER NOT NULL, `timeTaken` INTEGER NOT NULL, `results` TEXT NOT NULL)');

        await callback?.onCreate?.call(database, version);
      },
    );
    return sqfliteDatabaseFactory.openDatabase(path, options: databaseOptions);
  }

  @override
  QuizDao get quizDao {
    return _quizDaoInstance ??= _$QuizDao(database, changeListener);
  }
}

class _$QuizDao extends QuizDao {
  _$QuizDao(
    this.database,
    this.changeListener,
  )   : _queryAdapter = QueryAdapter(database),
        _quizInsertionAdapter = InsertionAdapter(
            database,
            'Quiz',
            (Quiz item) => <String, Object?>{
                  'id': item.id,
                  'title': item.title,
                  'description': item.description,
                  'numOfQuestions': item.numOfQuestions,
                  'date': item.date,
                  'questions': _questionListConverter.encode(item.questions),
                  'timeLimit': item.timeLimit,
                  'userId': item.userId,
                  'isPublic': item.isPublic ? 1 : 0,
                  'username': item.username
                }),
        _quizAttemptInsertionAdapter = InsertionAdapter(
            database,
            'QuizAttempt',
            (QuizAttempt item) => <String, Object?>{
                  'id': item.id,
                  'title': item.title,
                  'date': item.date,
                  'score': item.score,
                  'totalQuestions': item.totalQuestions,
                  'timeTaken': item.timeTaken,
                  'results': _resultConverter.encode(item.results)
                });

  final sqflite.DatabaseExecutor database;

  final StreamController<String> changeListener;

  final QueryAdapter _queryAdapter;

  final InsertionAdapter<Quiz> _quizInsertionAdapter;

  final InsertionAdapter<QuizAttempt> _quizAttemptInsertionAdapter;

  @override
  Future<List<Quiz>> findAllQuizzes() async {
    return _queryAdapter.queryList('SELECT * FROM Quiz ORDER BY date DESC',
        mapper: (Map<String, Object?> row) => Quiz(
            id: row['id'] as int?,
            title: row['title'] as String,
            description: row['description'] as String,
            numOfQuestions: row['numOfQuestions'] as int,
            date: row['date'] as String,
            questions:
                _questionListConverter.decode(row['questions'] as String),
            timeLimit: row['timeLimit'] as int?,
            userId: row['userId'] as String?,
            isPublic: (row['isPublic'] as int) != 0,
            username: row['username'] as String?));
  }

  @override
  Future<List<QuizAttempt>> findAttemptsByQuizTitle(String title) async {
    return _queryAdapter.queryList(
        'SELECT * FROM QuizAttempt WHERE title = ?1 ORDER BY date DESC',
        mapper: (Map<String, Object?> row) => QuizAttempt(
            id: row['id'] as int?,
            title: row['title'] as String,
            date: row['date'] as String,
            score: row['score'] as int,
            totalQuestions: row['totalQuestions'] as int,
            timeTaken: row['timeTaken'] as int,
            results: _resultConverter.decode(row['results'] as String)),
        arguments: [title]);
  }

  @override
  Future<void> insertQuiz(Quiz quiz) async {
    await _quizInsertionAdapter.insert(quiz, OnConflictStrategy.abort);
  }

  @override
  Future<void> insertAttempt(QuizAttempt attempt) async {
    await _quizAttemptInsertionAdapter.insert(
        attempt, OnConflictStrategy.abort);
  }
}

// ignore_for_file: unused_element
final _questionListConverter = QuestionListConverter();
final _resultConverter = ResultConverter();
