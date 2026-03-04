import 'package:flutter/material.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
  Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDb();
    return _database!;
  }

  Future<Database> _initDb() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'checkout.db');
    return openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE card(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            number TEXT,
            valid_until TEXT,
            cvv TEXT,
            holder TEXT
          )
        ''');
      },
    );
  }

  Future<void> saveCard() async {
    final db = await database;
    await db.delete('card'); // Only one card stored
    await db.insert('card', {
      'number': _numberController.text,
      'valid_until': _validUntilController.text,
      'cvv': _cvvController.text,
      'holder': _holderController.text,
    });
  }

  Future<void> loadCard() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('card');
    if (maps.isNotEmpty) {
      final card = maps.first;
      _numberController.text = card['number'] ?? '';
      _validUntilController.text = card['valid_until'] ?? '';
      _cvvController.text = card['cvv'] ?? '';
      _holderController.text = card['holder'] ?? '';
    }
  }
  @override
  void initState() {
    super.initState();
    loadCard();
  }

void main() {
  runApp(const CheckoutApp());
}

class CheckoutApp extends StatelessWidget {
  const CheckoutApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Checkout',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: const CheckoutView(),
    );
  }
}

class CheckoutView extends StatefulWidget {
  const CheckoutView({super.key});

  @override
  State<CheckoutView> createState() => _CheckoutViewState();
}

class _CheckoutViewState extends State<CheckoutView> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _numberController = TextEditingController();
  final TextEditingController _validUntilController = TextEditingController();
  final TextEditingController _cvvController = TextEditingController();
  final TextEditingController _holderController = TextEditingController();

  Database? _database;

  @override
  void initState() {
    super.initState();
    loadCard();
  }

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDb();
    return _database!;
  }

  Future<Database> _initDb() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'checkout.db');
    return openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE card(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            number TEXT,
            valid_until TEXT,
            cvv TEXT,
            holder TEXT
          )
        ''');
      },
    );
  }

  Future<void> saveCard() async {
    final db = await database;
    await db.delete('card'); // Only one card stored
    await db.insert('card', {
      'number': _numberController.text,
      'valid_until': _validUntilController.text,
      'cvv': _cvvController.text,
      'holder': _holderController.text,
    });
  }

  Future<void> loadCard() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('card');
    if (maps.isNotEmpty) {
      final card = maps.first;
      _numberController.text = card['number'] ?? '';
      _validUntilController.text = card['valid_until'] ?? '';
      _cvvController.text = card['cvv'] ?? '';
      _holderController.text = card['holder'] ?? '';
    }
  }

  @override
  void dispose() {
    _numberController.dispose();
    _validUntilController.dispose();
    _cvvController.dispose();
    _holderController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Checkout'),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Credit card image
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 16.0),
              child: Image.network(
                'https://img.icons8.com/color/480/000000/bank-card-back-side.png',
                height: 180,
              ),
            ),
            Form(
              key: _formKey,
              child: Column(
                children: [
                  TextFormField(
                    controller: _numberController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Card Number',
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter card number';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _validUntilController,
                          keyboardType: TextInputType.datetime,
                          decoration: const InputDecoration(
                            labelText: 'Valid Until',
                            hintText: 'MM/YY',
                            border: OutlineInputBorder(),
                          ),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Enter expiry';
                            }
                            return null;
                          },
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: TextFormField(
                          controller: _cvvController,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            labelText: 'CVV',
                            border: OutlineInputBorder(),
                          ),
                          obscureText: true,
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Enter CVV';
                            }
                            return null;
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _holderController,
                    decoration: const InputDecoration(
                      labelText: 'Card Holder',
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Enter card holder';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: () async {
                      if (_formKey.currentState!.validate()) {
                        await saveCard();
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Card saved locally!')),
                        );
                      }
                    },
                    child: const Text('Save'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
