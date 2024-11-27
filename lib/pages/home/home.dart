// ignore_for_file: use_build_context_synchronously

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:multi_language_json/multi_language_json.dart';
import 'package:timal/pages/home/components/databox.dart';
import 'package:timal/pages/home/components/project.dart';
import 'package:timal/pages/home/functions/pocketbase.dart';
import 'package:timal/pages/home/functions/utils.dart';
import 'package:timal/pages/notifications/notifications.dart';
import 'package:timal/pages/projects/functions/pocketbase.dart';

class HomePage extends StatefulWidget {
  final void Function(int, {int? statusProject}) mobileRouter;
  final void Function(String) changeLang;
  const HomePage({
    super.key,
    required this.mobileRouter,
    required this.changeLang,
  });

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  String name = '';
  List<dynamic> projectsArray = [];
  String userType = '';
  String totals = '0';
  String pending = '0';
  String completed = '0';
  String active = '0';
  bool loading = true;

  @override
  void initState() {
    super.initState();
    loadInt();
  }

  @override
  void dispose() {
    super.dispose();
  }

  Future<void> loadInt() async {
    if (context.mounted) {
      setState(() {
        loading = true;
      });
    }
    Map<String, dynamic> user = await getUserData(context, widget.changeLang);
    if (user['type'] == 'company') {
      final projects = await getLastProjects(
        context,
        widget.changeLang,
      );
      if (context.mounted) {
        setState(() {
          projectsArray = projects['data'] as List<dynamic>;
          userType = projects['description'] as String;
          name = projects['name'] as String;
          totals = projects['totals'] as String;
          pending = projects['pending'] as String;
          completed = projects['completed'] as String;
          active = projects['active'] as String;
          loading = false;
        });
      }
    } else {
      final projects = await getLastProjectsByWorker(
        context,
        widget.changeLang,
      );
      if (context.mounted) {
        setState(() {
          projectsArray = projects['data'] as List<dynamic>;
          userType = projects['description'] as String;
          name = projects['name'] as String;
          totals = projects['totals'] as String;
          pending = projects['pending'] as String;
          completed = projects['completed'] as String;
          active = projects['active'] as String;
          loading = false;
        });
      }
    }
  }

  void gotoProjects(int statusProject) {
    widget.mobileRouter(1, statusProject: statusProject);
  }

