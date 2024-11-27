// ignore_for_file: use_build_context_synchronously

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:multi_language_json/multi_language_json.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timal/pages/company_profile/functions/pocketbase.dart';
import 'package:timal/pages/worker_permissions/functions/pocketbase.dart';

class WorkerPermissionsPage extends StatefulWidget {
  final void Function(String) changeLang;
  final void Function(int) mobileRouter;
  const WorkerPermissionsPage({
    super.key,
    required this.changeLang,
    required this.mobileRouter,
  });

  @override
  State<WorkerPermissionsPage> createState() => _WorkerPermissionsPageState();
}

class _WorkerPermissionsPageState extends State<WorkerPermissionsPage> {
  bool loading = true;
  bool project = true;
  bool worker = true;
  bool booking = true;
  bool budget = true;
  bool payment = true;
  bool documents = true;
  bool chat = true;
  bool calendar = true;
  Map<String, String> companyData = {};
  String userIdFinal = '';
  String nameFinal = '';

  @override
  void initState() {
    super.initState();
    loadPermission();
  }

  Future<void> loadPermission() async {
    if (context.mounted) {
      setState(() {
        loading = true;
      });
    }
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final String? name = prefs.getString('workerpermissionname');
    final String? userId = prefs.getString('workerpermissionuserid');
    if (context.mounted) {
      setState(() {
        userIdFinal = userId.toString();
        nameFinal = name.toString();
      });
    }
    final company = await getCompanyData(
      context,
      widget.changeLang,
    );
    final permission = await getPermission(
      context,
      widget.changeLang,
      company['id'].toString(),
      userId.toString(),
    );
    if (permission.isEmpty) {
      if (context.mounted) {
        setState(() {
          companyData = company;
          loading = false;
        });
      }
    } else {
      if (context.mounted) {
        setState(() {
          companyData = company;
          project = permission['project'];
          worker = permission['worker'];
          booking = permission['booking'];
          budget = permission['budget'];
          payment = permission['payment'];
          documents = permission['documents'];
          chat = permission['chat'];
          calendar = permission['calendar'];
          loading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    var screenWidth = MediaQuery.of(context).size.width;
    if (screenWidth > 600 && kIsWeb) {
      return MultiStreamLanguage(
        screenRoute: const ['permissions'],
        builder: (c, langdata) => Scaffold(
          appBar: AppBar(
            backgroundColor: loading ? Colors.transparent : Colors.white,
            title: Text(
              nameFinal,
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
                widget.mobileRouter(10);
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
                        children: [
                          ListTile(
                            leading: const Icon(
                              Icons.architecture,
                            ),
                            title: Text(
                              langdata.getValue(route: ['project']),
                            ),
                            trailing: Checkbox(
                              value: project,
                              activeColor: const Color(0xFF163564),
                              onChanged: (bool? value) {
                                if (context.mounted) {
                                  setState(() {
                                    project = value ?? false;
                                  });
                                }
                              },
                            ),
                          ),
                          const Divider(),
                          ListTile(
                            leading: const Icon(
                              Icons.person,
                            ),
                            title: Text(
                              langdata.getValue(route: ['workers']),
                            ),
                            trailing: Checkbox(
                              value: worker,
                              activeColor: const Color(0xFF163564),
                              onChanged: (bool? value) {
                                if (context.mounted) {
                                  setState(() {
                                    worker = value ?? false;
                                  });
                                }
                              },
                            ),
                          ),
                          const Divider(),
                          ListTile(
                            leading: const Icon(
                              Icons.work,
                            ),
                            title: Text(
                              langdata.getValue(route: ['booking_job']),
                            ),
                            trailing: Checkbox(
                              value: booking,
                              activeColor: const Color(0xFF163564),
                              onChanged: (bool? value) {
                                if (context.mounted) {
                                  setState(() {
                                    booking = value ?? false;
                                  });
                                }
                              },
                            ),
                          ),
                          const Divider(),
                          ListTile(
                            leading: const Icon(
                              Icons.description_outlined,
                            ),
                            title: Text(
                              langdata.getValue(route: ['budget']),
                            ),
                            trailing: Checkbox(
                              value: budget,
                              activeColor: const Color(0xFF163564),
                              onChanged: (bool? value) {
                                if (context.mounted) {
                                  setState(() {
                                    budget = value ?? false;
                                  });
                                }
                              },
                            ),
                          ),
                          const Divider(),
                          ListTile(
                            leading: const Icon(
                              Icons.monetization_on,
                            ),
                            title: Text(
                              langdata.getValue(route: ['payment_information']),
                            ),
                            trailing: Checkbox(
                              value: payment,
                              activeColor: const Color(0xFF163564),
                              onChanged: (bool? value) {
                                if (context.mounted) {
                                  setState(() {
                                    payment = value ?? false;
                                  });
                                }
                              },
                            ),
                          ),
                          const Divider(),
                          ListTile(
                            leading: const Icon(
                              Icons.folder,
                            ),
                            title: Text(
                              langdata.getValue(route: ['documents']),
                            ),
                            trailing: Checkbox(
                              value: documents,
                              activeColor: const Color(0xFF163564),
                              onChanged: (bool? value) {
                                if (context.mounted) {
                                  setState(() {
                                    documents = value ?? false;
                                  });
                                }
                              },
                            ),
                          ),
                          const Divider(),
                          ListTile(
                            leading: const Icon(
                              Icons.chat,
                            ),
                            title: Text(
                              langdata.getValue(route: ['chat']),
                            ),
                            trailing: Checkbox(
                              value: chat,
                              activeColor: const Color(0xFF163564),
                              onChanged: (bool? value) {
                                if (context.mounted) {
                                  setState(() {
                                    chat = value ?? false;
                                  });
                                }
                              },
                            ),
                          ),
                          const Divider(),
                          ListTile(
                            leading: const Icon(
                              Icons.calendar_today,
                            ),
                            title: Text(
                              langdata.getValue(route: ['calendar']),
                            ),
                            trailing: Checkbox(
                              value: calendar,
                              activeColor: const Color(0xFF163564),
                              onChanged: (bool? value) {
                                if (context.mounted) {
                                  setState(() {
                                    calendar = value ?? false;
                                  });
                                }
                              },
                            ),
                          ),
                          const Divider(),
                        ],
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
                savePermission(
                  context,
                  widget.changeLang,
                  loadPermission,
                  companyData['id'].toString(),
                  project,
                  worker,
                  booking,
                  budget,
                  payment,
                  documents,
                  chat,
                  calendar,
                  langdata.getValue(route: ['saved']),
                  langdata.getValue(route: ['permissions_saved']),
                  userIdFinal,
                );
              },
              child: Text(
                langdata.getValue(route: ['saved']),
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
        screenRoute: const ['permissions'],
        builder: (c, langdata) => Scaffold(
          appBar: AppBar(
            backgroundColor:
                loading ? Colors.transparent : const Color(0xFF163564),
            title: Text(
              nameFinal,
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
                        children: [
                          ListTile(
                            leading: const Icon(
                              Icons.architecture,
                            ),
                            title: Text(
                              langdata.getValue(route: ['project']),
                            ),
                            trailing: Checkbox(
                              value: project,
                              activeColor: const Color(0xFF163564),
                              onChanged: (bool? value) {
                                if (context.mounted) {
                                  setState(() {
                                    project = value ?? false;
                                  });
                                }
                              },
                            ),
                          ),
                          const Divider(),
                          ListTile(
                            leading: const Icon(
                              Icons.person,
                            ),
                            title: Text(
                              langdata.getValue(route: ['workers']),
                            ),
                            trailing: Checkbox(
                              value: worker,
                              activeColor: const Color(0xFF163564),
                              onChanged: (bool? value) {
                                if (context.mounted) {
                                  setState(() {
                                    worker = value ?? false;
                                  });
                                }
                              },
                            ),
                          ),
                          const Divider(),
                          ListTile(
                            leading: const Icon(
                              Icons.work,
                            ),
                            title: Text(
                              langdata.getValue(route: ['booking_job']),
                            ),
                            trailing: Checkbox(
                              value: booking,
                              activeColor: const Color(0xFF163564),
                              onChanged: (bool? value) {
                                if (context.mounted) {
                                  setState(() {
                                    booking = value ?? false;
                                  });
                                }
                              },
                            ),
                          ),
                          const Divider(),
                          ListTile(
                            leading: const Icon(
                              Icons.description_outlined,
                            ),
                            title: Text(
                              langdata.getValue(route: ['budget']),
                            ),
                            trailing: Checkbox(
                              value: budget,
                              activeColor: const Color(0xFF163564),
                              onChanged: (bool? value) {
                                if (context.mounted) {
                                  setState(() {
                                    budget = value ?? false;
                                  });
                                }
                              },
                            ),
                          ),
                          const Divider(),
                          ListTile(
                            leading: const Icon(
                              Icons.monetization_on,
                            ),
                            title: Text(
                              langdata.getValue(route: ['payment_information']),
                            ),
                            trailing: Checkbox(
                              value: payment,
                              activeColor: const Color(0xFF163564),
                              onChanged: (bool? value) {
                                if (context.mounted) {
                                  setState(() {
                                    payment = value ?? false;
                                  });
                                }
                              },
                            ),
                          ),
                          const Divider(),
                          ListTile(
                            leading: const Icon(
                              Icons.folder,
                            ),
                            title: Text(
                              langdata.getValue(route: ['documents']),
                            ),
                            trailing: Checkbox(
                              value: documents,
                              activeColor: const Color(0xFF163564),
                              onChanged: (bool? value) {
                                if (context.mounted) {
                                  setState(() {
                                    documents = value ?? false;
                                  });
                                }
                              },
                            ),
                          ),
                          const Divider(),
                          ListTile(
                            leading: const Icon(
                              Icons.chat,
                            ),
                            title: Text(
                              langdata.getValue(route: ['chat']),
                            ),
                            trailing: Checkbox(
                              value: chat,
                              activeColor: const Color(0xFF163564),
                              onChanged: (bool? value) {
                                if (context.mounted) {
                                  setState(() {
                                    chat = value ?? false;
                                  });
                                }
                              },
                            ),
                          ),
                          const Divider(),
                          ListTile(
                            leading: const Icon(
                              Icons.calendar_today,
                            ),
                            title: Text(
                              langdata.getValue(route: ['calendar']),
                            ),
                            trailing: Checkbox(
                              value: calendar,
                              activeColor: const Color(0xFF163564),
                              onChanged: (bool? value) {
                                if (context.mounted) {
                                  setState(() {
                                    calendar = value ?? false;
                                  });
                                }
                              },
                            ),
                          ),
                          const Divider(),
                        ],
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
              savePermission(
                context,
                widget.changeLang,
                loadPermission,
                companyData['id'].toString(),
                project,
                worker,
                booking,
                budget,
                payment,
                documents,
                chat,
                calendar,
                langdata.getValue(route: ['saved']),
                langdata.getValue(route: ['permissions_saved']),
                userIdFinal,
              );
            },
            child: Text(
              langdata.getValue(route: ['saved']),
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
