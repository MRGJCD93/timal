// ignore_for_file: use_build_context_synchronously

import 'dart:async';

import 'package:animated_search_bar/animated_search_bar.dart';
import 'package:fast_cached_network_image/fast_cached_network_image.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:multi_language_json/multi_language_json.dart';
import 'package:refresh_loadmore/refresh_loadmore.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timal/pages/project_options/project_options.dart';
import 'package:timal/pages/projects/functions/alerts.dart';
import 'package:timal/pages/projects/functions/pocketbase.dart';
import 'package:timal/pages/projects/functions/utils.dart';

class ProjectsPage extends StatefulWidget {
  final void Function(int) mobileRouter;
  final void Function(String) changeLang;
  final int statusProject;
  const ProjectsPage({
    super.key,
    required this.mobileRouter,
    required this.changeLang,
    required this.statusProject,
  });

  @override
  State<ProjectsPage> createState() => _ProjectsPageState();
}

class _ProjectsPageState extends State<ProjectsPage> {
  bool loading = true;
  List<dynamic> projects = [];
  late TextEditingController nameController;
  late TextEditingController descriptionController;
  late TextEditingController addressController;
  late TextEditingController clientController;
  String userType = '';
  String companyId = '';
  Timer? _debounce;
  String _searchQuery = '';
  bool isSearch = false;
  bool isLast = false;
  int page = 1;
  int perPage = 25;
  int pageIndex = 1;

  @override
  void initState() {
    super.initState();
    nameController = TextEditingController();
    descriptionController = TextEditingController();
    addressController = TextEditingController();
    clientController = TextEditingController();
    loadInitProject();
  }

  @override
  void dispose() {
    _debounce?.cancel(); // Cancela el debounce al destruir el widget
    /* nameController.dispose();
    descriptionController.dispose();
    addressController.dispose();
    clientController.dispose(); */
    super.dispose();
  }

  Future<void> loadInitProject() async {
    if (!mounted) return; // Ensure the widget is still mounted before starting

    setState(() {
      loading = true;
    });

    try {
      Map<String, dynamic> user = await getUserData(context, widget.changeLang);

      if (!mounted) return; // Check if still mounted after async call

      if (user['type'] == 'company') {
        Map<String, dynamic> company =
            await getCompanyData(context, widget.changeLang);

        if (!mounted) return; // Check again after async call

        dynamic projectData = await getProjectDataByCompany(
          context,
          widget.changeLang,
          widget.statusProject,
          page,
          perPage,
        );

        if (!mounted) return; // Final check before updating the state

        setState(() {
          isLast = projectData[0].isNotEmpty
              ? perPage >= projectData[1]
                  ? true
                  : false
              : true;
          userType = user['type'];
          companyId = company['id'];
          projects = projectData[0];
          loading = false;
        });
      } else {
        Map<String, dynamic> company =
            await getUserData(context, widget.changeLang);

        if (!mounted) return;

        dynamic projectData = await getProjectDataByWorker(
          context,
          widget.changeLang,
          1,
          page,
          perPage,
        );

        if (!mounted) return;

        setState(() {
          isLast = projectData[0].isNotEmpty
              ? perPage >= projectData[1]
                  ? true
                  : false
              : true;
          userType = user['type'];
          companyId = company['company_id'];
          projects = projectData[0];
          loading = false;
        });
      }
    } catch (e) {
      // Handle any potential error
      if (mounted) {
        setState(() {
          loading = false;
        });
      }
    }
  }

  Future<void> getProjectsData(index, pageInt, perPageInt) async {
    if (context.mounted) {
      setState(() {
        loading = true;
      });
    }
    Map<String, dynamic> user = await getUserData(context, widget.changeLang);
    if (user['type'] == 'company') {
      dynamic projectData = await getProjectDataByCompany(
        context,
        widget.changeLang,
        index,
        pageInt,
        perPageInt,
      );
      if (context.mounted) {
        setState(() {
          isLast = projectData[0].isNotEmpty
              ? perPage >= projectData[1]
                  ? true
                  : false
              : true;
          projects = projectData[0];
          pageIndex = index;
          loading = false;
        });
      }
    } else {
      dynamic projectData = await getProjectDataByWorker(
        context,
        widget.changeLang,
        index,
        pageInt,
        perPageInt,
      );
      if (context.mounted) {
        setState(() {
          isLast = projectData[0].isNotEmpty
              ? perPage >= projectData[1]
                  ? true
                  : false
              : true;
          projects = projectData[0];
          pageIndex = index;
          loading = false;
        });
      }
    }
  }

  void _onSearchChanged(String query) {
    // Si el timer existe, cancélalo para evitar llamar múltiples veces
    if (_debounce?.isActive ?? false) _debounce?.cancel();

    // Inicia un nuevo timer de debounce
    _debounce = Timer(const Duration(milliseconds: 500), () async {
      // Realiza la búsqueda solo después de que el usuario haya dejado de escribir por 500ms
      if (_searchQuery != query) {
        if (context.mounted) {
          setState(() {
            _searchQuery = query;
          });
        }
        if (query.isEmpty) {
          if (context.mounted) {
            setState(() {
              isSearch = false;
            });
          }
          getProjectsData(
            1,
            page,
            perPage,
          );
        } else {
          List<dynamic> response = await getProjectSearch(
            context,
            widget.changeLang,
            query,
            companyId,
          );
          if (context.mounted) {
            setState(() {
              isSearch = true;
              projects = response;
              isLast = true;
            });
          }
        }
      }
    });
  }

