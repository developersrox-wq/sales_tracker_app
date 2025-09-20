

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:isar/isar.dart';
import 'package:nepali_utils/nepali_utils.dart';
import 'package:sales_tracker/db/models/schemas.dart';
import 'package:sales_tracker/screens/filing/appDefault.dart';
import 'package:sales_tracker/router.dart';
import 'package:sales_tracker/screens/error.dart';
import 'package:sales_tracker/screens/filing/editFile.dart';
import 'package:sales_tracker/screens/imageBase.dart';
import 'package:sales_tracker/screens/intro.dart';
import 'package:provider/provider.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:sales_tracker/providers/providers.dart';
import 'package:sales_tracker/screens/utility/Classes.dart';
import 'package:sales_tracker/screens/utility/Colors.dart';

enum InitPhase {
  none,
  deletingOldData,
  downloadingProductData,
  fetchingTranslations,
  downloadingImages,
  done
}

class ImageLox {
  String? imageUrl;
  String? imageName;

  ImageLox({  this.imageUrl,  this.imageName });
}

class MyApp extends StatelessWidget {
  const MyApp({ super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
        debugShowCheckedModeBanner: false,
        debugShowMaterialGrid: false,
        title: 'My Sales App',
        locale: context.locale,
        localizationsDelegates: context.localizationDelegates,
        supportedLocales: context.supportedLocales,
        home: MyRouter(),
        theme: ThemeData(
            splashColor: Colors.transparent,
            highlightColor: Colors.transparent,
            hoverColor: Colors.transparent,
            focusColor: Colors.transparent,
            fontFamily: 'Poppins'
        )
    );
  }
}


double _parseDouble(dynamic value) {
  if (value == null) return 0;
  if (value is int) return value.toDouble();
  if (value is double) return value;
  if (value is String) return double.tryParse(value) ?? 0;
  return 0;
}

Future<void> writeCategory(cat, Isar isar, List<ImageLox> imageUrls) async {

  final kCat = Category(
      id: cat['_id'],
      name: cat['name'] ?? '',
      mode: _parseDouble(cat['mode']),
    imageName : cat['imageName']
  );

  final products = cat['products'];

  await isar.categorys.put(
      kCat
  );

  if (products is List) {
    for (var product in products) {
      final subTypes = product['subTypes'];
      final image = product['image'];

      Product pro = Product(
          id: product['id'],
          name: product['name'] ?? '',
          price: _parseDouble(product['price']),
          profit: _parseDouble(product['profit']),
          selectedSubItemId: product['selID']
      );

      await isar.products.put(pro);

      if (image is Map) {
        String iN1 =  "${image['hash']}.webp";
        ProductImage img = ProductImage(downloadUrl: image['name'], imageName: iN1);
        await isar.productImages.put(img);
        pro.image.value = img;
        imageUrls.add(ImageLox(imageUrl : image['name'], imageName : iN1));
        await pro.image.save();
      }

      if (subTypes is List) {
        for (var sub in subTypes) {
          final ig = sub['image'];

          ProductSubType subT = ProductSubType(
              id: sub['id'],
              displayName: sub['displayName'] ?? '',
              price: _parseDouble(sub['price']),
              profit: _parseDouble(sub['profit'])
          );

          await isar.productSubTypes.put(subT);

          if (ig is Map) {
            String iN2 = "${ig['hash']}.webp";
            ProductImage img = ProductImage(downloadUrl: ig['name'],  imageName: iN2);

            imageUrls.add(ImageLox(imageUrl : ig['name'], imageName : iN2));

            await isar.productImages.put(img);
            subT.image.value = img;
            await subT.image.save();
          }

          pro.subTypes.add(subT);
        }
        await pro.subTypes.save();
      }

      kCat.products.add(pro);
    }
  }


  await kCat.products.save();
}

Future<List<Category>> getCategories(Isar isar) async {
  final cats = await isar.categorys.where().findAll();

  for (var cat in cats) {
    await cat.products.load();
    for (var product in cat.products) {
      if (product.hasSubTypes) {
        await product.subTypes.load();
      }
    }
  }

  return cats;
}


Future<List<Category>> loadCategoriesWithLinks(Isar isar) async {
  final cats = await isar.categorys.where().findAll();

  for (var cat in cats) {
    await cat.products.load();
    for (var product in cat.products) {
      if (product.hasSubTypes) {
        await product.subTypes.load();
      }
    }
  }

  return cats;
}


