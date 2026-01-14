import 'package:chat_application_flutter_project/models/contact.dart';
import 'package:chat_application_flutter_project/models/message.dart';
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
    // Messages table
    await db.execute('''
      CREATE TABLE messages(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        messageId TEXT UNIQUE,
        text TEXT NOT NULL,
        senderId TEXT NOT NULL,
        receiverId TEXT NOT NULL,
        timestamp TEXT NOT NULL,
        isMe INTEGER NOT NULL,
        isSynced INTEGER NOT NULL,
        chatId TEXT
      )
    ''');

    // Contacts table
    await db.execute('''
      CREATE TABLE contacts(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        contactId TEXT UNIQUE,
        name TEXT NOT NULL,
        profilePic TEXT,
        lastMessage TEXT,
        lastMessageTime TEXT,
        isSynced INTEGER NOT NULL
      )
    ''');
  }

  // Message operations
  Future<int> insertMessage(Message message) async {
    final db = await database;
    return await db.insert(
      'messages',
      message.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<Message>> getMessages(String chatId) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'messages',
      where: 'chatId = ?',
      whereArgs: [chatId],
      orderBy: 'timestamp ASC',
    );
    return List.generate(maps.length, (i) => Message.fromMap(maps[i]));
  }

  Future<List<Message>> getUnsyncedMessages() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'messages',
      where: 'isSynced = 0',
    );
    return List.generate(maps.length, (i) => Message.fromMap(maps[i]));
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

  Future<void> deleteMessage(String messageId) async {
    final db = await database;
    await db.delete('messages', where: 'messageId = ?', whereArgs: [messageId]);
  }

  // Contact operations
  Future<int> insertContact(Contact contact) async {
    final db = await database;
    return await db.insert(
      'contacts',
      contact.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<Contact>> getContacts() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'contacts',
      orderBy: 'lastMessageTime DESC',
    );
    return List.generate(maps.length, (i) => Contact.fromMap(maps[i]));
  }

  Future<Contact?> getContact(String contactId) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'contacts',
      where: 'contactId = ?',
      whereArgs: [contactId],
      limit: 1,
    );
    if (maps.isNotEmpty) {
      return Contact.fromMap(maps.first);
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

  Future<void> markContactAsSynced(String contactId) async {
    final db = await database;
    await db.update(
      'contacts',
      {'isSynced': 1},
      where: 'contactId = ?',
      whereArgs: [contactId],
    );
  }

  Future<void> deleteContact(String contactId) async {
    final db = await database;
    await db.delete('contacts', where: 'contactId = ?', whereArgs: [contactId]);
  }

  // Close database
  Future<void> close() async {
    final db = await database;
    await db.close();
  }
}
