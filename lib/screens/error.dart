
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'package:sales_tracker/screens/filing/appDefault.dart';
import 'package:sales_tracker/screens/utility/Colors.dart';

class MSCErrorWidget extends StatelessWidget {
  final String error;
  final void Function()? onRefresh;
  final bool isLoading;

  MSCErrorWidget({ super.key, required this.error, this.onRefresh, required this.isLoading});

  @override
  Widget build(BuildContext context) {
   return MaterialApp(
     debugShowCheckedModeBanner: false,
      debugShowMaterialGrid: false,
      theme: ThemeData(fontFamily: 'Poppins'),
       home : Scaffold(
   body: Scaffold(
       backgroundColor: CustomColor.scaffoldBackgroundColor,
       body : Center(
    child : SingleChildScrollView(
      child : Container(
        padding: const EdgeInsets.all(19),
        margin: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Colors.white,
            borderRadius: BorderRadius.circular(4.0)
        ),
        child : Column(
      children: [
        Image.asset(Default.errorImageUrl),
        const SizedBox(height: 14),
        Text(
            error.tr(),
        textAlign: TextAlign.center,
        ),
        const SizedBox(height: 10),
        onRefresh != null ? ElevatedButton(
            onPressed: onRefresh,
            style: ElevatedButton.styleFrom(
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(4)
              ),
              padding: EdgeInsets.symmetric(horizontal: 11),
              foregroundColor: CustomColor.activeTextColor,
              backgroundColor: CustomColor.activeButtonBackground,
            ),
            child: isLoading ?  LoadingAnimationWidget.inkDrop(
                color: CustomColor.activeTextColor,
                size: 15
            ) : Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children : [
                  const Icon(Icons.refresh),
                  const SizedBox(width: 5),
                  Text('refresh'.tr())
                ]
        )
            ) : SizedBox()
      ],
    )
   ))))));
  }
}