void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await EasyLocalization.ensureInitialized();

  final Isar isar = await Isar.open(
    [
      SoldItemSchema,
      ItemSchema,
      ProductImageSchema,
      ProductSchema,
      CategorySchema,
      ProductSubTypeSchema
    ],
    directory: await setOrIgnoreDirectory('isar'),
  );

  await EasyBase().init();

  final String langCode = await getLanguageCode();

  if (langCode == 'ne') NepaliUtils(Language.nepali);

  runApp(
    EasyLocalization(
      supportedLocales: const [Locale('en'), Locale('ne')],
      path: 'assets/languages',
      startLocale: Locale(langCode),
      fallbackLocale: const Locale('en'),
      child: MyAppRoot(isar: isar),
    ),
  );
}

class MyAppRoot extends StatelessWidget {
  final Isar isar;
  const MyAppRoot({super.key, required this.isar});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      locale: context.locale,
      localizationsDelegates: context.localizationDelegates,
      supportedLocales: context.supportedLocales,
      title: 'My Sales App',
      theme: ThemeData(
        splashColor: Colors.transparent,
        highlightColor: Colors.transparent,
        hoverColor: Colors.transparent,
        focusColor: Colors.transparent,
        fontFamily: 'Poppins',
      ),
      home: SalesAppInitializer(isar: isar),
    );
  }
}

class SalesAppInitializer extends StatefulWidget {
  final Isar isar;
  const SalesAppInitializer({super.key, required this.isar});

  @override
  State<SalesAppInitializer> createState() => _SalesAppInitializerState();
}

class _SalesAppInitializerState extends State<SalesAppInitializer> {
  bool _isLoading = true;
  bool _hasError = false;
  String? _errorMessage;
  String? _loadingMessage;
  List<Category> _categories = [];
  double _progress = 0;
  final double _maxProgress = 4;
  InitPhase _phase = InitPhase.none;
  int _currentImageIndex = 0;
  final List<ImageLox> _imageUrls = [];
  String? version;
  String? serverVersion;
  bool initilizing = false;

