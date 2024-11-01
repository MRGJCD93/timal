import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:pocketbase/pocketbase.dart';
import 'package:quickalert/models/quickalert_type.dart';
import 'package:quickalert/widgets/quickalert_dialog.dart';
import 'package:shared_preferences/shared_preferences.dart';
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

Future<List<dynamic>> getCompanyUsers(
  BuildContext context,
  void Function(String) changeLang,
  String companyId,
  String projectId,
  int page,
  int perPage,
) async {
  List<dynamic> result = [];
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
        return result;
      }
      closeSession(
        context,
        changeLang,
      );
      return result;
    }

    // fetch a paginated records list
    final resultList = await pb.collection('users').getList(
          page: page,
          perPage: perPage,
          filter: 'company_id = "$companyId"',
          sort: '-created',
        );

    if (resultList.items.isNotEmpty) {
      for (var i = 0; i < resultList.items.length; i++) {
        dynamic item = resultList.items[i].toJson();
        final wList = await pb.collection('workers').getList(
              page: 1,
              perPage: 1,
              filter: 'user = "${item['id']}" && project = "$projectId"',
            );
        if (wList.items.isNotEmpty) {
          dynamic witem = wList.items[0].toJson();
          Map<String, dynamic> user = {
            "name": "${item['name']} ${item['lastname']}",
            "userId": item['id'],
            "workerId": witem['id'],
            "project": projectId,
            "userType": item['type'],
            "companyId": companyId,
            "selected": witem['selected'],
            "totalItems": resultList.totalItems,
          };
          result.add(user);
        } else {
          Map<String, dynamic> user = {
            "name": "${item['name']} ${item['lastname']}",
            "userId": item['id'],
            "workerId": "",
            "project": projectId,
            "userType": item['type'],
            "companyId": companyId,
            "selected": false,
            "totalItems": resultList.totalItems,
          };
          result.add(user);
        }
      }
      return result;
    } else {
      return result;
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
    return result;
  }
}

Future<void> saveWorkers(
  BuildContext context,
  void Function(String) changeLang,
  Future<void> Function() initload,
  List<bool> userListState,
  List<bool> userListStateInit,
  List<String> userListStateId,
  List<String> userListStateWorkerId,
  String title,
  String subtitle,
  String projectId,
  String companyId, {
  bool change = false,
}) async {
  try {
    for (var i = 0; i < userListStateInit.length; i++) {
      if (userListStateInit[i] != userListState[i]) {
        if (userListStateWorkerId[i].isEmpty) {
          await pb.collection('workers').create(body: {
            "user": userListStateId[i],
            "project": projectId,
            "selected": true
          });
        } else {
          pb.collection('workers').update(userListStateWorkerId[i], body: {
            "selected": userListState[i],
          });
          userListStateInit[i] = userListState[i];
        }
        if (userListState[i]) {
          await pb.collection('notifications').create(body: {
            "user": userListStateId[i],
            "type": 'project',
            "view": false,
            "ref": projectId,
            "project": projectId,
            "company": companyId,
          });
        }
      }
    }
    await initload();
    QuickAlert.show(
      // ignore: use_build_context_synchronously
      context: context,
      width: kIsWeb ? 500 : double.infinity,
      type: QuickAlertType.success,
      title: title,
      text: subtitle,
      showConfirmBtn: false,
      confirmBtnText: 'OK',
      confirmBtnTextStyle: const TextStyle(
        color: Colors.white,
      ),
      confirmBtnColor: const Color(0xFF163564),
    );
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
  }
}

Future<List<dynamic>> getCompanyUsersSearch(
  BuildContext context,
  void Function(String) changeLang,
  String companyId,
  String projectId,
  String search,
) async {
  List<dynamic> result = [];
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
        return result;
      }
      closeSession(
        context,
        changeLang,
      );
      return result;
    }

    // fetch a paginated records list
    final resultList = await pb.collection('users').getList(
          page: 1,
          perPage: 25,
          filter:
              '(name ~ "$search" || lastname ~ "$search") && company_id = "$companyId"',
          sort: '-created',
        );

    if (resultList.items.isNotEmpty) {
      for (var i = 0; i < resultList.items.length; i++) {
        dynamic item = resultList.items[i].toJson();
        final wList = await pb.collection('workers').getList(
              page: 1,
              perPage: 1,
              filter: 'user = "${item['id']}" && project = "$projectId"',
            );
        if (wList.items.isNotEmpty) {
          dynamic witem = wList.items[0].toJson();
          Map<String, dynamic> user = {
            "name": "${item['name']} ${item['lastname']}",
            "userId": item['id'],
            "workerId": witem['id'],
            "project": projectId,
            "userType": item['type'],
            "companyId": companyId,
            "selected": witem['selected'],
            "totalItems": resultList.totalItems,
          };
          result.add(user);
        } else {
          Map<String, dynamic> user = {
            "name": "${item['name']} ${item['lastname']}",
            "userId": item['id'],
            "workerId": "",
            "project": projectId,
            "userType": item['type'],
            "companyId": companyId,
            "selected": false,
            "totalItems": resultList.totalItems,
          };
          result.add(user);
        }
      }
      return result;
    } else {
      return result;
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
    return result;
  }
}
