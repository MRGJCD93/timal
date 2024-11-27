// ignore_for_file: depend_on_referenced_packages

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:http_parser/http_parser.dart';
import 'package:onesignal_flutter/onesignal_flutter.dart';
import 'package:pocketbase/pocketbase.dart';
import 'package:quickalert/models/quickalert_type.dart';
import 'package:quickalert/widgets/quickalert_dialog.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timal/pages/login/login.dart';
import 'package:http/http.dart' as http;
import 'package:image/image.dart' as img;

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

Future<Map<String, dynamic>> getProjectDataById(
  BuildContext context,
  void Function(String) changeLang,
  String projectId,
) async {
  Map<String, dynamic> projectRes = {};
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
        return projectRes;
      }
      closeSession(
        context,
        changeLang,
      );
      return projectRes;
    }

    final record = await pb.collection('projects').getOne(
          projectId,
        );

    projectRes = record.toJson();

    return projectRes;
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
    return projectRes;
  }
}

Future<void> updateProjectDB(
  BuildContext context,
  void Function(String) changeLang,
  String title,
  String subtitle,
  String? mimeType,
  String? imageName,
  dynamic imageBytes,
  String name,
  String description,
  String address,
  String client,
  int status,
  String proyectId,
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
      closeSession(context, changeLang);
    }
  }

  try {
    final body = <String, dynamic>{
      "name": name,
      "description": description,
      "address": address,
      "client": client,
      "status": status
    };

    if (mimeType == '') {
      await pb.collection('projects').update(proyectId, body: body);
    } else {
      final originalImage = img.decodeImage(imageBytes);
      late List<int> compressedBytes;

      if (originalImage != null) {
        var resizedImage = originalImage;
        if (originalImage.width > 800) {
          resizedImage = img.copyResize(originalImage, width: 800);
        }

        compressedBytes = img.encodeJpg(resizedImage, quality: 85);
      } else {
        compressedBytes = imageBytes;
      }

      await pb.collection('projects').update(
        proyectId,
        body: body,
        files: [
          http.MultipartFile.fromBytes(
            'img',
            compressedBytes,
            filename: imageName,
            contentType: MediaType.parse(mimeType.toString()),
          ),
        ],
      );
    }

    QuickAlert.show(
      // ignore: use_build_context_synchronously
      context: context,
      width: kIsWeb ? 500 : double.infinity,
      type: QuickAlertType.success,
      title: title,
      text: subtitle,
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

Future<void> savePaymentInformationProject(
  BuildContext context,
  void Function(String) changeLang,
  Future<void> Function() initload,
  String projectId,
  String name,
  String account,
  String amount,
  String title,
  String subtitle,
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
    final resultList = await pb.collection('payment_information').getList(
          page: 1,
          perPage: 1,
          filter: 'project = "$projectId"',
        );
    if (resultList.items.isEmpty) {
      await pb.collection('payment_information').create(body: {
        "name": name,
        "account": account,
        "amount": amount,
        "project": projectId,
      });
    } else {
      dynamic datares = resultList.items[0].toJson();
      await pb.collection('payment_information').update(datares['id'], body: {
        "name": name,
        "account": account,
        "amount": amount,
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

Future<Map<String, dynamic>> getPermission(
  BuildContext context,
  void Function(String) changeLang,
  String companyId,
) async {
  Map<String, dynamic> response = {};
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
          filter: 'company = "$companyId" && user = "$model"',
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
