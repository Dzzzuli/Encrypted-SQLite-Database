import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:sqflite_sqlcipher/sqflite.dart';

import 'secure_storage_demo.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '🔒 Encrypted Database Demo',
      theme: ThemeData(primarySwatch: Colors.deepPurple),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('🔒 Encrypted Database Demo'),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              elevation: 4,
              child: InkWell(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const EncryptedPasswordManager(),
                    ),
                  );
                },
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    children: [
                      Icon(Icons.password, size: 64, color: Colors.blue),
                      SizedBox(height: 16),
                      Text(
                        'Encrypted Password Manager',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Colors.blue,
                        ),
                      ),
                      SizedBox(height: 8),
                      Text(
                        'SQLite sa enkripcijom',
                        style: TextStyle(fontSize: 16, color: Colors.grey[600]),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              ),
            ),
            SizedBox(height: 20),
            Card(
              elevation: 4,
              child: InkWell(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const SecureStorageDemo(),
                    ),
                  );
                },
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    children: [
                      Icon(Icons.security, size: 64, color: Colors.deepPurple),
                      SizedBox(height: 16),
                      Text(
                        'Secure Data Storage Demo',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Colors.deepPurple,
                        ),
                      ),
                      SizedBox(height: 8),
                      Text(
                        'iOS Keychain + Android Keystore',
                        style: TextStyle(fontSize: 16, color: Colors.grey[600]),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class EncryptedPasswordManager extends StatefulWidget {
  const EncryptedPasswordManager({super.key});

  @override
  State<EncryptedPasswordManager> createState() => _EncryptedPasswordManagerState();
}

class _EncryptedPasswordManagerState extends State<EncryptedPasswordManager> {
  Database? _db;
  final storage = const FlutterSecureStorage();
  List<Map<String, dynamic>> _passwords = [];

  final _serviceController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _initDatabase();
  }

  String _generateKey() {
    const chars = 'abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';
    return List.generate(32, (index) => chars[Random().nextInt(chars.length)]).join();
  }

  Future<void> _initDatabase() async {
    String? dbKey = await storage.read(key: 'db_key');
    if (dbKey == null) {
      dbKey = _generateKey();
      await storage.write(key: 'db_key', value: dbKey);
    }

    String dbPath = '${await getDatabasesPath()}/secure_passwords.db';
    _db = await openDatabase(
      dbPath,
      password: dbKey,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE passwords (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            service TEXT,
            password TEXT
          )
        ''');
      },
    );
    print('DB encryption key: $dbKey');

    _loadPasswords();
  }

  Future<void> _loadPasswords() async {
    if (_db == null) return;
    final data = await _db!.query('passwords', orderBy: 'id DESC');
    setState(() {
      _passwords = data;
    });
  }

  Future<void> _addPassword() async {
    final service = _serviceController.text.trim();
    final password = _passwordController.text.trim();

    if (service.isEmpty || password.isEmpty) return;

    await _db!.insert('passwords', {'service': service, 'password': password});
    _serviceController.clear();
    _passwordController.clear();
    _loadPasswords();
    Navigator.of(context).pop();
  }

  Future<void> _deletePassword(int id) async {
    await _db!.delete('passwords', where: 'id = ?', whereArgs: [id]);
    _loadPasswords();
  }

  void _showAddDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add New Password'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _serviceController,
              decoration: const InputDecoration(labelText: 'Service'),
            ),
            TextField(
              controller: _passwordController,
              decoration: const InputDecoration(labelText: 'Password'),
              obscureText: true,
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Cancel')),
          ElevatedButton(onPressed: _addPassword, child: const Text('Save')),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('🔐 Password Manager'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        actions: [
          IconButton(icon: const Icon(Icons.add), onPressed: _showAddDialog),
        ],
      ),
      body: _passwords.isEmpty
          ? const Center(
              child: Text(
                'No passwords saved yet.\nTap + to add one.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16),
              ),
            )
          : ListView.builder(
              itemCount: _passwords.length,
              itemBuilder: (context, index) {
                final item = _passwords[index];
                return Card(
                  margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  child: ListTile(
                    title: Text(item['service']),
                    subtitle: Text(item['password']),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete, color: Colors.red),
                      onPressed: () => _deletePassword(item['id']),
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showAddDialog,
        icon: const Icon(Icons.add),
        label: const Text("Add Password"),
        backgroundColor: Colors.blue,
      ),
    );
  }
}
