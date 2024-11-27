// ignore_for_file: use_build_context_synchronously

import 'dart:async';

import 'package:animated_search_bar/animated_search_bar.dart';
import 'package:fast_cached_network_image/fast_cached_network_image.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:multi_language_json/multi_language_json.dart';
import 'package:refresh_loadmore/refresh_loadmore.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timal/pages/company_profile/functions/pocketbase.dart';
import 'package:timal/pages/company_workers/functions/pocketbase.dart';
import 'package:timal/pages/worker_permissions/worket_permissions.dart';

class CompanyWorkersPage extends StatefulWidget {
  final void Function(String) changeLang;
  final void Function(int) mobileRouter;
  const CompanyWorkersPage({
    super.key,
    required this.changeLang,
    required this.mobileRouter,
  });

  @override
  State<CompanyWorkersPage> createState() => _CompanyWorkersPageState();
}

class _CompanyWorkersPageState extends State<CompanyWorkersPage> {
  bool loading = true;
  List<dynamic> workers = [];
  String companyID = '';
  bool isLast = false;
  int page = 1;
  int perPage = 25;
  Timer? _debounce;
  String _searchQuery = '';
  bool isSearch = false;
  bool isSearching = false;

  @override
  void initState() {
    super.initState();
    loadInitMaterials();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  Future<void> loadInitMaterials() async {
    if (context.mounted) {
      setState(() {
        loading = true;
      });
    }
    final company = await getCompanyData(
      context,
      widget.changeLang,
    );
    final responseWorkers = await getCompanyWorkers(
      context,
      widget.changeLang,
      company['id'].toString(),
      page,
      perPage,
    );
    if (context.mounted) {
      setState(() {
        isLast = responseWorkers.isNotEmpty
            ? perPage >= responseWorkers[0]['totalItems']
                ? true
                : false
            : true;
        companyID = company['id'].toString();
        workers = responseWorkers;
        loading = false;
      });
    }
  }

  Future<void> gotoWorkerPermission(
    String name,
    String userId,
  ) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString('workerpermissionname', name);
    await prefs.setString('workerpermissionuserid', userId);
    var screenWidth = MediaQuery.of(context).size.width;
    if (screenWidth > 600 && kIsWeb) {
      widget.mobileRouter(18);
    } else {
      if (context.mounted) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => WorkerPermissionsPage(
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
    final responseWorkers = await getCompanyWorkers(
      context,
      widget.changeLang,
      companyID,
      page,
      perPage,
    );
    if (context.mounted) {
      setState(() {
        workers = responseWorkers;
      });
    }
  }

  Future<void> loadMore() async {
    setState(() {
      page += 1;
    });
    final responseWorkers = await getCompanyWorkers(
      context,
      widget.changeLang,
      companyID,
      page,
      perPage,
    );
    for (var i = 0; i < responseWorkers.length; i++) {
      if (context.mounted) {
        setState(() {
          workers.add(responseWorkers[i]);
        });
      }
    }
    if (context.mounted) {
      setState(() {
        isLast = responseWorkers.isNotEmpty
            ? workers.length >= responseWorkers[0]['totalItems']
                ? true
                : false
            : true;
      });
    }
  }

  void _onSearchChanged(String query) {
    if (_debounce?.isActive ?? false) _debounce?.cancel();

    setState(() {
      isSearching = true;
    });

    _debounce = Timer(const Duration(milliseconds: 500), () async {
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
          final responseWorkers = await getCompanyWorkers(
            context,
            widget.changeLang,
            companyID,
            page,
            perPage,
          );
          if (context.mounted) {
            setState(() {
              isLast = responseWorkers.isNotEmpty
                  ? perPage >= responseWorkers[0]['totalItems']
                      ? true
                      : false
                  : true;
              workers = responseWorkers;
            });
          }
        } else {
          final responseWorkers = await getCompanyWorkersSearch(
            context,
            widget.changeLang,
            companyID,
            query,
          );
          if (context.mounted) {
            setState(() {
              isSearch = true;
              workers = responseWorkers;
              isLast = true;
              isSearching = false;
            });
          }
        }
        if (context.mounted) {
          setState(() {
            isSearching = false;
          });
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    var screenWidth = MediaQuery.of(context).size.width;
    if (screenWidth > 600 && kIsWeb) {
      return MultiStreamLanguage(
        screenRoute: const ['company_profile'],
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
                        const SizedBox(
                          height: 10,
                        ),
                        Expanded(
                          child: isSearching
                              ? const Center(
                                  child: CircularProgressIndicator(
                                    color: Color(0xFF163564),
                                  ),
                                )
                              : workers.isEmpty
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
                                          color:
                                              Theme.of(context).disabledColor,
                                        ),
                                      ),
                                      child: Column(
                                        children: workers.map((item) {
                                          return Container(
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
                                            padding: const EdgeInsets.symmetric(
                                              vertical: 10,
                                              horizontal: 12,
                                            ),
                                            margin: const EdgeInsets.symmetric(
                                              vertical: 2,
                                            ),
                                            child: Row(
                                              children: [
                                                InkWell(
                                                  onTap: () {
                                                    gotoWorkerPermission(
                                                      item['name'],
                                                      item['id'],
                                                    );
                                                  },
                                                  child: ClipOval(
                                                    child: item['pic']
                                                                .toString() ==
                                                            'none'
                                                        ? Image.asset(
                                                            'assets/images/profile_pic.png',
                                                            height: 60,
                                                            width: 60,
                                                          )
                                                        : FastCachedImage(
                                                            url: item['pic']
                                                                .toString(),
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
                                                              return Image
                                                                  .asset(
                                                                'assets/images/profile_pic.png',
                                                                height: 60,
                                                                width: 60,
                                                              );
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
                                                                    color: const Color(
                                                                        0xFF64b5f6),
                                                                    value: progress
                                                                        .progressPercentage
                                                                        .value,
                                                                  ),
                                                                ),
                                                              );
                                                            },
                                                          ),
                                                  ),
                                                ),
                                                const SizedBox(
                                                  width: 12,
                                                ),
                                                Expanded(
                                                  child: InkWell(
                                                    onTap: () {
                                                      gotoWorkerPermission(
                                                        item['name'],
                                                        item['id'],
                                                      );
                                                    },
                                                    child: Container(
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
                                                            item['name']
                                                                .toString(),
                                                            style:
                                                                const TextStyle(
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w600,
                                                              fontSize: 16,
                                                            ),
                                                          ),
                                                          Text(
                                                            item['phone']
                                                                .toString(),
                                                            style:
                                                                const TextStyle(
                                                              color:
                                                                  Colors.grey,
                                                            ),
                                                          ),
                                                        ],
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                                InkWell(
                                                  onTap: () {
                                                    deleteUser(
                                                      context,
                                                      widget.changeLang,
                                                      loadInitMaterials,
                                                      langdata.getValue(route: [
                                                        'are_you_sure'
                                                      ]),
                                                      langdata.getValue(
                                                          route: ['delete']),
                                                      langdata.getValue(route: [
                                                        'user_deleted'
                                                      ]),
                                                      langdata.getValue(
                                                          route: ['yes']),
                                                      langdata.getValue(
                                                          route: ['no']),
                                                      item['id'],
                                                    );
                                                  },
                                                  child: const Icon(
                                                    Icons.delete,
                                                    color: Colors.red,
                                                    size: 30,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          );
                                        }).toList(),
                                      ),
                                    ),
                        ),
                      ],
                    ),
                  ),
          ),
        ),
      );
    } else {
      return MultiStreamLanguage(
        screenRoute: const ['company_profile'],
        builder: (c, langdata) => Scaffold(
          appBar: AppBar(
            backgroundColor:
                loading ? Colors.transparent : const Color(0xFF163564),
            title: Text(
              langdata.getValue(route: ['workers']),
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
            leading: InkWell(
              borderRadius: const BorderRadius.all(
                Radius.circular(
                  4,
                ),
              ),
              onTap: () {
                Navigator.pop(context);
              },
              child: const Icon(
                Icons.arrow_back_ios_new,
                color: Colors.white,
              ),
            ),
          ),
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
                        const SizedBox(
                          height: 10,
                        ),
                        Expanded(
                          child: isSearching
                              ? const Center(
                                  child: CircularProgressIndicator(
                                    color: Color(0xFF163564),
                                  ),
                                )
                              : workers.isEmpty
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
                                          color:
                                              Theme.of(context).disabledColor,
                                        ),
                                      ),
                                      child: Column(
                                        children: workers.map((item) {
                                          return Container(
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
                                            padding: const EdgeInsets.symmetric(
                                              vertical: 10,
                                              horizontal: 12,
                                            ),
                                            margin: const EdgeInsets.symmetric(
                                              vertical: 2,
                                            ),
                                            child: Row(
                                              children: [
                                                InkWell(
                                                  onTap: () {
                                                    gotoWorkerPermission(
                                                      item['name'],
                                                      item['id'],
                                                    );
                                                  },
                                                  child: ClipOval(
                                                    child: item['pic']
                                                                .toString() ==
                                                            'none'
                                                        ? Image.asset(
                                                            'assets/images/profile_pic.png',
                                                            height: 60,
                                                            width: 60,
                                                          )
                                                        : FastCachedImage(
                                                            url: item['pic']
                                                                .toString(),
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
                                                              return Image
                                                                  .asset(
                                                                'assets/images/profile_pic.png',
                                                                height: 60,
                                                                width: 60,
                                                              );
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
                                                                    color: const Color(
                                                                        0xFF64b5f6),
                                                                    value: progress
                                                                        .progressPercentage
                                                                        .value,
                                                                  ),
                                                                ),
                                                              );
                                                            },
                                                          ),
                                                  ),
                                                ),
                                                const SizedBox(
                                                  width: 12,
                                                ),
                                                Expanded(
                                                  child: InkWell(
                                                    onTap: () {
                                                      gotoWorkerPermission(
                                                        item['name'],
                                                        item['id'],
                                                      );
                                                    },
                                                    child: Container(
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
                                                            item['name']
                                                                .toString(),
                                                            style:
                                                                const TextStyle(
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w600,
                                                              fontSize: 16,
                                                            ),
                                                          ),
                                                          Text(
                                                            item['phone']
                                                                .toString(),
                                                            style:
                                                                const TextStyle(
                                                              color:
                                                                  Colors.grey,
                                                            ),
                                                          ),
                                                        ],
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                                InkWell(
                                                  onTap: () {
                                                    deleteUser(
                                                      context,
                                                      widget.changeLang,
                                                      loadInitMaterials,
                                                      langdata.getValue(route: [
                                                        'are_you_sure'
                                                      ]),
                                                      langdata.getValue(
                                                          route: ['delete']),
                                                      langdata.getValue(route: [
                                                        'user_deleted'
                                                      ]),
                                                      langdata.getValue(
                                                          route: ['yes']),
                                                      langdata.getValue(
                                                          route: ['no']),
                                                      item['id'],
                                                    );
                                                  },
                                                  child: const Icon(
                                                    Icons.delete,
                                                    color: Colors.red,
                                                    size: 30,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          );
                                        }).toList(),
                                      ),
                                    ),
                        ),
                      ],
                    ),
                  ),
          ),
        ),
      );
    }
  }
}
