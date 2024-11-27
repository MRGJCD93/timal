import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:onesignal_flutter/onesignal_flutter.dart';
import 'package:pocketbase/pocketbase.dart';
import 'package:quickalert/models/quickalert_type.dart';
import 'package:quickalert/widgets/quickalert_dialog.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timal/pages/home/functions/utils.dart';
import 'package:timal/pages/login/login.dart';

final pb = PocketBase("https://api.timaljob.com");

Future<void> closeSession(
  BuildContext context,
  void Function(String) changeLang,
) async {
  final SharedPreferences prefs = await SharedPreferences.getInstance();
  await prefs.setBool('loginpage', false);
  await prefs.remove('token');
  await prefs.remove('model');
  await prefs.remove('email');
  pb.authStore.clear();

  if (!kIsWeb) {
    await OneSignal.logout();
  }

  Navigator.pushAndRemoveUntil(
    // ignore: use_build_context_synchronously
    context,
    MaterialPageRoute(
      builder: (context) => LoginPage(
        changeLang: changeLang,
      ),
    ),
    (Route<dynamic> route) => false,
  );
}

Future<Map<String, dynamic>> getLastProjects(
  BuildContext context,
  void Function(String) changeLang,
) async {
  Map<String, dynamic> projectsArray = {
    'data': [],
    'description': '0',
    'totals': '0',
    'pending': '0',
    'completed': '0',
    'active': '0',
    'name': '',
  };
  try {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final String? model = prefs.getString('model');
    final String? token = prefs.getString('token');

    pb.authStore.save(
      token.toString(),
      model.toString(),
    );

    if (!pb.authStore.isValid) {
      if (!context.mounted) {
        return projectsArray;
      }
      closeSession(
        context,
        changeLang,
      );
      return projectsArray;
    }

    final resultList = await pb.collection('projects').getList(
          page: 1,
          perPage: 25,
          filter: 'company.user = "$model" && status != 0',
          sort: '-created',
          expand: 'company, company.user',
        );

    if (resultList.totalItems > 0) {
      int totals = 0;
      int pending = 0;
      int completed = 0;
      int active = 0;
      final companyUser = resultList.items[0].toJson();
      for (var i = 0; i < resultList.items.length; i++) {
        dynamic foruser = resultList.items[i].toJson();
        // print(foruser);
        if (foruser['status'] == 0) {
          //delete
          totals += 1;
        } else if (foruser['status'] == 1) {
          //active
          totals += 1;
          active += 1;
        } else if (foruser['status'] == 2) {
          //pending
          totals += 1;
          pending += 1;
        } else if (foruser['status'] == 3) {
          //complete
          totals += 1;
          completed += 1;
        } else if (foruser['status'] == 4) {
          //cancelled
          totals += 1;
        }
      }
      projectsArray['totals'] = totals.toString();
      projectsArray['pending'] = pending.toString();
      projectsArray['completed'] = completed.toString();
      projectsArray['active'] = active.toString();
      projectsArray['name'] =
          '${capitalizeFirstLetter(companyUser['expand']['company']['expand']['user']['name'])} ${capitalizeFirstLetter(companyUser['expand']['company']['expand']['user']['lastname'])}';
      projectsArray['data'] = resultList.items;
      projectsArray['description'] = 'company';

      return projectsArray;
    } else {
      /* final resultListEm = await pb.collection('workers_project').getList(
            page: 1,
            perPage: 50,
            filter: 'user = "$model"',
            expand: 'project, user',
            sort: '-created',
          );
      if (resultListEm.totalItems > 0) {
        int totals = 0;
        int pending = 0;
        int completed = 0;
        int active = 0;
        final user = resultListEm.items[0].toJson();
        for (var i = 0; i < resultListEm.items.length; i++) {
          dynamic foruser = resultListEm.items[i].toJson();
          if (foruser['expand']['project']['status'] == 0) {
            //delete
            totals += 1;
          } else if (foruser['expand']['project']['status'] == 1) {
            //active
            totals += 1;
            active += 1;
          } else if (foruser['expand']['project']['status'] == 2) {
            //pending
            totals += 1;
            pending += 1;
          } else if (foruser['expand']['project']['status'] == 3) {
            //complete
            totals += 1;
            completed += 1;
          } else if (foruser['expand']['project']['status'] == 4) {
            //cancelled
            totals += 1;
          }
        }
        projectsArray['totals'] = totals.toString();
        projectsArray['pending'] = pending.toString();
        projectsArray['completed'] = completed.toString();
        projectsArray['active'] = active.toString();
        projectsArray['name'] =
            '${capitalizeFirstLetter(user['expand']['user']['name'])} ${capitalizeFirstLetter(user['expand']['user']['lastname'])}';
        projectsArray['data'] = resultListEm.items;
        projectsArray['description'] = 'employee';
 */
      return projectsArray;
    }
  } catch (e) {
    QuickAlert.show(
      // ignore: use_build_context_synchronously
      context: context,
      width: kIsWeb ? 500 : double.infinity,
      type: QuickAlertType.error,
      title: "Error",
      text: e.toString(),
      confirmBtnText: 'OK',
      confirmBtnTextStyle: const TextStyle(
        color: Colors.white,
      ),
      confirmBtnColor: const Color(0xFF163564),
    );
    projectsArray['data'] = [];
    projectsArray['description'] = 'error';

    return projectsArray;
  }
}