  Future<void> goToProjectById(BuildContext context, String projectId) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString('projectId', projectId);
    await prefs.setString('companyId', companyId);
    var screenWidth = MediaQuery.of(context).size.width;
    if (screenWidth > 600 && kIsWeb) {
      widget.mobileRouter(11);
    } else {
      if (context.mounted) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ProjectOptionsPage(
              changeLang: widget.changeLang,
              mobileRouter: widget.mobileRouter,
            ),
          ),
        );
      }
    }
  }

  Future<void> onRefresh() async {
    setState(() {
      page = 1;
      isLast = false;
    });
    Map<String, dynamic> user = await getUserData(context, widget.changeLang);
    if (user['type'] == 'company') {
      dynamic projectData = await getProjectDataByCompany(
        context,
        widget.changeLang,
        pageIndex,
        page,
        perPage,
      );
      if (context.mounted) {
        setState(() {
          isLast = projectData[0].isNotEmpty
              ? perPage >= projectData[1]
                  ? true
                  : false
              : true;
          projects = projectData[0];
        });
      }
    } else {
      dynamic projectData = await getProjectDataByWorker(
        context,
        widget.changeLang,
        pageIndex,
        page,
        perPage,
      );
      if (context.mounted) {
        setState(() {
          isLast = projectData[0].isNotEmpty
              ? perPage >= projectData[1]
                  ? true
                  : false
              : true;
          projects = projectData[0];
        });
      }
    }
  }

  Future<void> loadMore() async {
    setState(() {
      page += 1;
    });
    Map<String, dynamic> user = await getUserData(context, widget.changeLang);
    if (user['type'] == 'company') {
      dynamic projectData = await getProjectDataByCompany(
        context,
        widget.changeLang,
        pageIndex,
        page,
        perPage,
      );
      for (var i = 0; i < projectData[0].length; i++) {
        if (context.mounted) {
          setState(() {
            projects.add(projectData[0][i]);
          });
        }
      }
      if (context.mounted) {
        setState(() {
          isLast = projectData[0].isNotEmpty
              ? perPage >= projectData[1]
                  ? true
                  : false
              : true;
        });
      }
    } else {
      dynamic projectData = await getProjectDataByWorker(
        context,
        widget.changeLang,
        pageIndex,
        page,
        perPage,
      );
      for (var i = 0; i < projectData[0].length; i++) {
        if (context.mounted) {
          setState(() {
            projects.add(projectData[0][i]);
          });
        }
      }
      if (context.mounted) {
        setState(() {
          isLast = projectData[0].isNotEmpty
              ? perPage >= projectData[1]
                  ? true
                  : false
              : true;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    var screenWidth = MediaQuery.of(context).size.width;
    if (screenWidth > 600 && kIsWeb) {
      return MultiStreamLanguage(
        screenRoute: const ['projects'],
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
                      vertical: 10,
                    ),
                    child: Column(
                      children: [
                        AnimatedSearchBar(
                          label: langdata.getValue(route: ['search_here']),
                          searchDecoration: InputDecoration(
                            labelText: langdata.getValue(route: ['search']),
                          ),
                          onChanged: (value) {
                            if (context.mounted) {
                              setState(() {
                                _onSearchChanged(value);
                              });
                            }
                          },
                        ),
                        Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: Row(
                              children: [
                                InkWell(
                                  onTap: () {
                                    getProjectsData(
                                      1,
                                      page,
                                      perPage,
                                    );
                                  },
                                  child: Text(
                                    langdata.getValue(route: ['active']),
                                    style: const TextStyle(
                                      color: Color(0xFF163564),
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                const SizedBox(
                                  width: 16,
                                ),
                                InkWell(
                                  onTap: () {
                                    getProjectsData(
                                      2,
                                      page,
                                      perPage,
                                    );
                                  },
                                  child: Text(
                                    langdata.getValue(route: ['pending']),
                                    style: const TextStyle(
                                      color: Color(0xFF163564),
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                const SizedBox(
                                  width: 16,
                                ),
                                InkWell(
                                  onTap: () {
                                    getProjectsData(
                                      3,
                                      page,
                                      perPage,
                                    );
                                  },
                                  child: Text(
                                    langdata.getValue(route: ['complete']),
                                    style: const TextStyle(
                                      color: Color(0xFF163564),
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                const SizedBox(
                                  width: 16,
                                ),
                                InkWell(
                                  onTap: () {
                                    getProjectsData(
                                      4,
                                      page,
                                      perPage,
                                    );
                                  },
                                  child: Text(
                                    langdata.getValue(route: ['cancelled']),
                                    style: const TextStyle(
                                      color: Color(0xFF163564),
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                const SizedBox(
                                  width: 16,
                                ),
                                InkWell(
                                  onTap: () {
                                    getProjectsData(
                                      0,
                                      page,
                                      perPage,
                                    );
                                  },
                                  child: Text(
                                    langdata.getValue(route: ['deleted']),
                                    style: const TextStyle(
                                      color: Color(0xFF163564),
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        Expanded(
                          child: projects.isEmpty
                              ? Container(
                                  margin: const EdgeInsets.only(
                                    top: 20,
                                  ),
                                  child: Center(
                                    child: Image.asset(
                                      'assets/images/empty_folder.png',
                                      height: 300,
                                      width: 300,
                                      opacity: const AlwaysStoppedAnimation(
                                        0.1,
                                      ),
                                    ),
                                  ),
                                )
                              : RefreshLoadmore(
                                  onLoadmore: loadMore,
                                  onRefresh: onRefresh,
                                  isLastPage: isLast,
                                  loadingWidget: const Center(
                                    child: CircularProgressIndicator(
                                      color: Color(0xFF163564),
                                    ),
                                  ),
                                  noMoreWidget: Text(
                                    '...................................',
                                    style: TextStyle(
                                      fontSize: 18,
                                      color: Theme.of(context).disabledColor,
                                    ),
                                  ),
                                  child: Column(
                                    children: projects.map((itemElement) {
                                      final item = itemElement.toJson();
                                      if (isSearch) {
                                        return Container(
                                          margin: const EdgeInsets.symmetric(
                                            vertical: 2,
                                          ),
                                          child: InkWell(
                                            onTap: () {
                                              goToProjectById(
                                                  context, item['id']);
                                            },
                                            child: Container(
                                              decoration: BoxDecoration(
                                                color: Colors.white,
                                                border: Border.all(
                                                  color: const Color.fromARGB(
                                                      255, 238, 238, 238),
                                                ),
                                                borderRadius:
                                                    const BorderRadius.all(
                                                  Radius.circular(8),
                                                ),
                                              ),
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                vertical: 10,
                                                horizontal: 12,
                                              ),
                                              margin:
                                                  const EdgeInsets.symmetric(
                                                vertical: 2,
                                              ),
                                              child: Row(
                                                children: [
                                                  ClipOval(
                                                    child: item['img'] == ''
                                                        ? Image.asset(
                                                            'assets/images/newproject.png',
                                                            height: 60,
                                                            width: 60,
                                                          )
                                                        : FastCachedImage(
                                                            url:
                                                                'https://api.timaljob.com/api/files/${item['collectionId']}/${item['id']}/${item['img']}',
                                                            height: 60,
                                                            width: 60,
                                                            fit: BoxFit.cover,
                                                            fadeInDuration:
                                                                const Duration(
                                                                    seconds: 1),
                                                            errorBuilder:
                                                                (context,
                                                                    exception,
                                                                    stacktrace) {
                                                              return Text(
                                                                  stacktrace
                                                                      .toString());
                                                            },
                                                            loadingBuilder:
                                                                (context,
                                                                    progress) {
                                                              return Center(
                                                                child: SizedBox(
                                                                  width: 40,
                                                                  height: 40,
                                                                  child:
                                                                      CircularProgressIndicator(
                                                                    color: Colors
                                                                            .blue[
                                                                        300],
                                                                    value: progress
                                                                        .progressPercentage
                                                                        .value,
                                                                  ),
                                                                ),
                                                              );
                                                            },
                                                          ),
                                                  ),
                                                  const SizedBox(
                                                    width: 12,
                                                  ),
                                                  Container(
                                                    margin: const EdgeInsets
                                                        .symmetric(
                                                      horizontal: 10,
                                                    ),
                                                    child: Column(
                                                      crossAxisAlignment:
                                                          CrossAxisAlignment
                                                              .start,
                                                      children: [
                                                        Text(
                                                          capitalizeFirstLetter(
                                                              item['name']),
                                                          style:
                                                              const TextStyle(
                                                            fontWeight:
                                                                FontWeight.w600,
                                                            fontSize: 16,
                                                          ),
                                                        ),
                                                        Text(
                                                          "${langdata.getValue(route: [
                                                                'client'
                                                              ])}: ${capitalizeFirstLetter(item['client'])}",
                                                          style:
                                                              const TextStyle(
                                                            color: Colors.grey,
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                  Expanded(
                                                    child: Container(
                                                      margin:
                                                          const EdgeInsets.only(
                                                        right: 6,
                                                      ),
                                                      child: Text(
                                                        item['status'] == 0
                                                            ? langdata.getValue(
                                                                route: [
                                                                    'deleted'
                                                                  ])
                                                            : item['status'] ==
                                                                    1
                                                                ? langdata
                                                                    .getValue(
                                                                        route: [
                                                                        'active'
                                                                      ])
                                                                : item['status'] ==
                                                                        2
                                                                    ? langdata.getValue(
                                                                        route: [
                                                                            'pending'
                                                                          ])
                                                                    : item['status'] ==
                                                                            3
                                                                        ? langdata.getValue(
                                                                            route: [
                                                                                'complete'
                                                                              ])
                                                                        : item['status'] ==
                                                                                4
                                                                            ? langdata.getValue(route: [
                                                                                'cancelled'
                                                                              ])
                                                                            : '',
                                                        style: const TextStyle(
                                                          fontSize: 12,
                                                        ),
                                                        textAlign:
                                                            TextAlign.end,
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),
                                        );
                                      } else {
                                        if (userType == 'company') {
                                          return Container(
                                            margin: const EdgeInsets.symmetric(
                                              vertical: 2,
                                            ),
                                            child: InkWell(
                                              onTap: () {
                                                goToProjectById(
                                                    context, item['id']);
                                              },
                                              child: Container(
                                                decoration: BoxDecoration(
                                                  color: Colors.white,
                                                  border: Border.all(
                                                    color: const Color.fromARGB(
                                                        255, 238, 238, 238),
                                                  ),
                                                  borderRadius:
                                                      const BorderRadius.all(
                                                    Radius.circular(8),
                                                  ),
                                                ),
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                  vertical: 10,
                                                  horizontal: 12,
                                                ),
                                                margin:
                                                    const EdgeInsets.symmetric(
                                                  vertical: 2,
                                                ),
                                                child: Row(
                                                  children: [
                                                    ClipOval(
                                                      child: item['img'] == ''
                                                          ? Image.asset(
                                                              'assets/images/newproject.png',
                                                              height: 60,
                                                              width: 60,
                                                            )
                                                          : FastCachedImage(
                                                              url:
                                                                  'https://api.timaljob.com/api/files/${item['collectionId']}/${item['id']}/${item['img']}',
                                                              height: 60,
                                                              width: 60,
                                                              fit: BoxFit.cover,
                                                              fadeInDuration:
                                                                  const Duration(
                                                                      seconds:
                                                                          1),
                                                              errorBuilder:
                                                                  (context,
                                                                      exception,
                                                                      stacktrace) {
                                                                return Text(
                                                                    stacktrace
                                                                        .toString());
                                                              },
                                                              loadingBuilder:
                                                                  (context,
                                                                      progress) {
                                                                return Center(
                                                                  child:
                                                                      SizedBox(
                                                                    width: 40,
                                                                    height: 40,
                                                                    child:
                                                                        CircularProgressIndicator(
                                                                      color: Colors
                                                                              .blue[
                                                                          300],
                                                                      value: progress
                                                                          .progressPercentage
                                                                          .value,
                                                                    ),
                                                                  ),
                                                                );
                                                              },
                                                            ),
                                                    ),
                                                    const SizedBox(
                                                      width: 12,
                                                    ),
                                                    Container(
                                                      margin: const EdgeInsets
                                                          .symmetric(
                                                        horizontal: 10,
                                                      ),
                                                      child: Column(
                                                        crossAxisAlignment:
                                                            CrossAxisAlignment
                                                                .start,
                                                        children: [
                                                          Text(
                                                            capitalizeFirstLetter(
                                                                item['name']),
                                                            style:
                                                                const TextStyle(
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w600,
                                                              fontSize: 16,
                                                            ),
                                                          ),
                                                          Text(
                                                            "${langdata.getValue(route: [
                                                                  'client'
                                                                ])}: ${capitalizeFirstLetter(item['client'])}",
                                                            style:
                                                                const TextStyle(
                                                              color:
                                                                  Colors.grey,
                                                            ),
                                                          ),
                                                        ],
                                                      ),
                                                    ),
                                                    Expanded(
                                                      child: Container(
                                                        margin: const EdgeInsets
                                                            .only(
                                                          right: 6,
                                                        ),
                                                        child: Text(
                                                          item['status'] == 0
                                                              ? langdata
                                                                  .getValue(route: [
                                                                  'deleted'
                                                                ])
                                                              : item['status'] ==
                                                                      1
                                                                  ? langdata
                                                                      .getValue(
                                                                          route: [
                                                                          'active'
                                                                        ])
                                                                  : item['status'] ==
                                                                          2
                                                                      ? langdata
                                                                          .getValue(
                                                                              route: [
                                                                              'pending'
                                                                            ])
                                                                      : item['status'] ==
                                                                              3
                                                                          ? langdata
                                                                              .getValue(route: [
                                                                              'complete'
                                                                            ])
                                                                          : item['status'] ==
                                                                                  4
                                                                              ? langdata.getValue(route: [
                                                                                  'cancelled'
                                                                                ])
                                                                              : '',
                                                          style:
                                                              const TextStyle(
                                                            fontSize: 12,
                                                          ),
                                                          textAlign:
                                                              TextAlign.end,
                                                        ),
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ),
                                          );
                                        } else {
                                          return Container(
                                            margin: const EdgeInsets.symmetric(
                                              vertical: 2,
                                            ),
                                            child: InkWell(
                                              onTap: () {
                                                goToProjectById(
                                                    context,
                                                    item['expand']['project']
                                                        ['id']);
                                              },
                                              child: Container(
                                                decoration: BoxDecoration(
                                                  color: Colors.white,
                                                  border: Border.all(
                                                    color: const Color.fromARGB(
                                                        255, 238, 238, 238),
                                                  ),
                                                  borderRadius:
                                                      const BorderRadius.all(
                                                    Radius.circular(8),
                                                  ),
                                                ),
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                  vertical: 10,
                                                  horizontal: 12,
                                                ),
                                                margin:
                                                    const EdgeInsets.symmetric(
                                                  vertical: 2,
                                                ),
                                                child: Row(
                                                  children: [
                                                    ClipOval(
                                                      child: item['expand'][
                                                                      'project']
                                                                  ['img'] ==
                                                              ''
                                                          ? Image.asset(
                                                              'assets/images/newproject.png',
                                                              height: 60,
                                                              width: 60,
                                                            )
                                                          : FastCachedImage(
                                                              url:
                                                                  'https://api.timaljob.com/api/files/${item['expand']['project']['collectionId']}/${item['expand']['project']['id']}/${item['expand']['project']['img']}',
                                                              height: 60,
                                                              width: 60,
                                                              fit: BoxFit.cover,
                                                              fadeInDuration:
                                                                  const Duration(
                                                                      seconds:
                                                                          1),
                                                              errorBuilder:
                                                                  (context,
                                                                      exception,
                                                                      stacktrace) {
                                                                return Text(
                                                                    stacktrace
                                                                        .toString());
                                                              },
                                                              loadingBuilder:
                                                                  (context,
                                                                      progress) {
                                                                return Center(
                                                                  child:
                                                                      SizedBox(
                                                                    width: 40,
                                                                    height: 40,
                                                                    child:
                                                                        CircularProgressIndicator(
                                                                      color: Colors
                                                                              .blue[
                                                                          300],
                                                                      value: progress
                                                                          .progressPercentage
                                                                          .value,
                                                                    ),
                                                                  ),
                                                                );
                                                              },
                                                            ),
                                                    ),
                                                    const SizedBox(
                                                      width: 12,
                                                    ),
                                                    Container(
                                                      margin: const EdgeInsets
                                                          .symmetric(
                                                        horizontal: 10,
                                                      ),
                                                      child: Column(
                                                        crossAxisAlignment:
                                                            CrossAxisAlignment
                                                                .start,
                                                        children: [
                                                          Text(
                                                            capitalizeFirstLetter(
                                                                item['expand'][
                                                                        'project']
                                                                    ['name']),
                                                            style:
                                                                const TextStyle(
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w600,
                                                              fontSize: 16,
                                                            ),
                                                          ),
                                                          Text(
                                                            "${langdata.getValue(route: [
                                                                  'client'
                                                                ])}: ${capitalizeFirstLetter(item['expand']['project']['client'])}",
                                                            style:
                                                                const TextStyle(
                                                              color:
                                                                  Colors.grey,
                                                            ),
                                                          ),
                                                        ],
                                                      ),
                                                    ),
                                                    Expanded(
                                                      child: Container(
                                                        margin: const EdgeInsets
                                                            .only(
                                                          right: 6,
                                                        ),
                                                        child: Text(
                                                          item['expand']['project'][
                                                                      'status'] ==
                                                                  0
                                                              ? langdata.getValue(
                                                                  route: ['deleted'])
                                                              : item['expand']['project']['status'] ==
                                                                      1
                                                                  ? langdata
                                                                      .getValue(
                                                                          route: [
                                                                          'active'
                                                                        ])
                                                                  : item['expand']['project']['status'] ==
                                                                          2
                                                                      ? langdata
                                                                          .getValue(
                                                                              route: [
                                                                              'pending'
                                                                            ])
                                                                      : item['expand']['project']['status'] == 3
                                                                          ? langdata.getValue(route: ['complete'])
                                                                          : item['expand']['project']['status'] == 4
                                                                              ? langdata.getValue(route: ['cancelled'])
                                                                              : '',
                                                          style:
                                                              const TextStyle(
                                                            fontSize: 12,
                                                          ),
                                                          textAlign:
                                                              TextAlign.end,
                                                        ),
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ),
                                          );
                                        }
                                      }
                                    }).toList(),
                                  ),
                                ),
                        ),
                      ],
                    ),
                  ),
          ),
          floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
          floatingActionButton: userType == 'company'
              ? FloatingActionButton(
                  onPressed: () {
                    addNewProject(
                      context,
                      nameController,
                      descriptionController,
                      addressController,
                      clientController,
                      langdata.getValue(route: ['project_name']),
                      langdata.getValue(route: ['project_description']),
                      langdata.getValue(route: ['project_address']),
                      langdata.getValue(route: ['project_client']),
                      widget.changeLang,
                      loadInitProject,
                      langdata.getValue(route: ['Saved']),
                      langdata.getValue(route: ['project_saved']),
                      langdata.getValue(route: ['new_project']),
                      companyId,
                      langdata.getValue(route: ['save']),
                      langdata.getValue(route: ['select_an_option']),
                      langdata.getValue(route: ['Write_to_find_the_address']),
                    );
                  },
                  backgroundColor: const Color(0xFF163564),
                  child: const Icon(
                    Icons.add,
                    color: Colors.white,
                  ),
                )
              : Container(),
        ),
      );
    } else {
      return MultiStreamLanguage(
        screenRoute: const ['projects'],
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
                      vertical: 10,
                    ),
                    child: Column(
                      children: [
                        AnimatedSearchBar(
                          label: langdata.getValue(route: ['search_here']),
                          searchDecoration: InputDecoration(
                            labelText: langdata.getValue(route: ['search']),
                          ),
                          onChanged: (value) {
                            if (context.mounted) {
                              setState(() {
                                _onSearchChanged(value);
                              });
                            }
                          },
                        ),
                        Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: Row(
                              children: [
                                InkWell(
                                  onTap: () {
                                    getProjectsData(
                                      1,
                                      page,
                                      perPage,
                                    );
                                  },
                                  child: Text(
                                    langdata.getValue(route: ['active']),
                                    style: const TextStyle(
                                      color: Color(0xFF163564),
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                const SizedBox(
                                  width: 16,
                                ),
                                InkWell(
                                  onTap: () {
                                    getProjectsData(
                                      2,
                                      page,
                                      perPage,
                                    );
                                  },
                                  child: Text(
                                    langdata.getValue(route: ['pending']),
                                    style: const TextStyle(
                                      color: Color(0xFF163564),
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                const SizedBox(
                                  width: 16,
                                ),
                                InkWell(
                                  onTap: () {
                                    getProjectsData(
                                      3,
                                      page,
                                      perPage,
                                    );
                                  },
                                  child: Text(
                                    langdata.getValue(route: ['complete']),
                                    style: const TextStyle(
                                      color: Color(0xFF163564),
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                const SizedBox(
                                  width: 16,
                                ),
                                InkWell(
                                  onTap: () {
                                    getProjectsData(
                                      4,
                                      page,
                                      perPage,
                                    );
                                  },
                                  child: Text(
                                    langdata.getValue(route: ['cancelled']),
                                    style: const TextStyle(
                                      color: Color(0xFF163564),
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                const SizedBox(
                                  width: 16,
                                ),
                                InkWell(
                                  onTap: () {
                                    getProjectsData(
                                      0,
                                      page,
                                      perPage,
                                    );
                                  },
                                  child: Text(
                                    langdata.getValue(route: ['deleted']),
                                    style: const TextStyle(
                                      color: Color(0xFF163564),
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        Expanded(
                          child: projects.isEmpty
                              ? Container(
                                  margin: const EdgeInsets.only(
                                    top: 20,
                                  ),
                                  child: Center(
                                    child: Image.asset(
                                      'assets/images/empty_folder.png',
                                      height: 300,
                                      width: 300,
                                      opacity: const AlwaysStoppedAnimation(
                                        0.1,
                                      ),
                                    ),
                                  ),
                                )
                              : RefreshLoadmore(
                                  onLoadmore: loadMore,
                                  onRefresh: onRefresh,
                                  isLastPage: isLast,
                                  loadingWidget: const Center(
                                    child: CircularProgressIndicator(
                                      color: Color(0xFF163564),
                                    ),
                                  ),
                                  noMoreWidget: Text(
                                    '...................................',
                                    style: TextStyle(
                                      fontSize: 18,
                                      color: Theme.of(context).disabledColor,
                                    ),
                                  ),
                                  child: Column(
                                    children: projects.map((itemElement) {
                                      final item = itemElement.toJson();
                                      if (isSearch) {
                                        return Container(
                                          margin: const EdgeInsets.symmetric(
                                            vertical: 2,
                                          ),
                                          child: InkWell(
                                            onTap: () {
                                              goToProjectById(
                                                  context, item['id']);
                                            },
                                            child: Container(
                                              decoration: BoxDecoration(
                                                color: Colors.white,
                                                border: Border.all(
                                                  color: const Color.fromARGB(
                                                      255, 238, 238, 238),
                                                ),
                                                borderRadius:
                                                    const BorderRadius.all(
                                                  Radius.circular(8),
                                                ),
                                              ),
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                vertical: 10,
                                                horizontal: 12,
                                              ),
                                              margin:
                                                  const EdgeInsets.symmetric(
                                                vertical: 2,
                                              ),
                                              child: Row(
                                                children: [
                                                  ClipOval(
                                                    child: item['img'] == ''
                                                        ? Image.asset(
                                                            'assets/images/newproject.png',
                                                            height: 60,
                                                            width: 60,
                                                          )
                                                        : FastCachedImage(
                                                            url:
                                                                'https://api.timaljob.com/api/files/${item['collectionId']}/${item['id']}/${item['img']}',
                                                            height: 60,
                                                            width: 60,
                                                            fit: BoxFit.cover,
                                                            fadeInDuration:
                                                                const Duration(
                                                                    seconds: 1),
                                                            errorBuilder:
                                                                (context,
                                                                    exception,
                                                                    stacktrace) {
                                                              return Text(
                                                                  stacktrace
                                                                      .toString());
                                                            },
                                                            loadingBuilder:
                                                                (context,
                                                                    progress) {
                                                              return Center(
                                                                child: SizedBox(
                                                                  width: 40,
                                                                  height: 40,
                                                                  child:
                                                                      CircularProgressIndicator(
                                                                    color: Colors
                                                                            .blue[
                                                                        300],
                                                                    value: progress
                                                                        .progressPercentage
                                                                        .value,
                                                                  ),
                                                                ),
                                                              );
                                                            },
                                                          ),
                                                  ),
                                                  const SizedBox(
                                                    width: 12,
                                                  ),
                                                  Container(
                                                    margin: const EdgeInsets
                                                        .symmetric(
                                                      horizontal: 10,
                                                    ),
                                                    child: Column(
                                                      crossAxisAlignment:
                                                          CrossAxisAlignment
                                                              .start,
                                                      children: [
                                                        Text(
                                                          capitalizeFirstLetter(
                                                              item['name']),
                                                          style:
                                                              const TextStyle(
                                                            fontWeight:
                                                                FontWeight.w600,
                                                            fontSize: 16,
                                                          ),
                                                        ),
                                                        Text(
                                                          "${langdata.getValue(route: [
                                                                'client'
                                                              ])}: ${capitalizeFirstLetter(item['client'])}",
                                                          style:
                                                              const TextStyle(
                                                            color: Colors.grey,
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                  Expanded(
                                                    child: Container(
                                                      margin:
                                                          const EdgeInsets.only(
                                                        right: 6,
                                                      ),
                                                      child: Text(
                                                        item['status'] == 0
                                                            ? langdata.getValue(
                                                                route: [
                                                                    'deleted'
                                                                  ])
                                                            : item['status'] ==
                                                                    1
                                                                ? langdata
                                                                    .getValue(
                                                                        route: [
                                                                        'active'
                                                                      ])
                                                                : item['status'] ==
                                                                        2
                                                                    ? langdata.getValue(
                                                                        route: [
                                                                            'pending'
                                                                          ])
                                                                    : item['status'] ==
                                                                            3
                                                                        ? langdata.getValue(
                                                                            route: [
                                                                                'complete'
                                                                              ])
                                                                        : item['status'] ==
                                                                                4
                                                                            ? langdata.getValue(route: [
                                                                                'cancelled'
                                                                              ])
                                                                            : '',
                                                        style: const TextStyle(
                                                          fontSize: 12,
                                                        ),
                                                        textAlign:
                                                            TextAlign.end,
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),
                                        );
                                      } else {
                                        if (userType == 'company') {
                                          return Container(
                                            margin: const EdgeInsets.symmetric(
                                              vertical: 2,
                                            ),
                                            child: InkWell(
                                              onTap: () {
                                                goToProjectById(
                                                    context, item['id']);
                                              },
                                              child: Container(
                                                decoration: BoxDecoration(
                                                  color: Colors.white,
                                                  border: Border.all(
                                                    color: const Color.fromARGB(
                                                        255, 238, 238, 238),
                                                  ),
                                                  borderRadius:
                                                      const BorderRadius.all(
                                                    Radius.circular(8),
                                                  ),
                                                ),
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                  vertical: 10,
                                                  horizontal: 12,
                                                ),
                                                margin:
                                                    const EdgeInsets.symmetric(
                                                  vertical: 2,
                                                ),
                                                child: Row(
                                                  children: [
                                                    ClipOval(
                                                      child: item['img'] == ''
                                                          ? Image.asset(
                                                              'assets/images/newproject.png',
                                                              height: 60,
                                                              width: 60,
                                                            )
                                                          : FastCachedImage(
                                                              url:
                                                                  'https://api.timaljob.com/api/files/${item['collectionId']}/${item['id']}/${item['img']}',
                                                              height: 60,
                                                              width: 60,
                                                              fit: BoxFit.cover,
                                                              fadeInDuration:
                                                                  const Duration(
                                                                      seconds:
                                                                          1),
                                                              errorBuilder:
                                                                  (context,
                                                                      exception,
                                                                      stacktrace) {
                                                                return Text(
                                                                    stacktrace
                                                                        .toString());
                                                              },
                                                              loadingBuilder:
                                                                  (context,
                                                                      progress) {
                                                                return Center(
                                                                  child:
                                                                      SizedBox(
                                                                    width: 40,
                                                                    height: 40,
                                                                    child:
                                                                        CircularProgressIndicator(
                                                                      color: Colors
                                                                              .blue[
                                                                          300],
                                                                      value: progress
                                                                          .progressPercentage
                                                                          .value,
                                                                    ),
                                                                  ),
                                                                );
                                                              },
                                                            ),
                                                    ),
                                                    const SizedBox(
                                                      width: 12,
                                                    ),
                                                    Container(
                                                      margin: const EdgeInsets
                                                          .symmetric(
                                                        horizontal: 10,
                                                      ),
                                                      child: Column(
                                                        crossAxisAlignment:
                                                            CrossAxisAlignment
                                                                .start,
                                                        children: [
                                                          Text(
                                                            capitalizeFirstLetter(
                                                                item['name']),
                                                            style:
                                                                const TextStyle(
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w600,
                                                              fontSize: 16,
                                                            ),
                                                          ),
                                                          Text(
                                                            "${langdata.getValue(route: [
                                                                  'client'
                                                                ])}: ${capitalizeFirstLetter(item['client'])}",
                                                            style:
                                                                const TextStyle(
                                                              color:
                                                                  Colors.grey,
                                                            ),
                                                          ),
                                                        ],
                                                      ),
                                                    ),
                                                    Expanded(
                                                      child: Container(
                                                        margin: const EdgeInsets
                                                            .only(
                                                          right: 6,
                                                        ),
                                                        child: Text(
                                                          item['status'] == 0
                                                              ? langdata
                                                                  .getValue(route: [
                                                                  'deleted'
                                                                ])
                                                              : item['status'] ==
                                                                      1
                                                                  ? langdata
                                                                      .getValue(
                                                                          route: [
                                                                          'active'
                                                                        ])
                                                                  : item['status'] ==
                                                                          2
                                                                      ? langdata
                                                                          .getValue(
                                                                              route: [
                                                                              'pending'
                                                                            ])
                                                                      : item['status'] ==
                                                                              3
                                                                          ? langdata
                                                                              .getValue(route: [
                                                                              'complete'
                                                                            ])
                                                                          : item['status'] ==
                                                                                  4
                                                                              ? langdata.getValue(route: [
                                                                                  'cancelled'
                                                                                ])
                                                                              : '',
                                                          style:
                                                              const TextStyle(
                                                            fontSize: 12,
                                                          ),
                                                          textAlign:
                                                              TextAlign.end,
                                                        ),
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ),
                                          );
                                        } else {
                                          return Container(
                                            margin: const EdgeInsets.symmetric(
                                              vertical: 2,
                                            ),
                                            child: InkWell(
                                              onTap: () {
                                                goToProjectById(
                                                    context,
                                                    item['expand']['project']
                                                        ['id']);
                                              },
                                              child: Container(
                                                decoration: BoxDecoration(
                                                  color: Colors.white,
                                                  border: Border.all(
                                                    color: const Color.fromARGB(
                                                        255, 238, 238, 238),
                                                  ),
                                                  borderRadius:
                                                      const BorderRadius.all(
                                                    Radius.circular(8),
                                                  ),
                                                ),
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                  vertical: 10,
                                                  horizontal: 12,
                                                ),
                                                margin:
                                                    const EdgeInsets.symmetric(
                                                  vertical: 2,
                                                ),
                                                child: Row(
                                                  children: [
                                                    ClipOval(
                                                      child: item['expand'][
                                                                      'project']
                                                                  ['img'] ==
                                                              ''
                                                          ? Image.asset(
                                                              'assets/images/newproject.png',
                                                              height: 60,
                                                              width: 60,
                                                            )
                                                          : FastCachedImage(
                                                              url:
                                                                  'https://api.timaljob.com/api/files/${item['expand']['project']['collectionId']}/${item['expand']['project']['id']}/${item['expand']['project']['img']}',
                                                              height: 60,
                                                              width: 60,
                                                              fit: BoxFit.cover,
                                                              fadeInDuration:
                                                                  const Duration(
                                                                      seconds:
                                                                          1),
                                                              errorBuilder:
                                                                  (context,
                                                                      exception,
                                                                      stacktrace) {
                                                                return Text(
                                                                    stacktrace
                                                                        .toString());
                                                              },
                                                              loadingBuilder:
                                                                  (context,
                                                                      progress) {
                                                                return Center(
                                                                  child:
                                                                      SizedBox(
                                                                    width: 40,
                                                                    height: 40,
                                                                    child:
                                                                        CircularProgressIndicator(
                                                                      color: Colors
                                                                              .blue[
                                                                          300],
                                                                      value: progress
                                                                          .progressPercentage
                                                                          .value,
                                                                    ),
                                                                  ),
                                                                );
                                                              },
                                                            ),
                                                    ),
                                                    const SizedBox(
                                                      width: 12,
                                                    ),
                                                    Container(
                                                      margin: const EdgeInsets
                                                          .symmetric(
                                                        horizontal: 10,
                                                      ),
                                                      child: Column(
                                                        crossAxisAlignment:
                                                            CrossAxisAlignment
                                                                .start,
                                                        children: [
                                                          Text(
                                                            capitalizeFirstLetter(
                                                                item['expand'][
                                                                        'project']
                                                                    ['name']),
                                                            style:
                                                                const TextStyle(
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w600,
                                                              fontSize: 16,
                                                            ),
                                                          ),
                                                          Text(
                                                            "${langdata.getValue(route: [
                                                                  'client'
                                                                ])}: ${capitalizeFirstLetter(item['expand']['project']['client'])}",
                                                            style:
                                                                const TextStyle(
                                                              color:
                                                                  Colors.grey,
                                                            ),
                                                          ),
                                                        ],
                                                      ),
                                                    ),
                                                    Expanded(
                                                      child: Container(
                                                        margin: const EdgeInsets
                                                            .only(
                                                          right: 6,
                                                        ),
                                                        child: Text(
                                                          item['expand']['project'][
                                                                      'status'] ==
                                                                  0
                                                              ? langdata.getValue(
                                                                  route: ['deleted'])
                                                              : item['expand']['project']['status'] ==
                                                                      1
                                                                  ? langdata
                                                                      .getValue(
                                                                          route: [
                                                                          'active'
                                                                        ])
                                                                  : item['expand']['project']['status'] ==
                                                                          2
                                                                      ? langdata
                                                                          .getValue(
                                                                              route: [
                                                                              'pending'
                                                                            ])
                                                                      : item['expand']['project']['status'] == 3
                                                                          ? langdata.getValue(route: ['complete'])
                                                                          : item['expand']['project']['status'] == 4
                                                                              ? langdata.getValue(route: ['cancelled'])
                                                                              : '',
                                                          style:
                                                              const TextStyle(
                                                            fontSize: 12,
                                                          ),
                                                          textAlign:
                                                              TextAlign.end,
                                                        ),
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ),
                                          );
                                        }
                                      }
                                    }).toList(),
                                  ),
                                ),
                        ),
                      ],
                    ),
                  ),
          ),
          floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
          floatingActionButton: userType == 'company'
              ? FloatingActionButton(
                  onPressed: () {
                    addNewProject(
                      context,
                      nameController,
                      descriptionController,
                      addressController,
                      clientController,
                      langdata.getValue(route: ['project_name']),
                      langdata.getValue(route: ['project_description']),
                      langdata.getValue(route: ['project_address']),
                      langdata.getValue(route: ['project_client']),
                      widget.changeLang,
                      loadInitProject,
                      langdata.getValue(route: ['Saved']),
                      langdata.getValue(route: ['project_saved']),
                      langdata.getValue(route: ['new_project']),
                      companyId,
                      langdata.getValue(route: ['save']),
                      langdata.getValue(route: ['select_an_option']),
                      langdata.getValue(route: ['Write_to_find_the_address']),
                    );
                  },
                  backgroundColor: const Color(0xFF163564),
                  child: const Icon(
                    Icons.add,
                    color: Colors.white,
                  ),
                )
              : Container(),
        ),
      );
    }
  }
}
