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

Future<void> saveNewMaterial(
  BuildContext context,
  void Function(String) changeLang,
  String title,
  String subtitle,
  String refCode,
  String metric,
  String name,
  String brand,
  String description,
  double price,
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
    await pb.collection('materials').create(
      body: {
        "ref_code": refCode,
        "metric_unit": metric,
        "name": name,
        "brand": brand,
        "description": description,
        "price": price,
        "company": companyId,
        "type": "material",
      },
    );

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

Future<dynamic> getMaterials(
  BuildContext context,
  void Function(String) changeLang,
  String companyId,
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

    final resultList = await pb.collection('materials').getList(
          page: page,
          perPage: perPage,
          filter: 'company = "$companyId" && type = "material"',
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

Future<void> updateMaterialItems(
  BuildContext context,
  void Function(String) changeLang,
  String title,
  String subtitle,
  String refCode,
  String metric,
  String name,
  String brand,
  String description,
  double price,
  String companyId,
  String materialId,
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
    await pb.collection('materials').update(
      materialId,
      body: {
        "ref_code": refCode,
        "metric_unit": metric,
        "name": name,
        "brand": brand,
        "description": description,
        "price": price,
        "company": companyId,
      },
    );

    QuickAlert.show(
      // ignore: use_build_context_synchronously
      context: context,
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

Future<void> deleteMaterial(
  BuildContext context,
  void Function(String) changeLang,
  Future<void> Function() initload,
  String question,
  String title,
  String subtitle,
  String yes,
  String no,
  String materialId,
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
        await pb.collection('materials').delete(materialId);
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
