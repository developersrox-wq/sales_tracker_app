
import 'package:flutter/material.dart';
import 'package:sales_tracker/screens/intro.dart';
import 'package:sales_tracker/screens/settings.dart';
import 'package:sales_tracker/screens/utility/Colors.dart';
import 'package:sales_tracker/screens/home.dart';
import 'package:sales_tracker/screens/profile.dart';
import 'package:sales_tracker/screens/navbars/bottomNavbar.dart';
import 'package:sales_tracker/screens/navbars/topNavbar.dart';
import 'package:sales_tracker/providers/providers.dart';
import 'package:provider/provider.dart';

class MyRouter extends StatefulWidget {
  const MyRouter({super.key});

  @override
  State<MyRouter> createState() => _MyRouterState();
}
class _MyRouterState extends State<MyRouter> {
  List<int> indexes = [0];
  int _currentIndex = 0;
  late PageController _pageController;

  final _screens = const [
    HomeScreen(key: PageStorageKey("home"),),
    ProfileScreen(key: PageStorageKey("profile"),),
  ];

  void _onTabTapped(int index) {
    if (index == _currentIndex) return;

    setState(() {
      if (indexes.contains(index)) {
        indexes.remove(index);
      }

      indexes.add(index);
      _currentIndex = index;
      _pageController.animateToPage(
          _currentIndex,
          duration: Duration(milliseconds: 300),
          curve: Curves.easeInOutSine
      );
    });
  }

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: _currentIndex);
  }

  @override
  Widget build(BuildContext context) {
    final localeProvider = Provider.of<LocaleProvider>(context);
    if (localeProvider.isLoading) return IntroWidget();

    _pageController = PageController(initialPage: _currentIndex);

    return Scaffold(
      backgroundColor: CustomColor.scaffoldBackgroundColor,
      appBar: topNavigationBar(context),
      body: PopScope(
          canPop: indexes.length == 1 && indexes.last == 0 ? true : false,
          onPopInvokedWithResult: (var didPop, dynamic) {
            setState(() {
              if (indexes.length == 1 && indexes.last != 0) {
                indexes.removeLast();
                indexes.add(0);
              } else {
                indexes.removeLast();
              }

              _currentIndex = indexes.last;
              _pageController.animateToPage(
                  _currentIndex,
                  duration: Duration(milliseconds: 300),
                  curve: Curves.easeInOutSine
              );
            });
          },
          child: SafeArea(
              child : PageView(
                children: _screens,
    controller: _pageController,
    scrollBehavior: NoStretchScrollBehavior(),
    onPageChanged: _onTabTapped))),
      bottomNavigationBar : bottomNavigationBar(
        currentIndex : _currentIndex,
        onTap : _onTabTapped,
      )
    );
  }
}