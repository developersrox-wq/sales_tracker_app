import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:sales_tracker/screens/filing/appDefault.dart';
import 'package:sales_tracker/screens/filing/editFile.dart';

class DynamicTranslationManager {
  static Locale? locale;
  static Map<String, dynamic> nestedTranslations = {};

  DynamicTranslationManager._internal();

  static Future<void> setTranslations(Locale kLocale) async {
    if (kLocale == locale) return;

    String langName = kLocale.languageCode.toLowerCase();
    String goPath = '${Default.languageFolderDestination}/$langName.json';
    File file = await getFile(goPath);

    if (!await file.exists()) return;

    var decodedJSON = json.decode(await file.readAsString());

    nestedTranslations = decodedJSON;
  }

  static String translate(String key) {
    final parts = key.split('.');
    dynamic current = nestedTranslations;

    for (final part in parts) {
      if (current is Map<String, dynamic> && current.containsKey(part)) {
        current = current[part];
      } else {
        return key;
      }
    }

    if (current is String) return current;
    return key;
  }
}

extension DynamicTr on String {
  String dtr() => DynamicTranslationManager.translate(this);
}

class LocaleProvider extends ChangeNotifier {
  bool _isLoading = false;
  bool get isLoading => _isLoading;

  Future<void> setLocale(BuildContext context, Locale locale) async {
    _isLoading = true;
    notifyListeners();

    await context.setLocale(locale);

    await DynamicTranslationManager.setTranslations(locale);

    await Future.delayed(
        Duration(seconds: 1)
    );

    _isLoading = false;
    notifyListeners();
  }
}

