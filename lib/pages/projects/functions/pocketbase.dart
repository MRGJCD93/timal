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
import 'package:timal/pages/projects/functions/utils.dart';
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

Future<Map<String, dynamic>> getUserData(
  BuildContext context,
  void Function(String) changeLang,
) async {
  Map<String, String> userArray = {
    'name': '',
    'email': '',
    'type': '',
    'created': '',
    'updated': '',
    'company_id': '',
    'id': '',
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
        return userArray;
      }
      closeSession(
        context,
        changeLang,
      );
      return userArray;
    }

    final resultList = await pb.collection('users').getList(
          page: 1,
          perPage: 1,
          filter: 'id = "$model"',
        );

    if (resultList.totalItems > 0) {
      dynamic userData = resultList.items[0].toJson();
      dynamic created = userData['created'].split(' ');
      dynamic updated = userData['updated'].split(' ');
      userArray['name'] =
          '${capitalizeFirstLetter(userData['name'])} ${capitalizeFirstLetter(userData['lastname'])}';
      userArray['email'] = userData['email'];
      userArray['type'] = userData['type'];
      userArray['created'] = created[0];
      userArray['updated'] = updated[0];
      userArray['company_id'] = userData['company_id'];
      userArray['id'] = userData['id'];
    }

    return userArray;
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
    return userArray;
  }
}

Future<Map<String, String>> getCompanyData(
  BuildContext context,
  void Function(String) changeLang,
) async {
  Map<String, String> companyArray = {
    'name': '',
    'email': '',
    'phone': '',
    'img': '',
    'id': '',
  };
  try {
    if (context.mounted) {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final String? model = prefs.getString('model');
      final String? token = prefs.getString('token');

      pb.authStore.save(
        token.toString(),
        model.toString(),
      );

      if (!pb.authStore.isValid) {
        if (!context.mounted) {
          return companyArray;
        }
        closeSession(
          context,
          changeLang,
        );
        return companyArray;
      }

      final resultList = await pb.collection('company').getList(
            page: 1,
            perPage: 1,
            filter: 'user = "$model"',
          );

      if (resultList.totalItems > 0) {
        dynamic companyData = resultList.items[0].toJson();
        companyArray['name'] = capitalizeFirstLetter(companyData['name']);
        companyArray['email'] = companyData['email'];
        companyArray['phone'] = companyData['phone'];
        companyArray['id'] = companyData['id'];
        if (companyData['img'].length > 0) {
          companyArray['img'] =
              'https://api.timaljob.com/api/files/${companyData['collectionId']}/${companyData['id']}/${companyData['img']}';
        }
      }

      return companyArray;
    } else {
      return companyArray;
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
    return companyArray;
  }
}

Future<void> saveNewProject(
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
  String companyId,
  String completeDataTitle,
  String completeDataSubtitle,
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
    if (name.isNotEmpty &&
        description.isNotEmpty &&
        address.isNotEmpty &&
        client.isNotEmpty) {
      final body = <String, dynamic>{
        "name": name,
        "description": description,
        "address": address,
        "client": client,
        "company": companyId,
        "status": status
      };

      if (imageBytes == 'empty') {
        await pb.collection('projects').create(body: body);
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

        await pb.collection('projects').create(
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
    } else {
      QuickAlert.show(
        // ignore: use_build_context_synchronously
        context: context,
        width: kIsWeb ? 500 : double.infinity,
        type: QuickAlertType.warning,
        title: completeDataTitle,
        text: completeDataSubtitle,
        confirmBtnText: 'OK',
        confirmBtnTextStyle: const TextStyle(
          color: Colors.white,
        ),
        confirmBtnColor: const Color(0xFF163564),
      );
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
  }
}

Future<dynamic> getProjectDataByCompany(
  BuildContext context,
  void Function(String) changeLang,
  int status,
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

    final resultList = await pb.collection('projects').getList(
          page: page,
          perPage: perPage,
          filter: 'company.user = "$model" && status = $status',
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

Future<dynamic> getProjectDataByWorker(
  BuildContext context,
  void Function(String) changeLang,
  int status,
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

    final resultList = await pb.collection('workers').getList(
        page: page,
        perPage: perPage,
        filter: 'user = "$model" && project.status = $status',
        sort: '-created',
        expand: 'project');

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

Future<dynamic> getProjectSearch(
  BuildContext context,
  void Function(String) changeLang,
  String search,
  String companyId,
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

    final resultList = await pb.collection('projects').getList(
          page: 1,
          perPage: 50,
          filter:
              '(name ~ "$search" || description ~ "$search") && company = "$companyId"',
          sort: '-created',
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
