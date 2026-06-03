import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:sales/models/proveedor.dart';

class DatabaseHelper {
  static const String _dbName = 'sales.db';
  static const int _version = 3;
  static const String _table = 'clients';
  static const String _tableProveedores = 'proveedores';

  static final DatabaseHelper instance = DatabaseHelper._internal();
  static Database? _database;

  DatabaseHelper._internal();

  factory DatabaseHelper() => instance;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB();
    return _database!;
  }

  Future<Database> _initDB() async {
    final path = join(await getDatabasesPath(), _dbName);
    return await openDatabase(
      path,
      version: _version,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    // Tabla original de clientes
    await db.execute('''
      CREATE TABLE $_table (
        id               INTEGER PRIMARY KEY AUTOINCREMENT,
        name             TEXT NOT NULL,
        document_number  TEXT NOT NULL,
        is_synced        INTEGER NOT NULL DEFAULT 0,
        server_id        INTEGER
      )
    ''');

    // 3. NUEVA TABLA EN ONCREATE: Para nuevas instalaciones de la app
    await db.execute('''
      CREATE TABLE $_tableProveedores (
        id        INTEGER PRIMARY KEY AUTOINCREMENT,
        nombre    TEXT NOT NULL,
        ruc       TEXT NOT NULL,
        telefono  TEXT NOT NULL,
        isPending INTEGER NOT NULL DEFAULT 0
      )
    ''');
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await db.execute('ALTER TABLE $_table ADD COLUMN server_id INTEGER');
    }
    // 4. NUEVA TABLA EN ONUPGRADE: Como tu app ya está en versión 2, este bloque se ejecutará
    // automáticamente al subir a la versión 3, creando la tabla sin romper nada.
    if (oldVersion < 3) {
      await db.execute('''
        CREATE TABLE $_tableProveedores (
          id        INTEGER PRIMARY KEY AUTOINCREMENT,
          nombre    TEXT NOT NULL,
          ruc       TEXT NOT NULL,
          telefono  TEXT NOT NULL,
          isPending INTEGER NOT NULL DEFAULT 0
        )
      ''');
    }
  }

  // =========================================================================
  // MÉTODOS ORIGINALES (MÓDULO CLIENTES)
  // =========================================================================

  Future<int> insert(Map<String, dynamic> row) async {
    final db = await database;
    return await db.insert(_table, row);
  }

  Future<int> update(int id, Map<String, dynamic> row) async {
    final db = await database;
    return await db.update(
      _table,
      row,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<List<Map<String, dynamic>>> queryAll() async {
    final db = await database;
    return await db.query(_table, orderBy: 'id DESC');
  }

  Future<List<Map<String, dynamic>>> queryPending() async {
    final db = await database;
    return await db.query(
      _table,
      where: 'is_synced = ?',
      whereArgs: [0],
    );
  }

  Future<int> updateSynced(int id, int serverId) async {
    final db = await database;
    return await db.update(
      _table,
      {'is_synced': 1, 'server_id': serverId},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> updateSyncedOnly(int id) async {
    final db = await database;
    return await db.update(
      _table,
      {'is_synced': 1},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> delete(int id) async {
    final db = await database;
    return await db.delete(
      _table,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> deleteAll() async {
    final db = await database;
    await db.delete(_table);
  }

  // =========================================================================
  // 5. SOLUCIÓN: NUEVOS MÉTODOS PARA EL MÓDULO PROVEEDOR (PARTE 2)
  // =========================================================================

  Future<int> insertProveedor(Proveedor proveedor) async {
    final db = await database;
    return await db.insert(_tableProveedores, proveedor.toMap());
  }

  Future<List<Proveedor>> getProveedoresLocal() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(_tableProveedores, orderBy: 'id DESC');
    return maps.map((item) => Proveedor.fromMap(item)).toList();
  }

  Future<List<Proveedor>> getProveedoresPendientes() async {
    final db = await database;
    // Agregamos la línea que hace la consulta real filtrando por isPending = 1
    final List<Map<String, dynamic>> maps = await db.query(
        _tableProveedores,
        where: 'isPending = ?',
        whereArgs: [1]
    );
    return maps.map((item) => Proveedor.fromMap(item)).toList();
  }

  Future<int> deleteProveedorLocal(int id) async {
    final db = await database;
    return await db.delete(
      _tableProveedores,
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}