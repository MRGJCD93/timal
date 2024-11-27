import 'package:easy_sidemenu/easy_sidemenu.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:multi_language_json/multi_language_json.dart';
import 'package:timal/pages/booking_job/booking_job.dart';
import 'package:timal/pages/budget/budget.dart';
import 'package:timal/pages/calendar/calendar.dart';
import 'package:timal/pages/calendar_main/calendar_main.dart';
import 'package:timal/pages/chat/chat.dart';
import 'package:timal/pages/company_profile/company_profile.dart';
import 'package:timal/pages/company_workers/company_workers.dart';
import 'package:timal/pages/documents/documents.dart';
import 'package:timal/pages/home/home.dart';
import 'package:timal/pages/info_job/info_job.dart';
import 'package:timal/pages/info_job/info_job_main.dart';
import 'package:timal/pages/legal/legal.dart';
import 'package:timal/pages/materials/materials.dart';
import 'package:timal/pages/menu/functions/pocketbase.dart';
import 'package:timal/pages/notifications/notifications.dart';
import 'package:timal/pages/permissions/permissions.dart';
import 'package:timal/pages/profile/profile.dart';
import 'package:timal/pages/project_options/project_options.dart';
import 'package:timal/pages/projects/projects.dart';
import 'package:timal/pages/services/services.dart';
import 'package:timal/pages/worker_permissions/worket_permissions.dart';
import 'package:timal/pages/workers/workers.dart';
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
    var screenWidth = MediaQuery.of(context).size.width;
    if (screenWidth > 600 && kIsWeb) {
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
                          hoverColor: const Color.fromARGB(255, 87, 134, 205),
                          selectedHoverColor: const Color(0xFF163564),
                          selectedColor: const Color(0xFF163564),
                          selectedTitleTextStyle: const TextStyle(
                            color: Colors.white,
                          ),
                          selectedIconColor: Colors.white,
                        ),
                        title: Column(
                          children: [
                            ConstrainedBox(
                              constraints: const BoxConstraints(
                                  maxHeight: 150, maxWidth: 150),
                              child: Image.asset('assets/images/timal.png'),
                            ),
                            const SizedBox(
                              height: 20,
                            ),
                            const Divider(indent: 8.0, endIndent: 8.0),
                          ],
                        ),
                        /* footer: Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: Container(
                            width: double.infinity,
                            decoration: BoxDecoration(color: Colors.grey[50]),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                  vertical: 4, horizontal: 10),
                              child: Text(
                                '© Timal Jobs',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                    fontSize: 15, color: Colors.grey[800]),
                              ),
                            ),
                          ),
                        ), */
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
                            title: langdata.getValue(route: ['calendar']),
                            onTap: (index, _) {
                              sideMenu.changePage(index);
                            },
                            icon: const Icon(Icons.perm_contact_calendar),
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
                                  title: langdata.getValue(route: ['services']),
                                  onTap: (index, _) {
                                    sideMenu.changePage(index);
                                  },
                                  icon: const Icon(
                                      Icons.design_services_outlined),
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
                          userType == 'company'
                              ? SideMenuItem(
                                  title: langdata.getValue(route: ['workers']),
                                  onTap: (index, _) {
                                    sideMenu.changePage(index);
                                  },
                                  icon: const Icon(Icons.person_outline),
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
                            onTap: (index, _) {
                              closeSession(context, widget.changeLang);
                            },
                            builder: (context, displayMode) {
                              return Container(
                                margin: const EdgeInsets.only(
                                  left: 6,
                                ),
                                child: ListTile(
                                  title: Text(
                                    langdata.getValue(route: ['logout']),
                                    style: const TextStyle(
                                      color: Colors.black54,
                                      fontSize: 17,
                                    ),
                                  ),
                                  leading: const Icon(
                                    Icons.exit_to_app,
                                    color: Colors.black54,
                                  ),
                                  onTap: () {
                                    closeSession(context, widget.changeLang);
                                  },
                                ),
                              );
                            },
                          ),
                          /* SideMenuItem(
                            title: langdata.getValue(route: ['logout']),
                            onTap: (index, _) {
                              closeSession(context, widget.changeLang);
                            },
                            icon: const Icon(Icons.exit_to_app),
                          ), */
                        ],
                      ),
                      const VerticalDivider(width: 0),
                      Expanded(
                        child: PageView(
                          controller: pageControllerSideMenu,
                          physics: const NeverScrollableScrollPhysics(),
                          children: [
                            HomePage(
                                mobileRouter: mobileRouter,
                                changeLang: widget.changeLang),
                            ProjectsPage(
                              mobileRouter: mobileRouter,
                              changeLang: widget.changeLang,
                              statusProject: currentStatusProject,
                            ),
                            CalendarMainPage(
                              changeLang: widget.changeLang,
                              mobileRouter: mobileRouter,
                            ),
                            NotificationsPage(
                              changeLang: widget.changeLang,
                              mobileRouter: mobileRouter,
                            ),
                            ProfilePage(
                              changeLang: widget.changeLang,
                              mobileRouter: mobileRouter,
                            ),
                            const SizedBox.shrink(),
                            CompanyProfilePage(
                              title: langdata.getValue(route: ['company']),
                              changeLang: widget.changeLang,
                              mobileRouter: mobileRouter,
                            ),
                            MaterialsPage(
                              changeLang: widget.changeLang,
                            ),
                            ServicesPage(
                              changeLang: widget.changeLang,
                            ),
                            PermissionsPage(
                              changeLang: widget.changeLang,
                            ),
                            CompanyWorkersPage(
                              changeLang: widget.changeLang,
                              mobileRouter: mobileRouter,
                            ),
                            const SizedBox.shrink(),
                            ProjectOptionsPage(
                              changeLang: widget.changeLang,
                              mobileRouter: mobileRouter,
                            ),
                            WorkersPage(
                              changeLang: widget.changeLang,
                              mobileRouter: mobileRouter,
                            ),
                            BookingJobPage(
                              changeLang: widget.changeLang,
                              mobileRouter: mobileRouter,
                            ),
                            BudgetPage(
                              changeLang: widget.changeLang,
                              mobileRouter: mobileRouter,
                            ),
                            DocumentsPage(
                              changeLang: widget.changeLang,
                              mobileRouter: mobileRouter,
                            ),
                            ChatPage(
                              changeLang: widget.changeLang,
                              mobileRouter: mobileRouter,
                            ),
                            WorkerPermissionsPage(
                              changeLang: widget.changeLang,
                              mobileRouter: mobileRouter,
                            ),
                            CalendarPage(
                              changeLang: widget.changeLang,
                              mobileRouter: mobileRouter,
                            ),
                            LegalPage(
                              mobileRouter: mobileRouter,
                            ),
                            InfoJobPage(
                              changeLang: widget.changeLang,
                              mobileRouter: mobileRouter,
                            ),
                            InfoJobMainPage(
                              changeLang: widget.changeLang,
                              mobileRouter: mobileRouter,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          } else {
            return const Center(child: Text('No data available'));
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
}