Future<Map<String, dynamic>> getLastProjectsByWorker(
  BuildContext context,
  void Function(String) changeLang,
) async {
  Map<String, dynamic> projectsArray = {
    'data': [],
    'description': '0',
    'totals': '0',
    'pending': '0',
    'completed': '0',
    'active': '0',
    'name': '',
  };
  try {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final String? model = prefs.getString('model');
    final String? token = prefs.getString('token');

    pb.authStore.save(
      token.toString(),
      model.toString(),
    );

    if (!pb.authStore.isValid) {
      if (!context.mounted) {
        return projectsArray;
      }
      closeSession(
        context,
        changeLang,
      );
      return projectsArray;
    }

    final resultList = await pb.collection('workers').getList(
          page: 1,
          perPage: 25,
          filter: 'user = "$model" && selected = true && user != ""',
          sort: '-created',
          expand: 'project, project.company, user',
        );

    if (resultList.totalItems > 0) {
      int totals = 0;
      int pending = 0;
      int completed = 0;
      int active = 0;
      final companyUser = resultList.items[0].toJson();
      for (var i = 0; i < resultList.items.length; i++) {
        dynamic foruser = resultList.items[i].toJson();
        if (foruser['expand']['project']['status'] == 0) {
          //delete
          totals += 1;
        } else if (foruser['expand']['project']['status'] == 1) {
          //active
          totals += 1;
          active += 1;
        } else if (foruser['expand']['project']['status'] == 2) {
          //pending
          totals += 1;
          pending += 1;
        } else if (foruser['expand']['project']['status'] == 3) {
          //complete
          totals += 1;
          completed += 1;
        } else if (foruser['expand']['project']['status'] == 4) {
          //cancelled
          totals += 1;
        }
      }
      projectsArray['totals'] = totals.toString();
      projectsArray['pending'] = pending.toString();
      projectsArray['completed'] = completed.toString();
      projectsArray['active'] = active.toString();
      projectsArray['name'] =
          '${capitalizeFirstLetter(companyUser['expand']['user']['name'])} ${capitalizeFirstLetter(companyUser['expand']['user']['lastname'])}';
      projectsArray['data'] = resultList.items;
      projectsArray['description'] = 'employee';

      return projectsArray;
    } else {
      return projectsArray;
    }
  } catch (e) {
    QuickAlert.show(
      // ignore: use_build_context_synchronously
      context: context,
      width: kIsWeb ? 500 : double.infinity,
      type: QuickAlertType.error,
      title: "Error",
      text: e.toString(),
      confirmBtnText: 'OK',
      confirmBtnTextStyle: const TextStyle(
        color: Colors.white,
      ),
      confirmBtnColor: const Color(0xFF163564),
    );
    projectsArray['data'] = [];
    projectsArray['description'] = 'error';

    return projectsArray;
  }
}
