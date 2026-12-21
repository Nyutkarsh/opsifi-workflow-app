import 'dart:io' as io;

import 'package:opsifi_flutter/model/local_db/logs/logs_db.dart';
import 'package:opsifi_flutter/utils/global.dart';
// ignore: depend_on_referenced_packages
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';

class LogsDBHelper {
  static Database? _db;

  Future<Database?> get db async {
    if (_db != null) {
      return _db;
    }
    _db = await initDatabase();
    return _db;
  }

  initDatabase() async {
    io.Directory documentDirectory = await getApplicationDocumentsDirectory();
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    var logsTableName = prefs.getString('logsTableName');
    var filename = "${DateTime.now()}logs.db";
    if (logsTableName != null) {
      filename = logsTableName;
    }
    prefs.setString('logsTableName', filename);
    String path = join(documentDirectory.path, filename);
    var db = await openDatabase(path, version: 1, onCreate: _onCreate);
    getStucher();
    return db;
  }

  _onCreate(Database db, int version) async {
    await db.execute(
        "CREATE TABLE logs(uuid PRIMARY KEY NOT NULL, product_barcode_id TEXT, store_id TEXT, event_id TEXT, product_name TEXT,user_id TEXT,username TEXT,round TEXT, sale_price INTEGER, current_count INTEGER, count INTEGER, mrp INTEGER, flag INTEGER, date_time TEXT)");
  }

  getStucher() async {
    var dbClient = await db;
    List<Map>? result = await dbClient!.rawQuery("PRAGMA table_info(logs)");
    var checlUserid = 0;
    var checkUsername = 0;
    for (int i = 0; i < result.length; i++) {
      if (result[i]["name"] == "username") {
        checkUsername = 1;
      }
      if (result[i]["name"] == "user_id") {
        checlUserid = 1;
      }
    }
    if (checlUserid == 0) {
      await dbClient.execute('ALTER TABLE logs ADD COLUMN user_id TEXT');
    }
    if (checkUsername == 0) {
      await dbClient.execute('ALTER TABLE logs ADD COLUMN username TEXT');
    }
  }

  Future<LogsDB> insert(LogsDB logsDB) async {
    var dbClient = await db;
    await dbClient!.insert('logs', logsDB.toJson());
    return logsDB;
  }

  Future<List<LogsDB>> get(int flag) async {
    var dbClient = await db;
    final List<Map<String, dynamic>> queryResult =
        await dbClient!.query('logs', where: 'flag=?', whereArgs: [flag]);
    return queryResult.map((e) => LogsDB.fromJson(e)).toList();
  }

  Future<int> update(LogsDB logsDB, String uuid) async {
    var dbClient = await db;
    return await dbClient!
        .update('logs', logsDB.toJson(), where: 'uuid=?', whereArgs: [uuid]);
  }

  Future<List<LogsDB>> getProductList(String productId, int salePrice) async {
    var dbClient = await db;
    final List<Map<String, dynamic>> queryResult = await dbClient!.query('logs',
        where: 'product_barcode_id=? and mrp=? and user_id=?',
        whereArgs: [productId, salePrice, Globals.userId]);
    return queryResult.map((e) => LogsDB.fromJson(e)).toList();
  }

  Future<List<LogsDB>> getProductListEvent(String eventId) async {
    var dbClient = await db;
    final List<Map<String, dynamic>> queryResult = await dbClient!
        .query('logs', where: 'event_id=?', whereArgs: [eventId]);
    return queryResult.map((e) => LogsDB.fromJson(e)).toList();
  }

  Future<int> delete(String uuid) async {
    var dbClient = await db;
    return await dbClient!.delete('logs', where: 'uuid=?', whereArgs: [uuid]);
  }

  getSubData(String productId, int mrp) async {
    var dbClient = await db;

    List<Map>? result = await dbClient!.rawQuery(
        'SELECT SUM(current_count) as current_count,SUM(count) as count FROM logs where product_barcode_id=? and mrp=?',
        [productId, mrp]);
    return result;
  }

  Future<List<LogsDB>> getByUuid(String uuid) async {
    var dbClient = await db;
    final List<Map<String, dynamic>> queryResult =
        await dbClient!.query('logs', where: 'uuid=?', whereArgs: [uuid]);
    return queryResult.map((e) => LogsDB.fromJson(e)).toList();
  }
}
