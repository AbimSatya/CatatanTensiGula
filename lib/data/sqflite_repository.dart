import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../domain/models.dart';
import 'repository.dart';

/// Penyimpanan lokal dengan SQLite (sqflite).
class SqfliteRepository implements CatatanRepository {
  SqfliteRepository(this._db);

  final Database _db;

  static Future<SqfliteRepository> buka({DatabaseFactory? factory, String? path}) async {
    final f = factory ?? databaseFactory;
    final lokasi = path ?? p.join(await f.getDatabasesPath(), 'catatan_tensi_gula.db');
    final db = await f.openDatabase(
      lokasi,
      options: OpenDatabaseOptions(version: 1, onCreate: (db, _) async {
        await db.execute('''
          CREATE TABLE profil (
            id INTEGER PRIMARY KEY CHECK (id = 1),
            nama TEXT NOT NULL,
            usia INTEGER,
            jenis_kelamin TEXT
          )''');
        await db.execute('''
          CREATE TABLE tekanan_darah (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            sistolik INTEGER NOT NULL,
            diastolik INTEGER NOT NULL,
            nadi INTEGER NOT NULL,
            waktu INTEGER NOT NULL
          )''');
        await db.execute('''
          CREATE TABLE gula_darah (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            nilai INTEGER NOT NULL,
            waktu INTEGER NOT NULL
          )''');
      }),
    );
    return SqfliteRepository(db);
  }

  @override
  Future<Profil?> getProfil() async {
    final rows = await _db.query('profil', where: 'id = 1');
    if (rows.isEmpty) return null;
    final r = rows.first;
    return Profil(
      nama: r['nama'] as String,
      usia: r['usia'] as int?,
      jenisKelamin: r['jenis_kelamin'] as String?,
    );
  }

  @override
  Future<void> simpanProfil(Profil profil) async {
    await _db.insert(
      'profil',
      {'id': 1, 'nama': profil.nama, 'usia': profil.usia, 'jenis_kelamin': profil.jenisKelamin},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  @override
  Future<List<TekananDarah>> getTensi() async {
    final rows = await _db.query('tekanan_darah', orderBy: 'waktu DESC');
    return [
      for (final r in rows)
        TekananDarah(
          id: r['id'] as int,
          sistolik: r['sistolik'] as int,
          diastolik: r['diastolik'] as int,
          nadi: r['nadi'] as int,
          waktu: DateTime.fromMillisecondsSinceEpoch(r['waktu'] as int),
        ),
    ];
  }

  @override
  Future<void> tambahTensi(TekananDarah t) async {
    await _db.insert('tekanan_darah', {
      'sistolik': t.sistolik,
      'diastolik': t.diastolik,
      'nadi': t.nadi,
      'waktu': t.waktu.millisecondsSinceEpoch,
    });
  }

  @override
  Future<List<GulaDarah>> getGula() async {
    final rows = await _db.query('gula_darah', orderBy: 'waktu DESC');
    return [
      for (final r in rows)
        GulaDarah(
          id: r['id'] as int,
          nilai: r['nilai'] as int,
          waktu: DateTime.fromMillisecondsSinceEpoch(r['waktu'] as int),
        ),
    ];
  }

  @override
  Future<void> tambahGula(GulaDarah g) async {
    await _db.insert('gula_darah', {'nilai': g.nilai, 'waktu': g.waktu.millisecondsSinceEpoch});
  }
}