  void gotoNotifications() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => NotificationsPage(
          changeLang: widget.changeLang,
          mobileRouter: widget.mobileRouter,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    var screenWidth = MediaQuery.of(context).size.width;
    if (screenWidth > 600 && kIsWeb) {
      return MultiStreamLanguage(
        screenRoute: const ['home'],
        builder: (c, langdata) => Scaffold(
          body: SafeArea(
            child: loading
                ? const Center(
                    child: CircularProgressIndicator(
                      color: Color(0xFF163564),
                    ),
                  )
                : Container(
                    margin: const EdgeInsets.symmetric(
                      horizontal: 40,
                    ),
                    child: SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            margin: const EdgeInsets.only(
                              top: 10,
                            ),
                            child: Text(
                              name,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Colors.black,
                                fontSize: 20,
                              ),
                            ),
                          ),
                          Container(
                            margin: const EdgeInsets.only(
                              bottom: 10,
                              top: 4,
                            ),
                            child: Text(
                              langdata.getValue(route: ['welcome']),
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Colors.grey,
                                fontSize: 16,
                              ),
                            ),
                          ),
                          Container(
                            margin: const EdgeInsets.symmetric(
                              vertical: 20,
                            ),
                            child: Column(
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceEvenly,
                                  children: [
                                    InkWell(
                                      onTap: () => gotoProjects(1),
                                      child: DataBoxComponent(
                                        title: totals,
                                        subtitle: langdata
                                            .getValue(route: ['total_earning']),
                                        icondata: Icons.done_all_outlined,
                                      ),
                                    ),
                                    InkWell(
                                      onTap: () => gotoProjects(2),
                                      child: DataBoxComponent(
                                        title: pending,
                                        subtitle: langdata.getValue(
                                            route: ['total_services']),
                                        icondata: Icons
                                            .miscellaneous_services_outlined,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(
                                  height: 12,
                                ),
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceEvenly,
                                  children: [
                                    InkWell(
                                      onTap: () => gotoProjects(3),
                                      child: DataBoxComponent(
                                        title: completed,
                                        subtitle: langdata
                                            .getValue(route: ['end_services']),
                                        icondata: Icons.last_page_outlined,
                                      ),
                                    ),
                                    InkWell(
                                      onTap: () => gotoProjects(1),
                                      child: DataBoxComponent(
                                        title: active,
                                        subtitle: langdata
                                            .getValue(route: ['my_services']),
                                        icondata: Icons.person_pin_outlined,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          Container(
                            margin: const EdgeInsets.only(
                              top: 20,
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  langdata.getValue(route: ['last_projects']),
                                  style: const TextStyle(
                                    color: Colors.black87,
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                GestureDetector(
                                  onTap: () {
                                    widget.mobileRouter(1);
                                  },
                                  child: Text(
                                    langdata.getValue(route: ['view_all']),
                                    style: const TextStyle(
                                      color: Color(0xFF163564),
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            margin: const EdgeInsets.symmetric(
                              vertical: 10,
                            ),
                            child: Column(
                              children: projectsArray.map((projectElement) {
                                final project = projectElement.toJson();
                                return Container(
                                  margin: const EdgeInsets.symmetric(
                                    vertical: 2,
                                  ),
                                  child: ProjectComponent(
                                    img: project['img'] == ''
                                        ? project['img']
                                        : userType == 'company'
                                            ? 'https://api.timaljob.com/api/files/${project['collectionId']}/${project['id']}/${project['img']}'
                                            : 'https://api.timaljob.com/api/files/${project['expand']['project']['collectionId']}/${project['expand']['project']['id']}/${project['expand']['project']['img']}',
                                    title: userType == 'company'
                                        ? capitalizeFirstLetter(project['name'])
                                        : capitalizeFirstLetter(
                                            project['expand']['project']
                                                ['name']),
                                    subtitle: userType == 'company'
                                        ? 'Client: ${project['client']}'
                                        : 'Client: ${project['expand']['project']['client']}',
                                    id: userType == 'company'
                                        ? project['id']
                                        : project['expand']['project']['id'],
                                    changeLang: widget.changeLang,
                                    mobileRouter: widget.mobileRouter,
                                    companyId: userType == 'company'
                                        ? project['company']
                                        : project['expand']['project']
                                            ['company'],
                                  ),
                                );
                              }).toList(),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
          ),
        ),
      );
    } else {
      return MultiStreamLanguage(
        screenRoute: const ['home'],
        builder: (c, langdata) => Scaffold(
          body: SafeArea(
            child: loading
                ? const Center(
                    child: CircularProgressIndicator(
                      color: Color(0xFF163564),
                    ),
                  )
                : Container(
                    margin: const EdgeInsets.symmetric(
                      horizontal: 16,
                    ),
                    child: SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    margin: const EdgeInsets.only(
                                      top: 10,
                                    ),
                                    child: Text(
                                      name,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        color: Colors.black,
                                        fontSize: 20,
                                      ),
                                    ),
                                  ),
                                  Container(
                                    margin: const EdgeInsets.only(
                                      bottom: 10,
                                      top: 4,
                                    ),
                                    child: Text(
                                      langdata.getValue(route: ['welcome']),
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        color: Colors.grey,
                                        fontSize: 16,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              Container(
                                margin: const EdgeInsets.only(
                                  right: 10,
                                ),
                                child: InkWell(
                                  onTap: () => gotoNotifications(),
                                  child: Stack(
                                    children: [
                                      const Icon(
                                        Icons.notifications,
                                        color: Color(0xFF163564),
                                        size: 28,
                                      ),
                                      Positioned(
                                        right: 0,
                                        child: Container(
                                          padding: const EdgeInsets.all(1),
                                          decoration: BoxDecoration(
                                            color: Colors.red,
                                            borderRadius:
                                                BorderRadius.circular(6),
                                          ),
                                          constraints: const BoxConstraints(
                                            minWidth: 12,
                                            minHeight: 12,
                                          ),
                                          child: const Text(
                                            '..',
                                            style: TextStyle(
                                              color: Colors.red,
                                              fontSize: 8,
                                            ),
                                            textAlign: TextAlign.center,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              )
                            ],
                          ),
                          Container(
                            margin: const EdgeInsets.symmetric(
                              vertical: 20,
                            ),
                            child: Column(
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceEvenly,
                                  children: [
                                    InkWell(
                                      onTap: () => gotoProjects(1),
                                      child: DataBoxComponent(
                                        title: totals,
                                        subtitle: langdata
                                            .getValue(route: ['total_earning']),
                                        icondata: Icons.done_all_outlined,
                                      ),
                                    ),
                                    InkWell(
                                      onTap: () => gotoProjects(2),
                                      child: DataBoxComponent(
                                        title: pending,
                                        subtitle: langdata.getValue(
                                            route: ['total_services']),
                                        icondata: Icons
                                            .miscellaneous_services_outlined,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(
                                  height: 12,
                                ),
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceEvenly,
                                  children: [
                                    InkWell(
                                      onTap: () => gotoProjects(3),
                                      child: DataBoxComponent(
                                        title: completed,
                                        subtitle: langdata
                                            .getValue(route: ['end_services']),
                                        icondata: Icons.last_page_outlined,
                                      ),
                                    ),
                                    InkWell(
                                      onTap: () => gotoProjects(1),
                                      child: DataBoxComponent(
                                        title: active,
                                        subtitle: langdata
                                            .getValue(route: ['my_services']),
                                        icondata: Icons.person_pin_outlined,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          Container(
                            margin: const EdgeInsets.only(
                              top: 20,
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  langdata.getValue(route: ['last_projects']),
                                  style: const TextStyle(
                                    color: Colors.black87,
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                GestureDetector(
                                  onTap: () {
                                    widget.mobileRouter(1);
                                  },
                                  child: Text(
                                    langdata.getValue(route: ['view_all']),
                                    style: const TextStyle(
                                      color: Color(0xFF163564),
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            margin: const EdgeInsets.symmetric(
                              vertical: 10,
                            ),
                            child: Column(
                              children: projectsArray.map((projectElement) {
                                dynamic project = projectElement.toJson();
                                return ProjectComponent(
                                  img: project['img'] == ''
                                      ? project['img']
                                      : userType == 'company'
                                          ? 'https://api.timaljob.com/api/files/${project['collectionId']}/${project['id']}/${project['img']}'
                                          : 'https://api.timaljob.com/api/files/${project['expand']['project']['collectionId']}/${project['expand']['project']['id']}/${project['expand']['project']['img']}',
                                  title: userType == 'company'
                                      ? capitalizeFirstLetter(project['name'])
                                      : capitalizeFirstLetter(
                                          project['expand']['project']['name']),
                                  subtitle: userType == 'company'
                                      ? 'Client: ${project['client']}'
                                      : 'Client: ${project['expand']['project']['client']}',
                                  id: userType == 'company'
                                      ? project['id']
                                      : project['expand']['project']['id'],
                                  changeLang: widget.changeLang,
                                  mobileRouter: widget.mobileRouter,
                                  companyId: userType == 'company'
                                      ? project['company']
                                      : project['expand']['project']['company'],
                                );
                              }).toList(),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
          ),
        ),
      );
    }
  }
}
