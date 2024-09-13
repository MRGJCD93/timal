// ignore_for_file: use_build_context_synchronously

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:multi_language_json/multi_language_json.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timal/pages/projects/functions/utils.dart';
import 'package:timal/pages/workers/functions/pocketbase.dart';

class WorkersPage extends StatefulWidget {
  final void Function(String) changeLang;
  const WorkersPage({
    super.key,
    required this.changeLang,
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

  @override
  void initState() {
    super.initState();
    loadWorkers();
  }

  Future<void> loadWorkers() async {
    setState(() {
      loading = true;
    });
    //
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final String? projectId = prefs.getString('projectId');
    final String? companyId = prefs.getString('companyId');
    final List<dynamic> users = await getCompanyUsers(
      context,
      widget.changeLang,
      companyId.toString(),
      projectId.toString(),
    );
    //print(users);
    setState(() {
      userList = users;
      projectID = projectId.toString();
      companyID = companyId.toString();
      loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (kIsWeb) {
      return MultiStreamLanguage(
        screenRoute: const ['workers'],
        builder: (c, langdata) => Scaffold(
          body: SafeArea(
            child: loading
                ? const Center(
                    child: CircularProgressIndicator(
                      color: Colors.blue,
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
                          final items = entry.value;
                          final item = items.toJson();
                          bool selected = item['selected'] == 0 ? false : true;
                          userListState.add(selected);
                          userListStateInit.add(selected);
                          userListStateId.add(item['userId']);
                          userListStateWorkerId.add(item['workerId']);
                          return Column(
                            children: [
                              ListTile(
                                leading: Checkbox(
                                  value: userListState[index],
                                  activeColor: Colors.blue,
                                  onChanged: (bool? value) {
                                    setState(() {
                                      userListState[index] = value ?? false;
                                    });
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
              color: Colors.black,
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
            backgroundColor: loading ? Colors.transparent : Colors.black,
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
                      color: Colors.blue,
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
                                  activeColor: Colors.blue,
                                  onChanged: (bool? value) {
                                    setState(() {
                                      userListState[index] = value ?? false;
                                    });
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
            color: Colors.black,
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
      );
    }
  }
}
