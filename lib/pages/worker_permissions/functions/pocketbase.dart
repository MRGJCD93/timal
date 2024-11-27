import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:onesignal_flutter/onesignal_flutter.dart';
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

Future<void> savePermission(
  BuildContext context,
  void Function(String) changeLang,
  Future<void> Function() initload,
  String companyId,
  bool project,
  bool worker,
  bool booking,
  bool budget,
  bool payment,
  bool documents,
  bool chat,
  bool calendar,
  String title,
  String subtitle,
  String userId,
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
    final resultList = await pb.collection('worker_permissions').getList(
          page: 1,
          perPage: 1,
          filter: 'company = "$companyId" && user = "$userId"',
        );
    if (resultList.items.isEmpty) {
      await pb.collection('worker_permissions').create(body: {
        "user": userId,
        "company": companyId,
        "project": project,
        "worker": worker,
        "booking": booking,
        "budget": budget,
        "payment": payment,
        "documents": documents,
        "chat": chat,
        "calendar": calendar,
      });
    } else {
      dynamic datares = resultList.items[0].toJson();
      await pb.collection('worker_permissions').update(datares['id'], body: {
        "user": userId,
        "company": companyId,
        "project": project,
        "worker": worker,
        "booking": booking,
        "budget": budget,
        "payment": payment,
        "documents": documents,
        "chat": chat,
        "calendar": calendar,
      });
    }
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

Future<dynamic> getPermission(
  BuildContext context,
  void Function(String) changeLang,
  String companyId,
  String userId,
) async {
  dynamic response = [];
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

    final resultListFirst = await pb.collection('worker_permissions').getList(
          page: 1,
          perPage: 1,
          filter: 'company = "$companyId" && user = "$userId"',
        );

    if (resultListFirst.items.isNotEmpty) {
      response = resultListFirst.items[0].toJson();
      return response;
    } else {
      final resultList = await pb.collection('permissions').getList(
            page: 1,
            perPage: 1,
            filter: 'company = "$companyId"',
          );

      if (resultList.items.isNotEmpty) {
        response = resultList.items[0].toJson();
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
