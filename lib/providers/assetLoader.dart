
import 'dart:convert';
import 'dart:io';
import 'dart:ui';
import 'package:easy_localization/easy_localization.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sales_tracker/screens/utility/Classes.dart';

class InternalAssetLoader extends AssetLoader {
  @override
  Future<Map<String, dynamic>> load(String path, Locale locale) async {
    final fileName = '$path/${locale.languageCode}.json';

    final dir = await getApplicationDocumentsDirectory();
    final file = File('${dir.path}/$fileName');

    if (await file.exists()) {
      final contents = await file.readAsString();
      return json.decode(contents);
    } else {
      throw MSCError('cant.find');
    }
  }
}