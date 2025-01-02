import 'package:easy_sidemenu/easy_sidemenu.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:timal/pages/calendar_main/calendar_main.dart';
import 'package:timal/pages/home/home.dart';
import 'package:timal/pages/profile/profile.dart';
import 'package:timal/pages/projects/projects.dart';
import 'package:water_drop_nav_bar/water_drop_nav_bar.dart';

class MenuMobileView extends StatefulWidget {
  final void Function(String) changeLang;
  const MenuMobileView({
    super.key,
    required this.changeLang,
  });

  @override
  State<MenuMobileView> createState() => _MenuMobileViewState();
}

class _MenuMobileViewState extends State<MenuMobileView> {
  int selectedIndex = 0;
  late PageController pageController;
  PageController pageControllerSideMenu = PageController();
  SideMenuController sideMenu = SideMenuController();
  int currentStatusProject = 1;
  @override
  void initState() {
    super.initState();
    pageController = PageController(initialPage: selectedIndex);
    sideMenu.addListener((index) {
      pageControllerSideMenu.jumpToPage(index);
    });
  }

  @override
  void dispose() {
    super.dispose();
  }

  void mobileRouter(int index, {bool desk = false, int? statusProject}) {
    var screenWidth = MediaQuery.of(context).size.width;
    if (screenWidth > 600 && kIsWeb) {
      sideMenu.changePage(index);
    } else {
      if (context.mounted) {
        if (statusProject != null) {
          setState(() {
            currentStatusProject = statusProject;
            selectedIndex = index;
          });
        } else {
          setState(() {
            currentStatusProject = 1;
            selectedIndex = index;
          });
        }
      }
      pageController.animateToPage(
        selectedIndex,
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeOutQuad,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        systemNavigationBarColor: Colors.white,
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
      child: Scaffold(
        body: PageView(
          physics: const NeverScrollableScrollPhysics(),
          controller: pageController,
          children: <Widget>[
            HomePage(
              mobileRouter: mobileRouter,
              changeLang: widget.changeLang,
            ),
            ProjectsPage(
              mobileRouter: mobileRouter,
              changeLang: widget.changeLang,
              statusProject: currentStatusProject,
            ),
            CalendarMainPage(
              changeLang: widget.changeLang,
              mobileRouter: mobileRouter,
            ),
            ProfilePage(
              changeLang: widget.changeLang,
              mobileRouter: mobileRouter,
            ),
          ],
        ),
        bottomNavigationBar: WaterDropNavBar(
          backgroundColor: Colors.white,
          waterDropColor: const Color(0xFF163564),
          onItemSelected: (int index) {
            mobileRouter(index);
          },
          selectedIndex: selectedIndex,
          barItems: <BarItem>[
            BarItem(
              filledIcon: Icons.home_filled,
              outlinedIcon: Icons.home_outlined,
            ),
            BarItem(
              filledIcon: Icons.all_inbox,
              outlinedIcon: Icons.all_inbox_outlined,
            ),
            BarItem(
              filledIcon: Icons.perm_contact_calendar,
              outlinedIcon: Icons.perm_contact_calendar_outlined,
            ),
            BarItem(
              filledIcon: Icons.person,
              outlinedIcon: Icons.person_outlined,
            ),
          ],
        ),
      ),
    );
  }
}
