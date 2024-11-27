// ignore_for_file: depend_on_referenced_packages, unnecessary_null_comparison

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

Future<void> saveNewFolder(
  BuildContext context,
  void Function(String) changeLang,
  String rootDocument,
  String beforeDocument,
  String projectId,
  String name,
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
    final body = <String, dynamic>{
      "root": rootDocument,
      "before": beforeDocument,
      "type": "folder",
      "name": name,
      "project": projectId,
      "user": model
    };

    await pb.collection('documents').create(
          body: body,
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

Future<void> saveNewFile(
  BuildContext context,
  void Function(String) changeLang,
  dynamic fileBytes,
  String fileName,
  String? mimeType,
  String rootDocument,
  String beforeDocument,
  String projectId,
  String name,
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
    await pb.collection('documents').create(
      body: {
        "root": rootDocument,
        "before": beforeDocument,
        "type": "file",
        "name": name,
        "project": projectId,
        "user": model
      },
      files: [
        http.MultipartFile.fromBytes(
          'file',
          fileBytes,
          filename: fileName,
          contentType: mimeType != null ? MediaType.parse(mimeType) : null,
        ),
      ],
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

Future<dynamic> getDocuments(
    BuildContext context,
    void Function(String) changeLang,
    String projectId,
    String rootDocument) async {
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

    final resultList = await pb.collection('documents').getList(
          page: 1,
          perPage: 500,
          filter: 'project = "$projectId" && root = "$rootDocument"',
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

Future<void> editNameDocuments(
  BuildContext context,
  void Function(String) changeLang,
  String name,
  String documentId,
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
    final body = <String, dynamic>{
      "name": name,
    };

    await pb.collection('documents').update(
          documentId,
          body: body,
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

Future<void> deleteDocuments(
  BuildContext context,
  void Function(String) changeLang,
  Future<void> Function() initload,
  String question,
  String yes,
  String no,
  String documentId,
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
        await pb.collection('documents').delete(documentId);
        await initload();
        // ignore: use_build_context_synchronously
        Navigator.pop(context);
        // ignore: use_build_context_synchronously
        Navigator.pop(context);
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
