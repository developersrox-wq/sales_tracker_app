import 'dart:io';
import 'dart:convert';
import 'package:path_provider/path_provider.dart';
import 'package:sales_tracker/screens/filing/appDefault.dart';
import 'package:mongo_dart/mongo_dart.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../utility/Classes.dart';

class MongoService {
  static final MongoService _instance = MongoService._internal();
  factory MongoService() => _instance;

  Db? _db;
  bool _isConnected = false;

  get isConnected => _isConnected;
  get db => _db;

  MongoService._internal();

  Future<void> connect() async {
    if (_db == null || !_isConnected || !_db!.isConnected) {
      try {
        _db = await Db.create(Default.mongoDBUri);
        await _db!.open();
        _isConnected = true;
      } catch (e) {
        _isConnected = false;
        throw MSCError("mongodb.connection_problem");
      }
    }
  }

  Future<void> close() async {
    if (_db != null && _db!.isConnected) {
      await _db!.close();
      _isConnected = false;
    }
  }
}

Future<File> getFile(path) async {
  final dir = await getApplicationDocumentsDirectory();
  final file = File('${dir.path}/$path');

  return file;
}

Future<File> setOrRetrieveFile(path) async {
  File file = await getFile(path);

  if (!await file.exists()) {
    await file.create(recursive: true);
  }

  return file;
}

Future<void> deleteDirectory(path) async {
  final dir = await getApplicationDocumentsDirectory();
  final directory = Directory('${dir.path}/$path');

  if (!await directory.exists()) return;
  await directory.delete(recursive: true);
}

Future<String> setOrIgnoreDirectory(path) async {
  final dir = await getApplicationDocumentsDirectory();
  final directory = Directory('${dir.path}/$path');

  if (!(await directory.exists())) {
    await directory.create(recursive: true);
  }

  return directory.path;
}

Future<String> getVersion() async {
  var mongo = MongoService();
  
  await mongo.connect();
  
  Db db = mongo.db;
  
  var versionDb = db.collection('version');

  try {
    var version = await versionDb.findOne();
    return version!['version'];
  } catch (err) {
    throw MSCError('mongodb.version_fetch_error');
  }
}

Future<dynamic> getProductsInfo() async {
  var mongo = MongoService();

  await mongo.connect();
  
  Db db = mongo.db;

  var mainDb = db.collection('category');

  try {
    var dbItems = await mainDb.find().toList();
    return dbItems;
  } catch (err) {
    throw MSCError("mongodb.cant_fetch");
  }
}

class EasyBase {
  static EasyBase? _easyBase;
  static SharedPreferences? _shared;

  EasyBase._internal();

  factory EasyBase() {
    _easyBase ??= EasyBase._internal();
    return _easyBase!;
  }

  Future<void> init() async {
    _shared = await SharedPreferences.getInstance();
  }

  static Future<void> saveToken(String k, String token) async {
    await _shared!.setString(k, token);
  }

  static Future<String?> getToken(k) async {
    return _shared!.getString(k);
  }

  static Future<void> clearToken(k) async {
    await  _shared!.remove(k);
  }
}

Future<String> getLanguageCode() async {
  String? token = await EasyBase.getToken("languageCode");
  if (token != null) return token;
  await EasyBase.saveToken('languageCode', Default.languageChoice);
  return Default.languageChoice;
}

Future<void> fetchAndSaveTranslations() async {
  var mongo = MongoService();

  await mongo.connect();

  Db db = mongo.db;

  var mainDb = db.collection('translations');
  var dataList = await mainDb.find().toList();

  for (var data in dataList) {
    String translationCode = data['_id'];
    String jsonData = json.encode(data['data']);
    File file = await setOrRetrieveFile('${Default.languageFolderDestination}/$translationCode.json');

    await file.writeAsString(jsonData);
  }
}
