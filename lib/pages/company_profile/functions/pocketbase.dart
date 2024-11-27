// ignore_for_file: depend_on_referenced_packages

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:http_parser/http_parser.dart';
import 'package:mime/mime.dart';
import 'package:onesignal_flutter/onesignal_flutter.dart';
import 'package:pocketbase/pocketbase.dart';
import 'package:quickalert/models/quickalert_type.dart';
import 'package:quickalert/widgets/quickalert_dialog.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timal/pages/company_profile/functions/utils.dart';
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
          filter: 'user >= "$model"',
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

Future<Map<String, String>> getCompanyAddressData(
  BuildContext context,
  void Function(String) changeLang,
  String companyId,
) async {
  Map<String, String> companyArray = {
    'address': '',
    'city': '',
    'state': '',
    'country': '',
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
        return companyArray;
      }
      closeSession(
        context,
        changeLang,
      );
      return companyArray;
    }

    final resultList = await pb.collection('company_address').getList(
          page: 1,
          perPage: 1,
          filter: 'company >= "$companyId"',
        );

    if (resultList.totalItems > 0) {
      dynamic companyData = resultList.items[0].toJson();
      companyArray['address'] = companyData['address'];
      companyArray['city'] = companyData['city'];
      companyArray['state'] = companyData['state'];
      companyArray['country'] = companyData['country'];
      companyArray['id'] = companyData['id'];
    }

    return companyArray;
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

Future<void> saveCompanyProfile(
  BuildContext context,
  void Function(String) changeLang,
  String title,
  String subtitle,
  dynamic image,
  dynamic byteImage,
  String companyName,
  String companyEmail,
  String companyPhone,
) async {
  String? mimeType = '';
  List<int>? compressedImage;

  if (image != '') {
    mimeType = lookupMimeType(image.name);

    // Comprimir imagen
    final originalImage = img.decodeImage(byteImage);
    if (originalImage != null) {
      // Redimensionar si es muy grande (por ejemplo, más de 800px)
      var resizedImage = originalImage;
      if (originalImage.width > 800) {
        resizedImage = img.copyResize(originalImage, width: 800);
      }

      // Comprimir con calidad del 85%
      compressedImage = img.encodeJpg(resizedImage, quality: 85);
      byteImage = compressedImage;
    }
  }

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
    final resultList = await pb.collection('company').getList(
          page: 1,
          perPage: 1,
          filter: 'user = "$model"',
        );
    if (resultList.totalItems > 0) {
      dynamic picData = resultList.items[0].toJson();
      if (image == '') {
        await pb.collection('company').update(
          picData['id'],
          body: {
            "name": companyName,
            "email": companyEmail,
            "phone": companyPhone,
          },
        );
      } else {
        await pb.collection('company').update(
          picData['id'],
          body: {
            "name": companyName,
            "email": companyEmail,
            "phone": companyPhone,
          },
          files: [
            http.MultipartFile.fromBytes(
              'img',
              byteImage,
              filename: image.name,
              contentType: MediaType.parse(mimeType.toString()),
            ),
          ],
        );
      }
    } else {
      if (image == '') {
        await pb.collection('company').create(
          body: {
            "name": companyName,
            "email": companyEmail,
            "phone": companyPhone,
            "user": model,
          },
        );
      } else {
        await pb.collection('company').create(
          body: {
            "name": companyName,
            "email": companyEmail,
            "phone": companyPhone,
            "user": model,
          },
          files: [
            http.MultipartFile.fromBytes(
              'img',
              byteImage,
              filename: image.name,
              contentType: MediaType.parse(mimeType.toString()),
            ),
          ],
        );
      }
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

Future<void> saveCompanyAddress(
  BuildContext context,
  void Function(String) changeLang,
  String title,
  String subtitle,
  String address,
  String city,
  String state,
  String country,
  String companyId,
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
    final resultList = await pb.collection('company_address').getList(
          page: 1,
          perPage: 1,
          filter: 'company = "$companyId"',
        );
    if (resultList.totalItems > 0) {
      dynamic picData = resultList.items[0].toJson();
      await pb.collection('company_address').update(
        picData['id'],
        body: {
          "address": address,
          "city": city,
          "state": state,
          "country": country,
        },
      );
    } else {
      await pb.collection('company_address').create(
        body: {
          "address": address,
          "city": city,
          "state": state,
          "country": country,
          "company": companyId
        },
      );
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
