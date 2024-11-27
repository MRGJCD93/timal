// ignore_for_file: use_build_context_synchronously

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:onesignal_flutter/onesignal_flutter.dart';
import 'package:pocketbase/pocketbase.dart';
import 'package:quickalert/models/quickalert_type.dart';
import 'package:quickalert/widgets/quickalert_dialog.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timal/pages/booking_job/booking_job.dart';
import 'package:timal/pages/chat/chat.dart';
import 'package:timal/pages/login/login.dart';
import 'package:timal/pages/project_options/project_options.dart';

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
    context,
    MaterialPageRoute(
      builder: (context) => LoginPage(
        changeLang: changeLang,
      ),
    ),
    (Route<dynamic> route) => false,
  );
}

Future<dynamic> getNotifications(
  BuildContext context,
  void Function(String) changeLang,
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

    final resultList = await pb.collection('notifications').getList(
          page: page,
          perPage: perPage,
          filter: 'user = "$model"',
          sort: '-created',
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
  } catch (e) {
    QuickAlert.show(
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

Future<void> goToNotification(
  BuildContext context,
  void Function(String) changeLang,
  void Function(int) mobileRouter,
  String type,
  bool view,
  String ref,
  String user,
  String id,
  String projectId,
  String companyId,
  void Function() loadint,
) async {
  try {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString('projectId', projectId);
    await prefs.setString('companyId', companyId);
    final String? model = prefs.getString('model');
    final String? token = prefs.getString('token');

    pb.authStore.save(
      token.toString(),
      model.toString(),
    );
    if (!view) {
      await pb.collection('notifications').update(id, body: {
        "view": true,
      });
    }
    if (type == 'project') {
      var screenWidth = MediaQuery.of(context).size.width;
      if (screenWidth > 600 && kIsWeb) {
        mobileRouter(12);
      } else {
        if (context.mounted) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => ProjectOptionsPage(
                changeLang: changeLang,
                mobileRouter: mobileRouter,
              ),
            ),
          ).then((value) {
            // Ejecuta la función al regresar
            loadint();
          });
        }
      }
    } else if (type == 'job') {
      var screenWidth = MediaQuery.of(context).size.width;
      if (screenWidth > 600 && kIsWeb) {
        mobileRouter(14);
      } else {
        if (context.mounted) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => BookingJobPage(
                changeLang: changeLang,
                mobileRouter: mobileRouter,
              ),
            ),
          ).then((value) {
            // Ejecuta la función al regresar
            loadint();
          });
        }
      }
    } else if (type == 'chat') {
      var screenWidth = MediaQuery.of(context).size.width;
      if (screenWidth > 600 && kIsWeb) {
        mobileRouter(17);
      } else {
        if (context.mounted) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => ChatPage(
                changeLang: changeLang,
                mobileRouter: mobileRouter,
              ),
            ),
          ).then((value) {
            // Ejecuta la función al regresar
            loadint();
          });
        }
      }
    }
  } catch (e) {
    QuickAlert.show(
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
