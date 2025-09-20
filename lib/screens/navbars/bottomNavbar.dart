
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:sales_tracker/screens/utility/Colors.dart';

// Bottom Navigation Routes
enum NavbarRoutes {
  home('home', '/', Icons.note_alt),
  profile('analysis', '/profile', Icons.analytics);

  final String name;
  final String path;
  final IconData icon;

  const NavbarRoutes(this.name, this.path, this.icon);
}

final List<String> navbarRoutesPath = NavbarRoutes.values.map((NavbarRoutes route) => route.path).toList();

// Navbar Items Builder
List<BottomNavigationBarItem> buildNavBarItems() {
  List<BottomNavigationBarItem> items = [];

  for (NavbarRoutes itemRoute in NavbarRoutes.values) {
    items.add(
      BottomNavigationBarItem(
        icon : Icon(itemRoute.icon, size: 22,),
        label : itemRoute.name.tr()
      )
    );
  }

  return items;
}

class bottomNavigationBar extends StatelessWidget {
  int currentIndex;
  void Function(int) onTap;

  bottomNavigationBar({ super.key, required this.currentIndex, required this.onTap });

  @override
  Widget build(BuildContext context) {
    return BottomNavigationBar(
      currentIndex: currentIndex,
      onTap: onTap,
      items: buildNavBarItems(),
        unselectedLabelStyle : TextStyle(
            fontSize : 13,
            fontWeight : FontWeight.w500
        ),
        selectedLabelStyle : TextStyle(
          fontSize : 13,
          fontWeight : FontWeight.w500,
        ),
      selectedItemColor: CustomColor.headingColor,
      backgroundColor: CustomColor.activeBackgroundColor
    );
  }
}
