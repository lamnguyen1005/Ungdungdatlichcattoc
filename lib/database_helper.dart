import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'models.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  factory DatabaseHelper() => _instance;
  DatabaseHelper._internal();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDb();
    return _database!;
  }

  Future<Database> _initDb() async {
    String path = join(await getDatabasesPath(), 'haircut_app.db');
    return await openDatabase(
      path,
      version: 2, // TĂNG VERSION
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE users(
            id INTEGER PRIMARY KEY AUTOINCREMENT, 
            username TEXT UNIQUE, 
            password TEXT, 
            role TEXT
          )
        ''');

        await db.execute('''
          CREATE TABLE hairstyles(
            id INTEGER PRIMARY KEY AUTOINCREMENT, 
            name TEXT, 
            price REAL
          )
        ''');

        await db.execute('''
          CREATE TABLE barbers(
            id INTEGER PRIMARY KEY AUTOINCREMENT, 
            name TEXT NOT NULL,
            specialty TEXT,
            phone TEXT
          )
        ''');

        await db.execute('''
          CREATE TABLE appointments(
            id INTEGER PRIMARY KEY AUTOINCREMENT, 
            user_id INTEGER, 
            hairstyle_id INTEGER, 
            barber_id INTEGER,
            date_time TEXT, 
            status TEXT,
            FOREIGN KEY (user_id) REFERENCES users (id), 
            FOREIGN KEY (hairstyle_id) REFERENCES hairstyles (id),
            FOREIGN KEY (barber_id) REFERENCES barbers (id)
          )
        ''');

        // Dữ liệu mẫu
        await db.execute('''
          INSERT INTO users (username, password, role) 
          VALUES ('admin', '123', 'admin'), ('user', '123', 'user')
        ''');

        await db.execute('''
          INSERT INTO hairstyles (name, price) VALUES 
            ('Undercut', 50000), ('Mohican', 60000), ('Side Part', 55000),
            ('Quiff', 65000), ('Pompadour', 70000), ('Buzz Cut', 40000),
            ('Crew Cut', 45000), ('Slick Back', 80000), ('French Crop', 60000),
            ('Two Block', 75000), ('Mullet', 85000), ('Layer Nam', 70000),
            ('Faux Hawk', 65000), ('Textured Crop', 60000), ('Comb Over', 55000),
            ('Ivy League', 60000), ('Middle Part', 55000), ('Short Fade', 50000),
            ('Short Quiff', 55000), ('Spiky', 50000)
        ''');

        await db.execute('''
          INSERT INTO barbers (name, specialty, phone) VALUES 
            ('Anh Hùng', 'Senior Stylist - Fade & Undercut', '0987654321'),
            ('Anh Quân', 'Master Barber - Classic Style', '0978123456'),
            ('Chị Lan', 'Chuyên Layer & Modern', '0912345678'),
            ('Anh Minh', 'Tất cả kiểu tóc', '0934567890')
        ''');
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await db.execute('''
            CREATE TABLE IF NOT EXISTS barbers(
              id INTEGER PRIMARY KEY AUTOINCREMENT, 
              name TEXT NOT NULL,
              specialty TEXT,
              phone TEXT
            )
          ''');
          await db.execute('ALTER TABLE appointments ADD COLUMN barber_id INTEGER');
        }
      },
    );
  }

  // ==================== CRUD THỢ CẮT ====================
  Future<List<Map<String, dynamic>>> getBarbers() async {
    final db = await database;
    return await db.query('barbers', orderBy: 'id');
  }

  Future<int> addBarber(String name, String specialty, String phone) async {
    final db = await database;
    return await db.insert('barbers', {'name': name, 'specialty': specialty, 'phone': phone});
  }

  Future<int> updateBarber(int id, String name, String specialty, String phone) async {
    final db = await database;
    return await db.update('barbers', {'name': name, 'specialty': specialty, 'phone': phone}, where: 'id = ?', whereArgs: [id]);
  }

  Future<int> deleteBarber(int id) async {
    final db = await database;
    return await db.delete('barbers', where: 'id = ?', whereArgs: [id]);
  }

  // ==================== CÁC HÀM CŨ (ĐÃ CẬP NHẬT) ====================
  Future<bool> registerUser(String username, String password) async {
    final db = await database;
    var res = await db.query('users', where: 'username = ?', whereArgs: [username]);
    if (res.isNotEmpty) return false;
    await db.insert('users', {'username': username, 'password': password, 'role': 'user'});
    return true;
  }

  Future<User?> login(String username, String password) async {
    final db = await database;
    var res = await db.query('users', where: 'username = ? AND password = ?', whereArgs: [username, password]);
    if (res.isNotEmpty) {
      return User(id: res[0]['id'] as int, username: res[0]['username'] as String, password: res[0]['password'] as String, role: res[0]['role'] as String);
    }
    return null;
  }

  Future<List<Map<String, dynamic>>> getClients() async {
    final db = await database;
    return await db.query('users', where: 'role = ?', whereArgs: ['user']);
  }

  Future<List<Map<String, dynamic>>> getHairstyles() async {
    final db = await database;
    return await db.query('hairstyles', orderBy: 'id DESC');
  }

  Future<int> addHairstyle(String name, double price) async {
    final db = await database;
    return await db.insert('hairstyles', {'name': name, 'price': price});
  }

  Future<int> updateHairstyle(int id, String name, double price) async {
    final db = await database;
    return await db.update('hairstyles', {'name': name, 'price': price}, where: 'id = ?', whereArgs: [id]);
  }

  Future<int> deleteHairstyle(int id) async {
    final db = await database;
    return await db.delete('hairstyles', where: 'id = ?', whereArgs: [id]);
  }

  Future<int> bookAppointment(Appointment appt) async {
    final db = await database;
    return await db.insert('appointments', appt.toMap());
  }

  Future<List<Map<String, dynamic>>> getUserHistory(int userId) async {
    final db = await database;
    return await db.rawQuery('''
      SELECT a.id, a.date_time, a.status, h.name as style_name, h.price, 
             b.name as barber_name
      FROM appointments a 
      JOIN hairstyles h ON a.hairstyle_id = h.id 
      JOIN barbers b ON a.barber_id = b.id
      WHERE a.user_id = ? 
      ORDER BY a.id DESC
    ''', [userId]);
  }

  Future<List<Map<String, dynamic>>> getAllAppointments() async {
    final db = await database;
    return await db.rawQuery('''
      SELECT a.id, a.user_id, a.hairstyle_id, a.barber_id, a.date_time, a.status, 
             u.username, h.name as style_name, b.name as barber_name
      FROM appointments a 
      JOIN users u ON a.user_id = u.id 
      JOIN hairstyles h ON a.hairstyle_id = h.id
      JOIN barbers b ON a.barber_id = b.id
      ORDER BY a.id DESC
    ''');
  }

  Future<void> updateAppointmentStatus(int id, String status) async {
    final db = await database;
    await db.update('appointments', {'status': status}, where: 'id = ?', whereArgs: [id]);
  }

  Future<void> editAppointment(int id, int hairstyleId, int barberId, String dateTime) async {
    final db = await database;
    await db.update('appointments', {'hairstyle_id': hairstyleId, 'barber_id': barberId, 'date_time': dateTime}, where: 'id = ?', whereArgs: [id]);
  }

  Future<void> deleteAppointment(int id) async {
    final db = await database;
    await db.delete('appointments', where: 'id = ?', whereArgs: [id]);
  }

  Future<Map<String, dynamic>> getStatistics() async {
    final db = await database;
    var revResult = await db.rawQuery('''
      SELECT SUM(h.price) as total_revenue 
      FROM appointments a 
      JOIN hairstyles h ON a.hairstyle_id = h.id 
      WHERE a.status = 'approved'
    ''');
    var apptResult = await db.rawQuery('SELECT COUNT(*) as total FROM appointments');
    var pendingResult = await db.rawQuery('SELECT COUNT(*) as pending FROM appointments WHERE status = "pending"');
    return {
      'revenue': revResult.isNotEmpty && revResult[0]['total_revenue'] != null ? revResult[0]['total_revenue'] : 0.0,
      'total_appointments': apptResult.isNotEmpty ? apptResult[0]['total'] : 0,
      'pending_appointments': pendingResult.isNotEmpty ? pendingResult[0]['pending'] : 0,
    };
  }
}