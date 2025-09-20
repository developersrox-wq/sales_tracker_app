
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'package:sales_tracker/screens/utility/Colors.dart';

class IntroWidget extends StatefulWidget {
  final Widget? child;

  const IntroWidget({ super.key, this.child });

  @override
  State<IntroWidget> createState() {
    return IntroWidgetState();
  }
}

class IntroWidgetState extends State<IntroWidget> {
  double begin = 1.03;
  double end = 1.1;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowMaterialGrid: false,
        debugShowCheckedModeBanner: false,
        home: Scaffold(
        backgroundColor: CustomColor.scaffoldBackgroundColor,
        body : Center(
      child : TweenAnimationBuilder<double>(
        tween: Tween(begin: begin, end: end),
        duration: Duration(milliseconds: 1500),
        curve: Curves.easeInOutSine,
        builder: (context, value, child) {
          return Transform.scale(
            scale: value,
            child: child,
          );
        },
        onEnd: () {
          setState(() {
            begin += end;
            end = begin - end;
            begin -= end;
          });
        },
        child: widget.child ?? Image.asset('assets/images/logo1.png', width: 200, height: 150),
      )
    )));
  }
}