  @override
  void initState() {
    super.initState();

    _initializeApp();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _asyncCheckUserVersion();
    });
  }

  Future<void> _initializeCategories() async {
    _categories = await getCategories(widget.isar);

    await DynamicTranslationManager.setTranslations(context.locale);

    setState(() {
      initilizing = false;
      _hasError = false;
      _isLoading = false;
    });
  }

  Future<void> _initializeApp({ bool forced = false }) async {
    if (initilizing) return;
    try {
      initilizing = true;

      if (_phase.index <= InitPhase.none.index) {
        version = await EasyBase.getToken('version');

        if (version != null && !forced) return _initializeCategories();
      }

      setState(() {
        _isLoading = true;
        _hasError = false;
      });

      if (serverVersion == version) return _initializeCategories();

      if (_phase.index <= InitPhase.deletingOldData.index) {
        await _deleteOldData();
      }

      if (_phase.index <= InitPhase.downloadingProductData.index) {
        await _downloadAndWriteData();
      }

      if (_phase.index <= InitPhase.fetchingTranslations.index) {
        await _fetchTranslations();
      }

      if (_phase.index <= InitPhase.downloadingImages.index) {
        await _downloadImages();
      }

      await _initializeCategories();
    } catch (e) {
      setState(() {
        _hasError = true;
        _isLoading = false;
        initilizing = false;
        _errorMessage = e.toString();
      });
    }
  }

  Future<void> _asyncCheckUserVersion() async {
    try {
      serverVersion = await getVersion();
      if (version != serverVersion) {
        TextStyle sameStyle = TextStyle(
          color : Colors.white,
          fontSize: 14
        );
        var buttonStyle = ButtonStyle(
            side : WidgetStateProperty.all(BorderSide(
                color : Colors.black45,
                width: 0.1
            )),

               backgroundColor: WidgetStateProperty.resolveWith<Color>((Set<WidgetState> states) {
                 if (states.contains(WidgetState.pressed)) {
                   return CustomColor.headingColor;
                 } return CustomColor.activeButtonBackground.withAlpha(200);
              })
        );
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            backgroundColor: Colors.white,
            title: Row(
              children : [
                Icon(Icons.info, color: CustomColor.headingColor,),
                const SizedBox(width: 5),
                Text('info'.tr(), style: TextStyle(
                  fontSize: 18,
                  color : CustomColor.headingColor
                )),
              ]),
            content: Text('new_update'.tr(), style: TextStyle(
              color: CustomColor.textColor
            ),),
            actions: [
              ElevatedButton(
                  style: buttonStyle,
                  onPressed: () => Navigator.pop(context), child: Text('later'.tr(), style: sameStyle,)),
              ElevatedButton(
                  style: buttonStyle,
                  onPressed: () {
                _initializeApp(forced: true);
                Navigator.pop(context);
              }, child: Text('update'.tr(), style: sameStyle,)),
            ],
          )
        );
      }
    } catch (err) {}
  }

  Future<void> _deleteOldData() async {
    setState(() {
      _loadingMessage = "delete_old_data".tr();
      _phase = InitPhase.deletingOldData;
    });

    // await deleteDirectory(Default.imagesFolder);

    await widget.isar.writeTxn(() async {
      await widget.isar.products.clear();
      await widget.isar.productSubTypes.clear();
      await widget.isar.productImages.clear();
      await widget.isar.categorys.clear();
    });

    setState(() {
      _progress++;
    });
  }

  Future<void> _downloadAndWriteData() async {
    setState(() {
      _loadingMessage = "download_product_data".tr();
      _phase = InitPhase.downloadingProductData;
    });

    List<Map<String, dynamic>> cats = await getProductsInfo();
    _imageUrls.clear();

    setState(() {
      _loadingMessage = 'write_to_database'.tr();
    });

    await widget.isar.writeTxn(() async {
      for (var cat in cats) {
        await writeCategory(cat, widget.isar, _imageUrls);
      }
    });

    setState(() {
      _progress++;
    });
  }

  Future<void> _fetchTranslations() async {
    setState(() {
      _loadingMessage = "fetch_translations".tr();
      _phase = InitPhase.fetchingTranslations;
    });

    await fetchAndSaveTranslations();

    setState(() {
      _progress++;
    });
  }

  Future<bool> hasExistingExactImage(String imageName) async {
    File file = await getFile('${Default.imagesFolder}/${imageName}');
    if (await file.exists()) return true;
    else return false;
  }

  Future<void> _downloadImages() async {
    setState(() {
      _loadingMessage = "fetching_images".tr(namedArgs: {
        "index" : _currentImageIndex.toString(),
        "total" : _imageUrls.length.toString()
      });
      _phase = InitPhase.downloadingImages;
    });

    for (; _currentImageIndex < _imageUrls.length; _currentImageIndex++) {
      final url = _imageUrls[_currentImageIndex];
      if (url.imageUrl == null || url.imageName == null) throw MSCError("missing_image_data".tr());

      if (await hasExistingExactImage(url.imageName!)) {} else {
        await downloadAndSaveImage(url.imageUrl!, url.imageName!);
      }

      setState(() {
        _loadingMessage = "fetching_images".tr(namedArgs: {
          "index" : (_currentImageIndex + 1).toString(),
          "total" : _imageUrls.length.toString()
        });
        _progress += 1/_imageUrls.length.toDouble();
      });
    }

    setState(() {
      _loadingMessage = "all_done_opening_app".tr();
    });

    if (serverVersion != null) {
      await EasyBase.saveToken('version', serverVersion!);
    }
  }


  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        backgroundColor: Colors.white,
        body: Center(
          child: _loadingMessage != null
              ? Padding(padding: const EdgeInsets.all(25), child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              spacing: 25,
              children : [
                Image.asset('./assets/images/logo1.png', width: 200,),
                LinearProgressIndicator(
                  value : _progress / _maxProgress,
                  color: CustomColor.headingColor,
                  backgroundColor: Colors.black26,
                  minHeight: 12,
                  borderRadius: BorderRadius.circular(5),
                ),
                Text(_loadingMessage!, style: const TextStyle(
                    fontFamily: 'Poppins',
                    color: CustomColor.primaryColor,
                    fontWeight: FontWeight.w500,
                    fontSize: 15
                ), textAlign: TextAlign.center,)
              ]),
          )
              : IntroWidget(),
        ),
      );
    }

    if (_hasError) {
      return MSCErrorWidget(
        error: tr(_errorMessage ?? 'unknown_error'.tr()),
        isLoading: false,
        onRefresh: _initializeApp,
      );
    }

    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => LocaleProvider()),
        Provider.value(value: widget.isar),
        Provider.value(value: _categories),
      ],
      child: const MyRouter(),
    );
  }
}
