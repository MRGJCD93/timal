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

Future<List<dynamic>> getWorkersAvailable(
  BuildContext context,
  void Function(String) changeLang,
  String projectId,
) async {
  List<dynamic> response = [];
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
        return response;
      }
      closeSession(
        context,
        changeLang,
      );
      return response;
    }

    final resultList = await pb.collection('workers').getList(
          page: 1,
          perPage: 500,
          filter: 'project = "$projectId" && selected = true && user != ""',
          expand: 'user',
        );

    if (resultList.items.isNotEmpty) {
      response = resultList.items;
      return response;
    } else {
      return response;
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
    return response;
  }
}

Future<void> saveNewBookingJob(
  BuildContext context,
  void Function(String) changeLang,
  String projectId,
  String name,
  String description,
  String date,
  String hour,
  String user,
  String title,
  String subtitle,
  String companyId,
  String emailUser,
) async {
  final SharedPreferences prefs = await SharedPreferences.getInstance();
  final String? model = prefs.getString('model');
  final String? token = prefs.getString('token');

  pb.authStore.save(
    token.toString(),
    model.toString(),
  );

  if (!pb.authStore.isValid) {
    if (context.mounted) {
      closeSession(
        context,
        changeLang,
      );
    }
  }
  try {
    await pb.collection('booking_job').create(body: {
      "user": user,
      "job": name,
      "description": description,
      "date": date,
      "hour": hour,
      "project": projectId
    });

    await pb.collection('notifications').create(body: {
      "user": user,
      "type": 'job',
      "view": false,
      "ref": projectId,
      "project": projectId,
      "company": companyId,
    });

    await sendNotificationPush([emailUser]);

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

Future<List<dynamic>> getBookingJob(
  BuildContext context,
  void Function(String) changeLang,
  String projectId,
  String userType,
  int page,
  int perPage,
) async {
  dynamic response = [
    [],
    0,
  ];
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
        return response;
      }
      closeSession(
        context,
        changeLang,
      );
      return response;
    }

    if (userType == 'company') {
      final resultList = await pb.collection('booking_job_img').getList(
            page: page,
            perPage: perPage,
            filter: 'project = "$projectId" && user != ""',
            sort: '-created',
            expand: 'user',
          );

      if (resultList.items.isNotEmpty) {
        response = [
          resultList.items,
          resultList.totalItems,
        ];
        return response;
      } else {
        return response;
      }
    } else {
      final resultList = await pb.collection('booking_job_img').getList(
            page: page,
            perPage: perPage,
            filter: 'project = "$projectId" && user = "$model"',
            sort: '-created',
            expand: 'user',
          );

      if (resultList.items.isNotEmpty) {
        response = [
          resultList.items,
          resultList.totalItems,
        ];
        return response;
      } else {
        return response;
      }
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
    return response;
  }
}

Future<void> updateBookingJob(
  BuildContext context,
  void Function(String) changeLang,
  String projectId,
  String name,
  String description,
  String date,
  String hour,
  String user,
  String title,
  String subtitle,
  String id,
) async {
  final SharedPreferences prefs = await SharedPreferences.getInstance();
  final String? model = prefs.getString('model');
  final String? token = prefs.getString('token');

  pb.authStore.save(
    token.toString(),
    model.toString(),
  );

  if (!pb.authStore.isValid) {
    if (context.mounted) {
      closeSession(
        context,
        changeLang,
      );
    }
  }
  try {
    await pb.collection('booking_job').update(id, body: {
      "user": user,
      "job": name,
      "description": description,
      "date": date,
      "hour": hour,
      "project": projectId
    });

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

Future<void> deleteBookingJob(
  BuildContext context,
  void Function(String) changeLang,
  Future<void> Function() initload,
  String question,
  String title,
  String subtitle,
  String yes,
  String no,
  String bookingId,
) async {
  final SharedPreferences prefs = await SharedPreferences.getInstance();
  final String? model = prefs.getString('model');
  final String? token = prefs.getString('token');

  pb.authStore.save(
    token.toString(),
    model.toString(),
  );

  if (!pb.authStore.isValid) {
    if (context.mounted) {
      closeSession(
        context,
        changeLang,
      );
    }
  }
  try {
    QuickAlert.show(
      // ignore: use_build_context_synchronously
      context: context,
      width: kIsWeb ? 500 : double.infinity,
      type: QuickAlertType.confirm,
      title: question,
      confirmBtnText: yes,
      cancelBtnText: no,
      confirmBtnColor: Colors.red,
      onConfirmBtnTap: () async {
        await pb.collection('booking_job').delete(bookingId);
        await initload();
        // ignore: use_build_context_synchronously
        Navigator.pop(context);
        // ignore: use_build_context_synchronously
        Navigator.pop(context);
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
      },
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
        "en": "New job",
        "es": "Nuevo trabajo",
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
