import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class SecureStorageDemo extends StatefulWidget {
  const SecureStorageDemo({super.key});

  @override
  State<SecureStorageDemo> createState() => _SecureStorageDemoState();
}

class _SecureStorageDemoState extends State<SecureStorageDemo> {
  final _tokenCtl = TextEditingController(text: _generateDemoToken());

  final _secure = FlutterSecureStorage(
    aOptions: const AndroidOptions(
      encryptedSharedPreferences: false,
    ),
  );

  String _log = 'Ready';

  static String _generateDemoToken() {
    final bytes = List<int>.generate(24, (i) => (DateTime.now().millisecondsSinceEpoch >> (i % 8)) & 0xFF);
    return base64UrlEncode(bytes).replaceAll('=', '');
  }

  Future<void> _save() async {
    final token = _tokenCtl.text.trim();
    try {
      await _secure.write(
        key: 'access_token',
        value: token,
        iOptions: const IOSOptions(accessibility: KeychainAccessibility.first_unlock),
      );
      setState(() => _log = 'Saved');
    } catch (e) {
      setState(() => _log = 'Save error: $e');
    }
  }

  Future<void> _read() async {
    try {
      final value = await _secure.read(key: 'access_token');
      setState(() => _log = 'Read: ${value ?? "<null>"}');
    } catch (e) {
      setState(() => _log = 'Read error: $e');
    }
  }

  Future<void> _delete() async {
    try {
      await _secure.delete(key: 'access_token');
      setState(() => _log = 'Deleted');
    } catch (e) {
      setState(() => _log = 'Delete error: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('🔒 Secure Data Storage (demo)'),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(children: [
          const SizedBox(height: 8),
          TextField(
            controller: _tokenCtl,
            decoration: const InputDecoration(
              labelText: 'Token',
              border: OutlineInputBorder(),
              helperText: 'Enter token to save/read/delete',
            ),
          ),
          const SizedBox(height: 20),
          Wrap(spacing: 12, runSpacing: 8, children: [
            ElevatedButton.icon(
              onPressed: _save,
              icon: Icon(Icons.save),
              label: Text('Save'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                foregroundColor: Colors.white,
                padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              ),
            ),
            ElevatedButton.icon(
              onPressed: _read,
              icon: Icon(Icons.read_more),
              label: Text('Read'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue,
                foregroundColor: Colors.white,
                padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              ),
            ),
            ElevatedButton.icon(
              onPressed: _delete,
              icon: Icon(Icons.delete),
              label: Text('Delete'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
                padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              ),
            ),
          ]),
          const SizedBox(height: 20),
          Card(
            elevation: 2,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Status:',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 8),
                  Text(
                    _log,
                    style: TextStyle(fontSize: 14, fontFamily: 'monospace'),
                  ),
                ],
              ),
            ),
          ),
          const Spacer(),
          Card(
            elevation: 1,
            color: Colors.blue.shade50,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                children: [
                  Text(
                    'Note: biometrics can guard key use (Keychain/Keystore), not shown here.',
                    style: TextStyle(fontSize: 12, color: Colors.blue.shade700),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
        ]),
      ),
    );
  }
}
