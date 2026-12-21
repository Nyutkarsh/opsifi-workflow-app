import 'package:opsifi_flutter/model/local_db/product/product_db.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';
// ignore: depend_on_referenced_packages
import 'package:path/path.dart';
import 'dart:io' as io;

class ProductDBHelper {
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
    String path = join(documentDirectory.path, 'product.db');
    var db = await openDatabase(path, version: 1, onCreate: _onCreate);
    return db;
  }

  _onCreate(Database db, int version) async {
    await db.execute(
        "CREATE TABLE product (product_id TEXT, event_id TEXT, user_id TEXT, product_name TEXT, sale_price INTEGER, count INTEGER, mrp INTEGER, date TEXT, PRIMARY KEY(product_id, sale_price))");
  }

  Future<ProductDB> insert(ProductDB productDb) async {
    var dbClient = await db;
    await dbClient!.insert('product', productDb.toJson());
    return productDb;
  }

  Future<List<ProductDB>> get() async {
    var dbClient = await db;
    final List<Map<String, dynamic>> queryResult = await dbClient!.query('product');
    return queryResult.map((e) => ProductDB.fromJson(e)).toList();
  }

  Future<List<ProductDB>> getProductList(String productId, int salePrice) async {
    var dbClient = await db;
    final List<Map<String, dynamic>> queryResult =
        await dbClient!.query('product', where: 'product_id=? and mrp=?', whereArgs: [productId,salePrice]);
    return queryResult.map((e) => ProductDB.fromJson(e)).toList();
  }

  Future<int> update(ProductDB productDB, String productId, int salePrice) async {
    var dbClient = await db;
    return await dbClient!.update('product', productDB.toJson(), where: 'product_id=? and sale_price=?', whereArgs: [productId, salePrice]);
  }

  Future<int> delete(String productId, int salePrice) async {
    var dbClient = await db;
    return await dbClient!.delete('product', where: 'product_id=? and sale_price=?', whereArgs: [productId, salePrice]);
  }
}
