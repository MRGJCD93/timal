// ignore_for_file: use_build_context_synchronously

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:multi_language_json/multi_language_json.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timal/pages/projects/functions/pocketbase.dart';
import 'package:timal/pages/projects/functions/utils.dart';
import 'package:timal/pages/workers/functions/pocketbase.dart';

class WorkersPage extends StatefulWidget {
  final void Function(String) changeLang;
  final void Function(int) mobileRouter;
  const WorkersPage({
    super.key,
    required this.changeLang,
    required this.mobileRouter,
  });

  @override
  State<WorkersPage> createState() => _WorkersPageState();
}

class _WorkersPageState extends State<WorkersPage> {
  bool loading = true;
  List<dynamic> userList = [];
  List<bool> userListState = [];
  List<bool> userListStateInit = [];
  List<String> userListStateId = [];
  List<String> userListStateWorkerId = [];
  String projectID = '';
  String companyID = '';
  String userType = '';

  @override
  void initState() {
    super.initState();
    loadWorkers();
  }

  Future<void> loadWorkers() async {
    if (context.mounted) {
      setState(() {
        loading = true;
      });
    }
    //
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final String? projectId = prefs.getString('projectId');
    final String? companyId = prefs.getString('companyId');
    Map<String, dynamic> user = await getUserData(context, widget.changeLang);
    final List<dynamic> users = await getCompanyUsers(
      context,
      widget.changeLang,
      companyId.toString(),
      projectId.toString(),
    );
    //print(users);
    if (context.mounted) {
      setState(() {
        userList = users;
        userType = user['type'];
        projectID = projectId.toString();
        companyID = companyId.toString();
        loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    var screenWidth = MediaQuery.of(context).size.width;
    if (screenWidth > 600 && kIsWeb) {
      return MultiStreamLanguage(
        screenRoute: const ['workers'],
        builder: (c, langdata) => Scaffold(
          appBar: AppBar(
            backgroundColor: loading ? Colors.transparent : Colors.white,
            title: Text(
              langdata.getValue(route: ['title']),
              style: const TextStyle(
                color: Colors.black,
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
                widget.mobileRouter(11);
              },
              child: const Icon(
                Icons.arrow_back_ios_new,
                color: Colors.black,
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
                : SingleChildScrollView(
                    child: Container(
                      margin: const EdgeInsets.symmetric(
                        horizontal: 100,
                        vertical: 10,
                      ),
                      child: Column(
                        children: userList.asMap().entries.map((entry) {
                          int index = entry.key;
                          final item = entry.value;
                          //final item = items.toJson();
                          bool selected = item['selected'];
                          userListState.add(selected);
                          userListStateInit.add(selected);
                          userListStateId.add(item['userId']);
                          userListStateWorkerId.add(item['workerId']);
                          return Column(
                            children: [
                              ListTile(
                                leading: Checkbox(
                                  value: userListState[index],
                                  activeColor: const Color(0xFF163564),
                                  onChanged: (bool? value) {
                                    if (context.mounted) {
                                      setState(() {
                                        userListState[index] = value ?? false;
                                      });
                                    }
                                  },
                                ),
                                title: Text(
                                  capitalizeFirstLetter(item['name']),
                                ),
                              ),
                              const Divider(),
                            ],
                          );
                        }).toList(),
                      ),
                    ),
                  ),
          ),
          bottomNavigationBar: Container(
            margin: const EdgeInsets.only(
              bottom: 30,
              left: 100,
              right: 100,
            ),
            child: MaterialButton(
              padding: const EdgeInsets.all(
                30,
              ),
              color: const Color(0xFF163564),
              onPressed: () {
                saveWorkers(
                  context,
                  widget.changeLang,
                  loadWorkers,
                  userListState,
                  userListStateInit,
                  userListStateId,
                  userListStateWorkerId,
                  langdata.getValue(route: ['saved']),
                  langdata.getValue(route: ['workers_saved']),
                  projectID,
                  companyID,
                );
              },
              child: Text(
                langdata.getValue(route: ['save']),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ),
      );
    } else {
      return MultiStreamLanguage(
        screenRoute: const ['workers'],
        builder: (c, langdata) => Scaffold(
            appBar: AppBar(
              backgroundColor:
                  loading ? Colors.transparent : const Color(0xFF163564),
              title: Text(
                langdata.getValue(route: ['title']),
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
                  : SingleChildScrollView(
                      child: Container(
                        margin: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 10,
                        ),
                        child: Column(
                          children: userList.asMap().entries.map((entry) {
                            int index = entry.key;
                            final item = entry.value;
                            //final item = items.toJson();
                            bool selected = item['selected'];
                            userListState.add(selected);
                            userListStateInit.add(selected);
                            userListStateId.add(item['userId']);
                            userListStateWorkerId.add(item['workerId']);
                            return Column(
                              children: [
                                ListTile(
                                  leading: Checkbox(
                                    value: userListState[index],
                                    activeColor: const Color(0xFF163564),
                                    onChanged: (bool? value) {
                                      if (context.mounted) {
                                        setState(() {
                                          userListState[index] = value ?? false;
                                        });
                                      }
                                    },
                                  ),
                                  title: Text(
                                    capitalizeFirstLetter(item['name']),
                                  ),
                                ),
                                const Divider(),
                              ],
                            );
                          }).toList(),
                        ),
                      ),
                    ),
            ),
            bottomNavigationBar: MaterialButton(
              padding: const EdgeInsets.all(
                30,
              ),
              color: const Color(0xFF163564),
              onPressed: () {
                saveWorkers(
                  context,
                  widget.changeLang,
                  loadWorkers,
                  userListState,
                  userListStateInit,
                  userListStateId,
                  userListStateWorkerId,
                  langdata.getValue(route: ['saved']),
                  langdata.getValue(route: ['workers_saved']),
                  projectID,
                  companyID,
                );
              },
              child: Text(
                langdata.getValue(route: ['save']),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            )),
      );
    }
  }
}
