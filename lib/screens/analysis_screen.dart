
import 'dart:ui';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:sales_tracker/screens/utility/Colors.dart';

class AnalysisScreen extends StatefulWidget {

  @override
  State<StatefulWidget> createState() {
    return AnalysisScreenState();
  }
}

class AnalysisScreenState extends State<AnalysisScreen> {

  AnalysisScreenState();

  PreferredSizeWidget _buildAppBar(BuildContext context) {
    return AppBar(
      backgroundColor: CustomColor.scaffoldBackgroundColor,
      leading: IconButton(onPressed: () {
        Navigator.pop(context);
      }, icon: Icon(
          LucideIcons.arrowLeft
      ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: CustomColor.scaffoldBackgroundColor,
      appBar: _buildAppBar(context),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
            Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children : [
                  Icon(LucideIcons.package),
                  const SizedBox(width: 5,),
                  Text(
                      "total_sales".tr(),
                      style: TextStyle(
                        fontSize: 23,
                        fontWeight: FontWeight.w500
                      ),
                  ),
                ]
            ),
          const SizedBox(
            height : 16,
          ),
          Wrap(
            children: [
                 Container(
                    padding: const EdgeInsets.symmetric(
                      vertical: 15,
                      horizontal: 26
                    ),
                    decoration: BoxDecoration(
                      color: CustomColor.headingColor,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Column(
                      children: [
                        Text("total_sales".tr(),
                        style: TextStyle(
                            fontSize: 18,
                          color : Colors.white
                        ),
                        ),
                        const SizedBox(height: 4),
                        Text("currency".tr(
                            namedArgs: {
                              "price" : "100"
                            }
                        ), style: TextStyle(
                          fontSize: 19
                        ),)
                      ],
                    ),
                  ),
            ],
          )

        ],
      ),
    );
  }
}