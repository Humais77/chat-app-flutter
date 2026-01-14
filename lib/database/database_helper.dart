import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  static Database? _database;

  factory DatabaseHelper() => _instance;

  DatabaseHelper._internal();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final databasePath = await getDatabasesPath();
    final path = join(databasePath, 'chat_app.db');

    return await openDatabase(path, version: 1, onCreate: _onCreate);
  }

  Future<void> _onCreate(Database db, int version) async {
    // Chats table
    await db.execute('''
      CREATE TABLE chats(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        chatId TEXT UNIQUE,
        userId TEXT NOT NULL,
        userName TEXT NOT NULL,
        userProfilePic TEXT,
        lastMessage TEXT,
        lastMessageTime TEXT,
        unreadCount INTEGER DEFAULT 0
      )
    ''');

    // Messages table (for offline storage)
    await db.execute('''
      CREATE TABLE messages(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        messageId TEXT UNIQUE,
        chatId TEXT NOT NULL,
        senderId TEXT NOT NULL,
        text TEXT NOT NULL,
        timestamp TEXT NOT NULL,
        isRead INTEGER DEFAULT 0,
        isSynced INTEGER DEFAULT 1
      )
    ''');
  }

  // Chat operations
  Future<void> insertChat(Map<String, dynamic> chat) async {
    final db = await database;
    await db.insert(
      'chats',
      chat,
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<Map<String, dynamic>>> getChats() async {
    final db = await database;
    return await db.query('chats', orderBy: 'lastMessageTime DESC');
  }

  // Message operations
  Future<void> insertMessage(Map<String, dynamic> message) async {
    final db = await database;
    await db.insert(
      'messages',
      message,
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<Map<String, dynamic>>> getMessages(String chatId) async {
    final db = await database;
    return await db.query(
      'messages',
      where: 'chatId = ?',
      whereArgs: [chatId],
      orderBy: 'timestamp ASC',
    );
  }

  // For sync repository - add these methods
  Future<List<Map<String, dynamic>>> getUnsyncedMessages() async {
    final db = await database;
    return await db.query('messages', where: 'isSynced = 0');
  }

  Future<void> markMessageAsSynced(String messageId) async {
    final db = await database;
    await db.update(
      'messages',
      {'isSynced': 1},
      where: 'messageId = ?',
      whereArgs: [messageId],
    );
  }

  // Contact operations (if needed)
  Future<void> insertContact(Map<String, dynamic> contact) async {
    final db = await database;
    await db.insert(
      'contacts',
      contact,
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<Map<String, dynamic>?> getContact(String contactId) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'contacts',
      where: 'contactId = ?',
      whereArgs: [contactId],
      limit: 1,
    );
    if (maps.isNotEmpty) {
      return maps.first;
    }
    return null;
  }

  Future<void> updateContactLastMessage(
    String contactId,
    String lastMessage,
    DateTime timestamp,
  ) async {
    final db = await database;
    await db.update(
      'contacts',
      {
        'lastMessage': lastMessage,
        'lastMessageTime': timestamp.toIso8601String(),
      },
      where: 'contactId = ?',
      whereArgs: [contactId],
    );
  }

  Future<void> close() async {
    final db = await database;
    await db.close();
  }
}
