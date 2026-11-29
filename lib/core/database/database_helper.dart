import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:uuid/uuid.dart';
import '../models/models.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;
  final _uuid = const Uuid();

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('klinik_romana.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
    );
  }

  Future _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE users (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        email TEXT UNIQUE NOT NULL,
        role TEXT NOT NULL,
        specialty TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE patients (
        id TEXT PRIMARY KEY,
        medical_record_no TEXT UNIQUE NOT NULL,
        name TEXT NOT NULL,
        nik TEXT,
        date_of_birth TEXT NOT NULL,
        gender TEXT NOT NULL,
        phone TEXT,
        address TEXT,
        bpjs_no TEXT,
        created_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE visits (
        id TEXT PRIMARY KEY,
        patient_id TEXT NOT NULL,
        doctor_id TEXT,
        service_type TEXT NOT NULL,
        status TEXT NOT NULL,
        registered_at TEXT NOT NULL,
        queue_number TEXT,
        notes TEXT,
        FOREIGN KEY (patient_id) REFERENCES patients (id)
      )
    ''');

    await db.execute('''
      CREATE TABLE triage_records (
        id TEXT PRIMARY KEY,
        visit_id TEXT NOT NULL,
        nurse_id TEXT NOT NULL,
        bp_systolic REAL,
        bp_diastolic REAL,
        temperature REAL,
        pulse INTEGER,
        respiratory_rate INTEGER,
        weight REAL,
        height REAL,
        complaint TEXT,
        status TEXT NOT NULL,
        created_at TEXT NOT NULL,
        FOREIGN KEY (visit_id) REFERENCES visits (id)
      )
    ''');

    await db.execute('''
      CREATE TABLE clinical_encounters (
        id TEXT PRIMARY KEY,
        visit_id TEXT NOT NULL,
        doctor_id TEXT NOT NULL,
        subjective TEXT,
        objective TEXT,
        assessment TEXT,
        plan TEXT,
        status TEXT NOT NULL,
        signed_at TEXT,
        created_at TEXT NOT NULL,
        FOREIGN KEY (visit_id) REFERENCES visits (id)
      )
    ''');

    await db.execute('''
      CREATE TABLE medicines (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        generic_name TEXT,
        unit TEXT NOT NULL,
        price REAL NOT NULL,
        stock INTEGER NOT NULL,
        expiry_date TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE prescriptions (
        id TEXT PRIMARY KEY,
        visit_id TEXT NOT NULL,
        encounter_id TEXT NOT NULL,
        medicine_id TEXT NOT NULL,
        medicine_name TEXT NOT NULL,
        quantity INTEGER NOT NULL,
        dosage TEXT NOT NULL,
        status TEXT NOT NULL,
        created_at TEXT NOT NULL,
        FOREIGN KEY (visit_id) REFERENCES visits (id)
      )
    ''');

    await db.execute('''
      CREATE TABLE invoices (
        id TEXT PRIMARY KEY,
        visit_id TEXT NOT NULL,
        service_fee REAL NOT NULL,
        medicine_fee REAL NOT NULL,
        total REAL NOT NULL,
        status TEXT NOT NULL,
        created_at TEXT NOT NULL,
        FOREIGN KEY (visit_id) REFERENCES visits (id)
      )
    ''');

    // Seed demo data
    await _seedData(db);
  }

  Future _seedData(Database db) async {
    // Users
    final users = [
      {'id': 'u1', 'name': 'Siti Aminah', 'email': 'resepsionis@klinikromana.com', 'role': 'receptionist'},
      {'id': 'u2', 'name': 'Nurse Rina', 'email': 'perawat@klinikromana.com', 'role': 'nurse'},
      {'id': 'u3', 'name': 'Dr. Budi Santoso', 'email': 'dokter@klinikromana.com', 'role': 'doctor', 'specialty': 'Umum'},
      {'id': 'u4', 'name': 'Apoteker Andi', 'email': 'farmasi@klinikromana.com', 'role': 'pharmacy'},
      {'id': 'u5', 'name': 'Kasir Maya', 'email': 'kasir@klinikromana.com', 'role': 'cashier'},
      {'id': 'u6', 'name': 'Admin Romana', 'email': 'admin@klinikromana.com', 'role': 'admin'},
    ];
    for (var u in users) {
      await db.insert('users', u);
    }

    // Medicines
    final medicines = [
      {'id': 'm1', 'name': 'Paracetamol 500mg', 'generic_name': 'Paracetamol', 'unit': 'Tablet', 'price': 500.0, 'stock': 200, 'expiry_date': '2027-12-31'},
      {'id': 'm2', 'name': 'Amoxicillin 500mg', 'generic_name': 'Amoxicillin', 'unit': 'Kapsul', 'price': 1500.0, 'stock': 100, 'expiry_date': '2026-06-30'},
      {'id': 'm3', 'name': 'Vitamin C 1000mg', 'generic_name': 'Ascorbic Acid', 'unit': 'Tablet', 'price': 800.0, 'stock': 150, 'expiry_date': '2027-03-15'},
      {'id': 'm4', 'name': 'OBH Combi', 'generic_name': 'Guaifenesin', 'unit': 'Botol', 'price': 25000.0, 'stock': 50, 'expiry_date': '2026-09-01'},
    ];
    for (var m in medicines) {
      await db.insert('medicines', m);
    }

    // Sample patient
    final patientId = _uuid.v4();
    await db.insert('patients', {
      'id': patientId,
      'medical_record_no': 'RM-2026-001',
      'name': 'Ahmad Fauzi',
      'nik': '3201010101900001',
      'date_of_birth': '1990-01-01',
      'gender': 'Laki-laki',
      'phone': '081234567890',
      'address': 'Jl. Merdeka No. 10, Jakarta',
      'bpjs_no': '0001234567890',
      'created_at': DateTime.now().toIso8601String(),
    });
  }

  // User methods
  Future<User?> getUserByEmail(String email) async {
    final db = await database;
    final maps = await db.query('users', where: 'email = ?', whereArgs: [email]);
    if (maps.isEmpty) return null;
    return User.fromMap(maps.first);
  }

  Future<List<User>> getUsersByRole(String role) async {
    final db = await database;
    final maps = await db.query('users', where: 'role = ?', whereArgs: [role]);
    return maps.map((m) => User.fromMap(m)).toList();
  }

  // Patient methods
  Future<List<Patient>> getAllPatients() async {
    final db = await database;
    final maps = await db.query('patients', orderBy: 'created_at DESC');
    return maps.map((m) => Patient.fromMap(m)).toList();
  }

  Future<Patient?> getPatientById(String id) async {
    final db = await database;
    final maps = await db.query('patients', where: 'id = ?', whereArgs: [id]);
    if (maps.isEmpty) return null;
    return Patient.fromMap(maps.first);
  }

  Future<String> insertPatient(Patient patient) async {
    final db = await database;
    await db.insert('patients', patient.toMap());
    return patient.id;
  }

  // Visit methods
  Future<List<Visit>> getVisitsByStatus(String status) async {
    final db = await database;
    final maps = await db.query('visits', where: 'status = ?', whereArgs: [status], orderBy: 'registered_at DESC');
    return maps.map((m) => Visit.fromMap(m)).toList();
  }

  Future<List<Visit>> getAllVisits() async {
    final db = await database;
    final maps = await db.query('visits', orderBy: 'registered_at DESC');
    return maps.map((m) => Visit.fromMap(m)).toList();
  }

  Future<Visit?> getVisitById(String id) async {
    final db = await database;
    final maps = await db.query('visits', where: 'id = ?', whereArgs: [id]);
    if (maps.isEmpty) return null;
    return Visit.fromMap(maps.first);
  }

  Future<String> insertVisit(Visit visit) async {
    final db = await database;
    await db.insert('visits', visit.toMap());
    return visit.id;
  }

  Future<int> updateVisitStatus(String id, String status, {String? queueNumber}) async {
    final db = await database;
    final data = {'status': status};
    if (queueNumber != null) data['queue_number'] = queueNumber;
    return await db.update('visits', data, where: 'id = ?', whereArgs: [id]);
  }

  // Medicine methods
  Future<List<Medicine>> getAllMedicines() async {
    final db = await database;
    final maps = await db.query('medicines');
    return maps.map((m) => Medicine.fromMap(m)).toList();
  }

  Future<int> updateMedicineStock(String id, int newStock) async {
    final db = await database;
    return await db.update('medicines', {'stock': newStock}, where: 'id = ?', whereArgs: [id]);
  }

  // Other CRUD methods can be added as needed
  Future close() async {
    final db = await database;
    db.close();
  }
}
