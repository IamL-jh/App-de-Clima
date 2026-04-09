import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseService {
  static final DatabaseService _instance = DatabaseService._internal();

  factory DatabaseService() {
    return _instance;
  }

  DatabaseService._internal();

  static Database? _database;

  Future<Database> get database async {
    _database ??= await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'weather_app.db');

    return openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE ciudades_favoritas (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nombre TEXT UNIQUE NOT NULL,
        temperatura REAL,
        descripcion TEXT,
        icono TEXT,
        temp_min REAL,
        temp_max REAL,
        humedad INTEGER,
        timestamp INTEGER
      )
    ''');
  }

  // Insertar o actualizar ciudad favorita con datos del clima
  Future<int> addCiudadConClima({
    required String nombre,
    required double temperatura,
    required String descripcion,
    required String icono,
    required double tempMin,
    required double tempMax,
    required int humedad,
  }) async {
    final db = await database;
    return db.insert(
      'ciudades_favoritas',
      {
        'nombre': nombre,
        'temperatura': temperatura,
        'descripcion': descripcion,
        'icono': icono,
        'temp_min': tempMin,
        'temp_max': tempMax,
        'humedad': humedad,
        'timestamp': DateTime.now().millisecondsSinceEpoch,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  // Obtener todas las ciudades favoritas
  Future<List<Map<String, dynamic>>> getCiudadesFavoritas() async {
    final db = await database;
    return db.query(
      'ciudades_favoritas',
      orderBy: 'nombre ASC',
    );
  }

  // Eliminar ciudad favorita por nombre
  Future<int> deleteCiudad(String nombre) async {
    final db = await database;
    return db.delete(
      'ciudades_favoritas',
      where: 'nombre = ?',
      whereArgs: [nombre],
    );
  }

  // Verificar si una ciudad es favorita
  Future<bool> esFavorita(String nombre) async {
    final db = await database;
    final result = await db.query(
      'ciudades_favoritas',
      where: 'nombre = ?',
      whereArgs: [nombre],
    );
    return result.isNotEmpty;
  }

  // Obtener datos de una ciudad favorita
  Future<Map<String, dynamic>?> getCiudadData(String nombre) async {
    final db = await database;
    final result = await db.query(
      'ciudades_favoritas',
      where: 'nombre = ?',
      whereArgs: [nombre],
    );
    return result.isNotEmpty ? result.first : null;
  }

  // Limpiar base de datos (útil para testing)
  Future<void> clearDatabase() async {
    final db = await database;
    await db.delete('ciudades_favoritas');
  }
}
