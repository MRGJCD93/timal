import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:onesignal_flutter/onesignal_flutter.dart';
import 'package:pocketbase/pocketbase.dart';
import 'package:quickalert/models/quickalert_type.dart';
import 'package:quickalert/widgets/quickalert_dialog.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timal/pages/login/login.dart';
import 'package:timal/pages/projects/functions/utils.dart';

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

Future<List<dynamic>> getCompanyWorkers(
  BuildContext context,
  void Function(String) changeLang,
  String companyId,
  int page,
  int perPage,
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

    final resultList = await pb.collection('users').getList(
          page: page,
          perPage: perPage,
          filter: 'company_id = "$companyId"',
        );

    if (resultList.totalItems > 0) {
      for (var i = 0; i < resultList.items.length; i++) {
        var dataItem = resultList.items[i].toJson();
        final resulPic = await pb.collection('user_pic').getList(
              page: 1,
              perPage: 1,
              filter: 'user = "${dataItem['id']}"',
            );
        String pic = '';
        if (resulPic.items.isNotEmpty) {
          dynamic picData = resulPic.items[0].toJson();
          pic =
              'https://api.timaljob.com/api/files/${picData['collectionId']}/${picData['id']}/${picData['img']}';
        } else {
          pic = 'none';
        }
        Map<String, dynamic> userArray = {
          'name':
              '${capitalizeFirstLetter(dataItem['name'])} ${capitalizeFirstLetter(dataItem['lastname'])}',
          'id': dataItem['id'],
          'pic': pic,
          'phone': dataItem['phone'],
          'totalItems': resultList.totalItems,
        };
        response.add(userArray);
      }
    }

    return response;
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

Future<void> deleteUser(
  BuildContext context,
  void Function(String) changeLang,
  Future<void> Function() initload,
  String question,
  String title,
  String subtitle,
  String yes,
  String no,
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
        await pb.collection('users').delete(userId);
        await initload();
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

Future<List<dynamic>> getCompanyWorkersSearch(
  BuildContext context,
  void Function(String) changeLang,
  String companyId,
  String search,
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

    final resultList = await pb.collection('users').getList(
          page: 1,
          perPage: 25,
          filter:
              '(name ~ "$search" || lastname ~ "$search") && company_id = "$companyId"',
        );

    if (resultList.totalItems > 0) {
      for (var i = 0; i < resultList.items.length; i++) {
        var dataItem = resultList.items[i].toJson();
        final resulPic = await pb.collection('user_pic').getList(
              page: 1,
              perPage: 1,
              filter: 'user = "${dataItem['id']}"',
            );
        String pic = '';
        if (resulPic.items.isNotEmpty) {
          dynamic picData = resulPic.items[0].toJson();
          pic =
              'https://api.timaljob.com/api/files/${picData['collectionId']}/${picData['id']}/${picData['img']}';
        } else {
          pic = 'none';
        }
        Map<String, dynamic> userArray = {
          'name':
              '${capitalizeFirstLetter(dataItem['name'])} ${capitalizeFirstLetter(dataItem['lastname'])}',
          'id': dataItem['id'],
          'pic': pic,
          'phone': dataItem['phone'],
          'totalItems': resultList.totalItems,
        };
        response.add(userArray);
      }
    }

    return response;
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
