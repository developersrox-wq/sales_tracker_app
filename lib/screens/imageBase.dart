
import 'dart:io';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:isar/isar.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sales_tracker/db/models/schemas.dart';
import 'package:sales_tracker/screens/filing/appDefault.dart';
import 'package:sales_tracker/screens/filing/editFile.dart';
import 'package:sales_tracker/screens/utility/Classes.dart';
import 'package:shimmer/shimmer.dart';
import 'package:sales_tracker/screens/utility/Colors.dart';
import 'package:http/http.dart' as http;

class ImageBase extends StatefulWidget {
  final dynamic selected;

  const ImageBase(this.selected, {super.key});

  @override
  State<ImageBase> createState() {
    return ImageBaseState();
  }
}


Widget containerWidget(Widget child) {
  return Container(
      width: 94,
      height : 75,
      child : ClipRRect(
          borderRadius: BorderRadius.circular(5),
          child : child,
      
  ));
}

Widget showImage(File file) {
  return containerWidget(Image.file(file));
}


Future<File> getSavedImage(String imageName) async {
  final filePath = "${Default.imagesFolder}/${imageName}";
  final file = await getFile(filePath);

  return file;
}

Future<File> downloadAndSaveImage(String imageUrl, String fileName) async {
  final filePath = "${Default.imagesFolder}/${fileName}";

  try {
  final file = await getFile(filePath);

  final response = await http.get(Uri.parse(getImageFormatedLink(imageUrl)));

  if (response.statusCode >= 200 && response.statusCode <= 400) {
    await file.create(recursive: true);
    await file.writeAsBytes(response.bodyBytes);

    return file;
  } else {
    throw Exception();
  }} catch (err) {
    throw MSCError("failed_to_download_image".tr(namedArgs: {
      "imageName" : imageUrl
    }));
  }
}

String getImageFormatedLink(String name) {
  return '${Default.rawImageDestination}/${name}.webp';
}

class ImageBaseState extends State<ImageBase> {
  bool imageLoaded = false;
  File? img;
  bool hasError = false;

  @override
  void initState() {
    super.initState();
    _initApp();
  }

  _initApp() async {
    setState(() {
      hasError = false;
      imageLoaded = false;
    });

    var imgSrc = widget.selected?.image;

    if (imgSrc is! IsarLink<ProductImage>) {
      return setState(() {
        hasError = true;
      });
    }

    var value = imgSrc.value;

    if (value != null) {
      try {
        img = await getSavedImage(value.imageName!);

        setState(() {
          hasError = false;
          imageLoaded = true;
        });
      } catch (err) {
        setState(() {
          imageLoaded = false;
          hasError = true;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      transitionBuilder: (child, Animation<double> animation) {
        return FadeTransition(opacity: animation, child: child);
      },
      key: ValueKey(widget.key),
      duration: Duration(milliseconds: 200),
      child : (!imageLoaded || img == null) ? (
          hasError ? containerWidget(IconButton(onPressed: _initApp, icon: Icon(Icons.refresh_outlined))) : containerWidget(SizedBox())
      ) : showImage(img!)
    );
  }
}