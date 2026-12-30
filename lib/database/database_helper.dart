
import 'package:sqflite_common/sqlite_api.dart';
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';

class DatabaseHelper {
static final DatabaseHelper instance = DatabaseHelper._init();

static Database? _database;

DatabaseHelper._init();

Future<Database> get database async {
if (_database != null) {
return _database!;
}

_database = await databaseFactoryFfiWeb.openDatabase(
'lifelink.db',
options: OpenDatabaseOptions(
version: 2,
onCreate: (db, version) async {
await db.execute('''
            CREATE TABLE users (
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              name TEXT NOT NULL,
              email TEXT NOT NULL UNIQUE,
              phone TEXT NOT NULL,
              password TEXT NOT NULL DEFAULT '',
              blood_group TEXT NOT NULL
            )
          ''');
},
),
);

return _database!;
}

// SAVE OR UPDATE DONOR
Future<void> saveOrUpdateDonor({
required String name,
required String email,
required String phone,
required String bloodGroup,
}) async {
final db = await database;

await db.insert(
'users',
{
'name': name.trim(),
'email': email.trim().toLowerCase(),
'phone': phone.trim(),
'password': '',
'blood_group': bloodGroup.trim().toUpperCase(),
},
conflictAlgorithm: ConflictAlgorithm.replace,
);
}

// SEARCH DONORS
Future<List<Map<String, dynamic>>> searchDonors(
String bloodGroup,
) async {
final db = await database;

return await db.query(
'users',
where: 'blood_group = ?',
whereArgs: [bloodGroup.trim().toUpperCase()],
);
}

// GET ALL DONORS
Future<List<Map<String, dynamic>>> getAllDonors() async {
final db = await database;
return await db.query('users');
}

// GET DONOR BY EMAIL
Future<Map<String, dynamic>?> getDonorByEmail(String email) async {
final db = await database;

final result = await db.query(
'users',
where: 'email = ?',
whereArgs: [email.trim().toLowerCase()],
);

if (result.isNotEmpty) {
return result.first;
}

return null;
}
}
