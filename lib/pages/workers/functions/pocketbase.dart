// ignore_for_file: depend_on_referenced_packages

import 'dart:convert';

import 'package:fetch_client/fetch_client.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:onesignal_flutter/onesignal_flutter.dart';
import 'package:pocketbase/pocketbase.dart';
import 'package:quickalert/models/quickalert_type.dart';
import 'package:quickalert/widgets/quickalert_dialog.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timal/pages/login/login.dart';
import 'package:http/http.dart' as http;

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
    final resultList = await pb.collection('selected_workers').getList(
          page: page,
          perPage: perPage,
          filter: 'company_id = "$companyId" && project = "$projectId"',
          sort: '-id',
        );

    if (resultList.items.isNotEmpty) {
      for (var i = 0; i < resultList.items.length; i++) {
        dynamic item = resultList.items[i].toJson();
        /* final wList = await pb.collection('workers').getList(
              page: 1,
              perPage: 1,
              filter: 'user = "${item['id']}" && project = "$projectId"',
            );
        if (wList.items.isNotEmpty) {
          dynamic witem = wList.items[0].toJson(); */
        Map<String, dynamic> user = {
          "name": item['name'],
          "userId": item['id_user'],
          "workerId": item['id_worker'],
          "project": projectId,
          "userType": item['type'],
          "companyId": companyId,
          "selected": item['selected'] == 1 ? true : false,
          "totalItems": resultList.totalItems,
          'email': item['email'],
        };
        result.add(user);
        /* } else {
          Map<String, dynamic> user = {
            "name": "${item['name']} ${item['lastname']}",
            "userId": item['id'],
            "workerId": "",
            "project": projectId,
            "userType": item['type'],
            "companyId": companyId,
            "selected": false,
            "totalItems": resultList.totalItems,
            'email': item['email'],
          };
          result.add(user);
        } */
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
  String companyId,
  List<String> userListEmail, {
  bool change = false,
}) async {
  try {
    List<String> usersEmail = [];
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
        usersEmail.add(userListEmail[i]);
      }
    }
    await initload();
    await sendNotificationPush(usersEmail);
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
    final resultList = await pb.collection('selected_workers').getList(
          page: 1,
          perPage: 25,
          filter:
              '(name ~ "$search") && company_id = "$companyId" && project = "$projectId"',
          sort: '-id',
        );

    if (resultList.items.isNotEmpty) {
      for (var i = 0; i < resultList.items.length; i++) {
        dynamic item = resultList.items[i].toJson();
        /* final wList = await pb.collection('workers').getList(
              page: 1,
              perPage: 1,
              filter: 'user = "${item['id']}" && project = "$projectId"',
            );
        if (wList.items.isNotEmpty) {
          dynamic witem = wList.items[0].toJson(); */
        Map<String, dynamic> user = {
          "name": item['name'],
          "userId": item['id_user'],
          "workerId": item['id_worker'],
          "project": projectId,
          "userType": item['type'],
          "companyId": companyId,
          "selected": item['selected'] == 1 ? true : false,
          "totalItems": resultList.totalItems,
          'email': item['email'],
        };
        result.add(user);
        /* } else {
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
        } */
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

Future<void> sendNotificationPush(
  List<String> usersId,
) async {
  try {
    final client = kIsWeb ? FetchClient(mode: RequestMode.cors) : http.Client();

    var headers = {
      'Content-Type': 'application/json',
      'Authorization': 'Basic YjFhYWIxZDYtNjRmMy00M2EzLTllNDgtOWY3ZjgyN2U2NmU2',
    };

    var body = json.encode({
      "app_id": "04ef23fb-cbf2-48c9-b5f2-19a9512a59e1",
      "include_external_user_ids": usersId,
      "contents": {
        "en": "You have been added to a new project",
        "es": "Haz sido añadido a un nuevo proyecto",
      },
      "channel_for_external_user_ids": "push"
    });

    var response = await client.post(
      Uri.parse('https://onesignal.com/api/v1/notifications'),
      headers: headers,
      body: body,
    );

    if (response.statusCode == 200) {
      if (kDebugMode) {
        print('Notificación enviada exitosamente');
      }
    } else {
      if (kDebugMode) {
        print('Error al enviar notificación: ${response.reasonPhrase}');
      }
    }

    client.close();
  } catch (e) {
    if (kDebugMode) {
      print('Error en sendNotificationPush: $e');
    }
  }
}
