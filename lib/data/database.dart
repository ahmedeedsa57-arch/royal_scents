import 'dart:convert';
import 'dart:io' show Platform;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';
import '../models/user.dart';
import '../models/perfume.dart';
import '../models/order.dart';
import '../models/category.dart';
import '../core/permissions.dart';
import '../core/rewards.dart';
import '../services/auth_service.dart';

class AppDatabase {
  AppDatabase._();
  static final AppDatabase instance = AppDatabase._();
  Database? _db;
  bool _factoryInitialized = false;

  void _ensureDatabaseFactory() {
    if (_factoryInitialized) return;
    if (kIsWeb) {
      databaseFactory = databaseFactoryFfiWeb;
    } else if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
      sqfliteFfiInit();
      databaseFactory = databaseFactoryFfi;
    }
    _factoryInitialized = true;
  }

  Future<Database> get database async {
    if (_db != null) return _db!;
    _ensureDatabaseFactory();

    final String dbPath;
    if (kIsWeb) {
      dbPath = 'royal_scents.db';
    } else {
      dbPath = join(await getDatabasesPath(), 'royal_scents.db');
    }

    _db = await openDatabase(
      dbPath,
      version: 4,
      onUpgrade: (db, from, to) async {
        if (from < 2) await _upgrade(db);
        if (from < 3) await _addPoints(db);
        if (from < 4) await _addReviews(db);
      },
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE users(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT NOT NULL,
            email TEXT UNIQUE NOT NULL,
            password_hash TEXT NOT NULL,
            role TEXT NOT NULL DEFAULT 'customer',
            status TEXT NOT NULL DEFAULT 'active'
          )
        ''');
        await db.execute('''
          CREATE TABLE perfumes(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT NOT NULL,
            description TEXT NOT NULL,
            image TEXT NOT NULL,
            category TEXT NOT NULL,
            price REAL NOT NULL,
            active INTEGER NOT NULL DEFAULT 1
          )
        ''');
        await db.execute('''
          CREATE TABLE orders(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            user_id INTEGER NOT NULL,
            customer_name TEXT NOT NULL,
            phone TEXT NOT NULL,
            address TEXT NOT NULL,
            payment_method TEXT NOT NULL,
            status TEXT NOT NULL,
            created_at TEXT NOT NULL,
            total REAL NOT NULL,
            items_json TEXT NOT NULL,
            FOREIGN KEY(user_id) REFERENCES users(id)
          )
        ''');

        await _upgrade(db);
        await _addPoints(db);
        await _addReviews(db);

        final seed = _seedPerfumes();
        for (final p in seed) {
          await db.insert('perfumes', p.toMap());
        }

        await db.insert('users', {
          'name': 'مدير المتجر',
          'email': 'admin@royalscents.com',
          'password_hash': AuthService.hash('Admin123!'),
          'role': 'admin',
          'status': 'active',
        });
      },
    );
    return _db!;
  }

  Future<void> _upgrade(Database db) async {
    await db.execute('ALTER TABLE perfumes ADD COLUMN quantity INTEGER NOT NULL DEFAULT 10');
    await db.execute('CREATE TABLE categories(id INTEGER PRIMARY KEY AUTOINCREMENT, key TEXT UNIQUE NOT NULL, title TEXT NOT NULL)');
    for (final e in const {'designer': 'مصمم', 'niche': 'نيش وعود', 'fresh': 'منعش ورياضي'}.entries) {
      await db.insert('categories', {'key': e.key, 'title': e.value});
    }
  }

  Future<void> _addPoints(Database db) async {
    await db.execute('ALTER TABLE orders ADD COLUMN points_earned INTEGER NOT NULL DEFAULT 0');
    await db.execute('ALTER TABLE orders ADD COLUMN points_used INTEGER NOT NULL DEFAULT 0');
  }

  Future<void> _addReviews(Database db) async {
    await db.execute('ALTER TABLE orders ADD COLUMN stars INTEGER NOT NULL DEFAULT 0');
    await db.execute("ALTER TABLE orders ADD COLUMN note TEXT NOT NULL DEFAULT ''");
  }

  /// يحفظ تقييم الزبون وملاحظته مع الطلب
  Future<void> saveReview(int orderId, int stars, String note) async {
    final db = await database;
    await db.update('orders', {'stars': stars, 'note': note}, where: 'id = ?', whereArgs: [orderId]);
  }

  /// رصيد النقاط وعدد تذاكر السحب. الطلب الملغي لا يُحسب.
  Future<({int points, int tickets})> rewardsOf(int userId, [DatabaseExecutor? txn]) async {
    final rows = await (txn ?? await database).rawQuery(
      'SELECT COALESCE(SUM(points_earned - points_used), 0) AS points, COUNT(*) AS tickets '
      'FROM orders WHERE user_id = ? AND status != ?',
      [userId, 'ملغي'],
    );
    final points = rows.first['points'] as int;
    return (points: points < 0 ? 0 : points, tickets: rows.first['tickets'] as int);
  }

  Future<List<Category>> getCategories() async =>
      (await (await database).query('categories')).map(Category.fromMap).toList();

  Future<void> savePerfume(AppUser actor, Perfume p) async {
    actor.require(Permission.manageProducts);
    final db = await database;
    if (p.id == null) {
      await db.insert('perfumes', p.toMap());
    } else {
      await db.update('perfumes', p.toMap(), where: 'id = ?', whereArgs: [p.id]);
    }
  }

  Future<List<StoreOrder>> ordersOf(int userId) async =>
      (await (await database).query('orders', where: 'user_id = ?', whereArgs: [userId], orderBy: 'id DESC'))
          .map(StoreOrder.fromMap)
          .toList();

  Future<List<Perfume>> getPerfumes({String? category}) async {
    final db = await database;
    final rows = await db.query(
      'perfumes',
      where: category == null ? 'active = 1' : 'active = 1 AND category = ?',
      whereArgs: category == null ? null : [category],
      orderBy: 'name',
    );
    return rows.map(Perfume.fromMap).toList();
  }

  Future<void> deletePerfume(AppUser actor, int id) async {
    actor.require(Permission.manageProducts);
    final db = await database;
    await db.update('perfumes', {'active': 0}, where: 'id = ?', whereArgs: [id]);
  }

  Future<AppUser?> userByEmail(String email) async {
    final db = await database;
    final rows = await db.query(
      'users',
      where: 'email = ?',
      whereArgs: [email.toLowerCase().trim()],
      limit: 1,
    );
    return rows.isEmpty ? null : AppUser.fromMap(rows.first);
  }

  Future<int> register(String name, String email, String hash) async {
    final db = await database;
    return db.insert('users', {
      'name': name,
      'email': email.toLowerCase().trim(),
      'password_hash': hash,
      'role': 'customer',
      'status': 'active',
    });
  }

  /// يحفظ الطلب ويرجع رقمه (وهو نفسه رقم تذكرة السحب)
  Future<int> placeOrder(StoreOrder order) async {
    final db = await database;
    return db.transaction((txn) async {
      final balance = (await rewardsOf(order.userId, txn)).points;
      if (order.pointsUsed > balance) throw Exception('رصيد النقاط غير كافٍ');

      for (final i in jsonDecode(order.itemsJson) as List) {
        final n = await txn.rawUpdate(
            'UPDATE perfumes SET quantity = quantity - ? WHERE id = ? AND quantity >= ?',
            [i['quantity'], i['productId'], i['quantity']]);
        if (n == 0) throw Exception('الكمية غير متوفرة: ${i['name']}');
      }
      return txn.insert('orders', {
        'user_id': order.userId,
        'customer_name': order.customerName,
        'phone': order.phone,
        'address': order.address,
        'payment_method': order.paymentMethod,
        'status': order.status,
        'created_at': order.createdAt,
        'total': order.total,
        'items_json': order.itemsJson,
        'points_earned': Rewards.earned(order.total),
        'points_used': order.pointsUsed,
      });
    });
  }

  Future<List<StoreOrder>> getOrders() async {
    final db = await database;
    final rows = await db.query('orders', orderBy: 'id DESC');
    return rows.map(StoreOrder.fromMap).toList();
  }

  Future<void> updateOrderStatus(int id, String status) async {
    final db = await database;
    await db.update('orders', {'status': status}, where: 'id = ?', whereArgs: [id]);
  }

  Future<List<AppUser>> getUsers() async {
    final db = await database;
    final rows = await db.query('users', orderBy: 'id DESC');
    return rows.map(AppUser.fromMap).toList();
  }

  Future<void> setUserStatus(int id, String status) async {
    final db = await database;
    await db.update('users', {'status': status}, where: 'id = ?', whereArgs: [id]);
  }
}

List<Perfume> _seedPerfumes() => const [
  Perfume(name: 'Dior Sauvage Elixir', description: 'Spicy Cinnamon • Lavender • Rich Woods', image: 'sauvage.jpg', category: 'designer', price: 180),
  Perfume(name: 'Valentino Born In Roma', description: 'Smoky Vetiver • Ginger • Mineral Salt', image: 'valentino.jpg', category: 'designer', price: 135),
  Perfume(name: 'JPG Le Male Elixir', description: 'Warm Vanilla • Honey • Tobacco Leaf', image: 'jpg_elixir.jpg', category: 'designer', price: 145),
  Perfume(name: 'JPG Ultra Male', description: 'Juicy Pear • Cinnamon • Black Vanilla', image: 'jpg_ultra.jpg', category: 'designer', price: 125),
  Perfume(name: 'Bleu de Chanel Parfum', description: 'Aromatic Citrus • Cedar • Sandalwood', image: 'bleu_chanel.jpg', category: 'designer', price: 175),
  Perfume(name: 'Stronger With You Intensely', description: 'Spiced Toffee • Cinnamon • Suede', image: 'swy_intensely.jpg', category: 'designer', price: 130),
  Perfume(name: 'YSL Y Eau de Parfum', description: 'Crisp Apple • Sage • Tonka Bean', image: 'ysl_y.jpg', category: 'designer', price: 140),
  Perfume(name: '1 Million Elixir', description: 'Damask Rose • Vanilla • Davana', image: 'one_million.jpg', category: 'designer', price: 135),
  Perfume(name: 'Creed Aventus', description: 'Pineapple • Smoky Birch • Oakmoss', image: 'creed_aventus.jpg', category: 'niche', price: 365),
  Perfume(name: 'Parfums de Marly Layton', description: 'Spiced Apple • Vanilla • Cardamom', image: 'pdm_layton.jpg', category: 'niche', price: 320),
  Perfume(name: 'Parfums de Marly Althaïr', description: 'Bourbon Vanilla • Cinnamon • Praline', image: 'pdm_althair.jpg', category: 'niche', price: 340),
  Perfume(name: 'Baccarat Rouge 540', description: 'Saffron • Amberwood • Fir Resin', image: 'baccarat.jpg', category: 'niche', price: 350),
  Perfume(name: 'Tom Ford Oud Wood', description: 'Rare Oud • Cardamom • Sandalwood', image: 'tomford_oud.jpg', category: 'niche', price: 295),
  Perfume(name: 'Tom Ford Tobacco Vanille', description: 'Tobacco Leaf • Creamy Vanilla • Cacao', image: 'tomford_tobacco.jpg', category: 'niche', price: 310),
  Perfume(name: 'Xerjoff XJ 1861 Naxos', description: 'Golden Honey • Tobacco • Lavender', image: 'xerjoff_naxos.jpg', category: 'niche', price: 285),
  Perfume(name: 'Initio Side Effect', description: 'Warm Rum • Vanilla • Cinnamon Bark', image: 'initio_side.jpg', category: 'niche', price: 330),
  Perfume(name: 'Acqua di Giò Profondo', description: 'Deep Marine Notes • Green Mandarin', image: 'acqua_gio.jpg', category: 'fresh', price: 130),
  Perfume(name: 'Versace Eros Flame', description: 'Blood Orange • Black Pepper • Vanilla', image: 'versace_eros.jpg', category: 'fresh', price: 115),
  Perfume(name: 'Versace Dylan Blue', description: 'Calabrian Bergamot • Ambroxan • Incense', image: 'versace_dylan.jpg', category: 'fresh', price: 105),
  Perfume(name: 'Allure Homme Sport', description: 'Crisp Orange • Sea Breeze • White Musk', image: 'allure_sport.jpg', category: 'fresh', price: 145),
  Perfume(name: 'Invictus Victory Elixir', description: 'Fresh Lemon • Incense • Tonka Bean', image: 'invictus.jpg', category: 'fresh', price: 125),
  Perfume(name: 'Dior Homme Sport', description: 'Zesty Lemon • Bergamot • Pink Pepper', image: 'dior_homme.jpg', category: 'fresh', price: 135),
  Perfume(name: 'Polo Blue Parfum', description: 'Mandarin • Upcycled Oakwood • Vetiver', image: 'polo_blue.jpg', category: 'fresh', price: 115),
  Perfume(name: 'Montblanc Explorer', description: 'Italian Bergamot • Vetiver • Patchouli', image: 'montblanc.jpg', category: 'fresh', price: 95),
];
