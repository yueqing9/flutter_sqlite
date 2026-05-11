import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:path/path.dart' show join;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';

class Dog {
  final int id;
  final String name;
  final int age;

  Dog({required this.id, required this.name, required this.age});

  Map<String, Object?> toMap() {
    return {'id': id, 'name': name, 'age': age};
  }

  @override
  String toString() {
    return 'Dog{id: $id, name: $name, age: $age}';
  }
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  if (kIsWeb) {
    databaseFactory = databaseFactoryFfiWeb;
  } else if (Platform.isWindows || Platform.isLinux) {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  }

  final database = openDatabase(
    join(await getDatabasesPath(), 'doggie_database.db'),
    onCreate: (db, version) {
      return db.execute(
        'CREATE TABLE dogs(id INTEGER PRIMARY KEY, name TEXT, age INTEGER)',
      );
    },
    version: 1,
  );

  Future<void> insertDog(Dog dog) async {
    final db = await database;
    await db.insert(
      'dogs',
      dog.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<Dog>> dogs() async {
    final db = await database;
    final List<Map<String, Object?>> dogMaps = await db.query('dogs');
    return [
      for (final {'id': id as int, 'name': name as String, 'age': age as int}
          in dogMaps)
        Dog(id: id, name: name, age: age),
    ];
  }

  Future<void> updateDog(Dog dog) async {
    final db = await database;
    await db.update(
      'dogs',
      dog.toMap(),
      where: 'id = ?',
      whereArgs: [dog.id],
    );
  }

  Future<void> deleteDog(int id) async {
    final db = await database;
    await db.delete(
      'dogs',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  runApp(DogApp(
    insertDog: insertDog,
    dogs: dogs,
    updateDog: updateDog,
    deleteDog: deleteDog,
  ));
}

class DogApp extends StatelessWidget {
  final Future<void> Function(Dog) insertDog;
  final Future<List<Dog>> Function() dogs;
  final Future<void> Function(Dog) updateDog;
  final Future<void> Function(int) deleteDog;

  const DogApp({
    super.key,
    required this.insertDog,
    required this.dogs,
    required this.updateDog,
    required this.deleteDog,
  });

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SQLite Demo',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
      ),
      home: DogListPage(
        insertDog: insertDog,
        dogs: dogs,
        updateDog: updateDog,
        deleteDog: deleteDog,
      ),
    );
  }
}

class DogListPage extends StatefulWidget {
  final Future<void> Function(Dog) insertDog;
  final Future<List<Dog>> Function() dogs;
  final Future<void> Function(Dog) updateDog;
  final Future<void> Function(int) deleteDog;

  const DogListPage({
    super.key,
    required this.insertDog,
    required this.dogs,
    required this.updateDog,
    required this.deleteDog,
  });

  @override
  State<DogListPage> createState() => _DogListPageState();
}

class _DogListPageState extends State<DogListPage> {
  List<Dog> _dogList = [];

  @override
  void initState() {
    super.initState();
    _refreshDogs();
  }

  Future<void> _refreshDogs() async {
    final list = await widget.dogs();
    setState(() {
      _dogList = list;
    });
  }

  void _showAddDialog() {
    final nameCtrl = TextEditingController();
    final ageCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (BuildContext ctx) => AlertDialog(
        title: const Text('添加 Dog'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Name')),
            TextField(controller: ageCtrl, decoration: const InputDecoration(labelText: 'Age'), keyboardType: TextInputType.number),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('取消')),
          TextButton(
            onPressed: () async {
              final name = nameCtrl.text;
              final age = int.tryParse(ageCtrl.text) ?? 0;
              if (name.isNotEmpty) {
                await widget.insertDog(Dog(id: _dogList.length, name: name, age: age));
                await _refreshDogs();
                if (ctx.mounted) Navigator.pop(ctx);
              }
            },
            child: const Text('确定'),
          ),
        ],
      ),
    );
  }

  void _showEditDialog(Dog dog) {
    final nameCtrl = TextEditingController(text: dog.name);
    final ageCtrl = TextEditingController(text: dog.age.toString());

    showDialog(
      context: context,
      builder: (BuildContext ctx) => AlertDialog(
        title: const Text('编辑 Dog'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Name')),
            TextField(controller: ageCtrl, decoration: const InputDecoration(labelText: 'Age'), keyboardType: TextInputType.number),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('取消')),
          TextButton(
            onPressed: () async {
              final name = nameCtrl.text;
              final age = int.tryParse(ageCtrl.text) ?? 0;
              if (name.isNotEmpty) {
                await widget.updateDog(Dog(id: dog.id, name: name, age: age));
                await _refreshDogs();
                if (ctx.mounted) Navigator.pop(ctx);
              }
            },
            child: const Text('保存'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: const Text('SQLite Demo'),
      ),
      body: _dogList.isEmpty
          ? const Center(child: Text('暂无数据，点击右下角添加'))
          : ListView.builder(
              itemCount: _dogList.length,
              itemBuilder: (ctx, i) {
                final dog = _dogList[i];
                return ListTile(
                  title: Text(dog.name),
                  subtitle: Text('Age: ${dog.age}  ID: ${dog.id}'),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit),
                        onPressed: () => _showEditDialog(dog),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete),
                        onPressed: () async {
                          await widget.deleteDog(dog.id);
                          await _refreshDogs();
                        },
                      ),
                    ],
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddDialog,
        tooltip: '添加 Dog',
        child: const Icon(Icons.add),
      ),
    );
  }
}
