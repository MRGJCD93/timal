import 'package:easy_sidemenu/easy_sidemenu.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:multi_language_json/multi_language_json.dart';
import 'package:timal/pages/company_profile/company_profile.dart';
import 'package:timal/pages/home/home.dart';
import 'package:timal/pages/materials/materials.dart';
import 'package:timal/pages/menu/functions/pocketbase.dart';
import 'package:timal/pages/notifications/notifications.dart';
import 'package:timal/pages/permissions/permissions.dart';
import 'package:timal/pages/profile/profile.dart';
import 'package:timal/pages/projects/projects.dart';
import 'package:water_drop_nav_bar/water_drop_nav_bar.dart';

class MenuPage extends StatefulWidget {
  final void Function(String) changeLang;
  const MenuPage({
    super.key,
    required this.changeLang,
  });

  @override
  State<MenuPage> createState() => _MenuPageState();
}

class _MenuPageState extends State<MenuPage> {
  int selectedIndex = 0;
  late PageController pageController;
  PageController pageControllerSideMenu = PageController();
  SideMenuController sideMenu = SideMenuController();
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

  void mobileRouter(int index, {bool desk = false}) {
    if (kIsWeb) {
      sideMenu.changePage(index);
    } else {
      setState(() {
        selectedIndex = index;
      });
      pageController.animateToPage(
        selectedIndex,
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeOutQuad,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (kIsWeb) {
      return FutureBuilder<String>(
        future: getUserData(
          context,
          widget.changeLang,
        ),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          } else if (snapshot.hasData) {
            String userType = snapshot.data!;
            return MultiStreamLanguage(
              screenRoute: const ['menu_desktop'],
              builder: (c, langdata) => Scaffold(
                backgroundColor: Colors.white,
                body: Container(
                  padding: const EdgeInsets.only(top: 10),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      SideMenu(
                        controller: sideMenu,
                        style: SideMenuStyle(
                          displayMode: SideMenuDisplayMode.auto,
                          showHamburger: true,
                          hoverColor: const Color.fromARGB(245, 251, 200, 139),
                          selectedHoverColor:
                              const Color.fromARGB(245, 251, 200, 139),
                          selectedColor:
                              const Color.fromARGB(245, 251, 200, 139),
                          selectedTitleTextStyle:
                              const TextStyle(color: Colors.black),
                          selectedIconColor: Colors.black,
                        ),
                        title: Column(
                          children: [
                            ConstrainedBox(
                              constraints: const BoxConstraints(
                                  maxHeight: 150, maxWidth: 150),
                              child: Image.asset('assets/images/logo.png'),
                            ),
                            const Divider(indent: 8.0, endIndent: 8.0),
                          ],
                        ),
                        footer: Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: Container(
                            width: double.infinity,
                            decoration: BoxDecoration(color: Colors.grey[50]),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                  vertical: 4, horizontal: 10),
                              child: Text(
                                '© Timal Group',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                    fontSize: 15, color: Colors.grey[800]),
                              ),
                            ),
                          ),
                        ),
                        items: [
                          SideMenuItem(
                            title: langdata.getValue(route: ['home']),
                            onTap: (index, _) {
                              sideMenu.changePage(index);
                            },
                            icon: const Icon(Icons.home),
                          ),
                          SideMenuItem(
                            title: langdata.getValue(route: ['projects']),
                            onTap: (index, _) {
                              sideMenu.changePage(index);
                            },
                            icon: const Icon(Icons.all_inbox),
                          ),
                          SideMenuItem(
                            title: langdata.getValue(route: ['notifications']),
                            onTap: (index, _) {
                              sideMenu.changePage(index);
                            },
                            icon: const Icon(Icons.notifications),
                          ),
                          SideMenuItem(
                            title: langdata.getValue(route: ['profile']),
                            onTap: (index, _) {
                              sideMenu.changePage(index);
                            },
                            icon: const Icon(Icons.person),
                          ),
                          userType == 'company'
                              ? SideMenuItem(
                                  builder: (context, displayMode) {
                                    return const Divider(
                                        endIndent: 8, indent: 8);
                                  },
                                )
                              : SideMenuItem(
                                  builder: (context, displayMode) {
                                    return Container();
                                  },
                                ),
                          userType == 'company'
                              ? SideMenuItem(
                                  title: langdata.getValue(route: ['company']),
                                  onTap: (index, _) {
                                    sideMenu.changePage(index);
                                  },
                                  icon: const Icon(Icons.business),
                                )
                              : SideMenuItem(
                                  builder: (context, displayMode) {
                                    return Container();
                                  },
                                ),
                          userType == 'company'
                              ? SideMenuItem(
                                  title:
                                      langdata.getValue(route: ['materials']),
                                  onTap: (index, _) {
                                    sideMenu.changePage(index);
                                  },
                                  icon: const Icon(Icons.backup_table),
                                )
                              : SideMenuItem(
                                  builder: (context, displayMode) {
                                    return Container();
                                  },
                                ),
                          userType == 'company'
                              ? SideMenuItem(
                                  title:
                                      langdata.getValue(route: ['permissions']),
                                  onTap: (index, _) {
                                    sideMenu.changePage(index);
                                  },
                                  icon: const Icon(Icons.assignment),
                                )
                              : SideMenuItem(
                                  builder: (context, displayMode) {
                                    return Container();
                                  },
                                ),
                          SideMenuItem(
                            builder: (context, displayMode) {
                              return const Divider(endIndent: 8, indent: 8);
                            },
                          ),
                          SideMenuItem(
                            title: langdata.getValue(route: ['logout']),
                            onTap: (index, _) {
                              closeSession(context, widget.changeLang);
                            },
                            icon: const Icon(Icons.exit_to_app),
                          ),
                        ],
                      ),
                      const VerticalDivider(width: 0),
                      Expanded(
                        child: PageView(
                          controller: pageControllerSideMenu,
                          children: [
                            HomePage(
                                mobileRouter: mobileRouter,
                                changeLang: widget.changeLang),
                            const ProjectsPage(),
                            const NotificationsPage(),
                            ProfilePage(
                              changeLang: widget.changeLang,
                            ),
                            const SizedBox.shrink(),
                            CompanyProfilePage(
                              title: langdata.getValue(route: ['company']),
                              changeLang: widget.changeLang,
                            ),
                            const MaterialsPage(),
                            const PermissionsPage(),
                            const SizedBox.shrink(),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          } else {
            return Center(child: Text('No data available'));
          }
        },
      );
    } else {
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
              const ProjectsPage(),
              const NotificationsPage(),
              ProfilePage(
                changeLang: widget.changeLang,
              ),
            ],
          ),
          bottomNavigationBar: WaterDropNavBar(
            backgroundColor: Colors.white,
            waterDropColor: const Color.fromARGB(245, 251, 200, 139),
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
                filledIcon: Icons.notifications,
                outlinedIcon: Icons.notifications_outlined,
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
}
