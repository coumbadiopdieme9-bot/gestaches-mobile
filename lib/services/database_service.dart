import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class DatabaseService {
  static Database? _database;

  static Future<Database> get database async {
    if (_database != null) return _database!;

    _database = await _initDatabase();
    return _database!;
  }

  static Future<Database> _initDatabase() async {
    final databasesPath = await getDatabasesPath();

    final path = join(
      databasesPath,
      'gestaches.db',
    );

    return await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE tasks (
            documentId TEXT PRIMARY KEY,
            id INTEGER,
            userId INTEGER,
            title TEXT NOT NULL,
            description TEXT,
            date TEXT,
            priority TEXT,
            completed INTEGER
          )
        ''');
      },
    );
  }

  static Future<void> saveTasks(
      List<Map<String, dynamic>> tasks,
      int? userId,
      ) async {
    final db = await database;

    await db.transaction((txn) async {
      // On supprime l'ancien cache de cet utilisateur.
      await txn.delete(
        'tasks',
        where: 'userId = ?',
        whereArgs: [userId],
      );

      for (final task in tasks) {
        await txn.insert(
          'tasks',
          {
            'documentId': task['documentId'],
            'id': task['id'],
            'userId': userId,
            'title': task['title'] ?? '',
            'description': task['description'] ?? '',
            'date': task['date'] ?? '',
            'priority': task['priority'] ?? 'Moyenne',
            'completed': task['completed'] == true ? 1 : 0,
          },
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }
    });
  }

  static Future<List<Map<String, dynamic>>> getTasks(
      int? userId,
      ) async {
    final db = await database;

    final result = await db.query(
      'tasks',
      where: 'userId = ?',
      whereArgs: [userId],
      orderBy: 'date ASC',
    );

    return result.map((task) {
      return {
        'id': task['id'],
        'documentId': task['documentId'],
        'title': task['title'] ?? '',
        'description': task['description'] ?? '',
        'date': task['date'] ?? '',
        'priority': task['priority'] ?? 'Moyenne',
        'completed': task['completed'] == 1,
      };
    }).toList();
  }

  static Future<void> clearTasks(int? userId) async {
    final db = await database;

    await db.delete(
      'tasks',
      where: 'userId = ?',
      whereArgs: [userId],
    );
  }
  static Future<void> saveTask(
      Map<String, dynamic> task,
      int? userId,
      ) async {
    final db = await database;

    await db.insert(
      'tasks',
      {
        'documentId': task['documentId'],
        'id': task['id'],
        'userId': userId,
        'title': task['title'] ?? '',
        'description': task['description'] ?? '',
        'date': task['date'] ?? '',
        'priority': task['priority'] ?? 'Moyenne',
        'completed': task['completed'] == true ? 1 : 0,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  static Future<void> updateTask(
      Map<String, dynamic> task,
      int? userId,
      ) async {
    final db = await database;

    await db.update(
      'tasks',
      {
        'id': task['id'],
        'userId': userId,
        'title': task['title'] ?? '',
        'description': task['description'] ?? '',
        'date': task['date'] ?? '',
        'priority': task['priority'] ?? 'Moyenne',
        'completed': task['completed'] == true ? 1 : 0,
      },
      where: 'documentId = ?',
      whereArgs: [task['documentId']],
    );
  }

  static Future<void> deleteTask(String documentId) async {
    final db = await database;

    await db.delete(
      'tasks',
      where: 'documentId = ?',
      whereArgs: [documentId],
    );
  }
}