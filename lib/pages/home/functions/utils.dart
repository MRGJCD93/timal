import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timal/pages/project_options/project_options.dart';

String capitalizeFirstLetter(String text) {
  if (text.isEmpty) {
    return text;
  }
  return text[0].toUpperCase() + text.substring(1).toLowerCase();
}

Future<void> goToProjectById(
  BuildContext context,
  String projectId,
  changeLang,
  mobileRouter,
  companyId,
) async {
  final SharedPreferences prefs = await SharedPreferences.getInstance();
  await prefs.setString('projectId', projectId);
  await prefs.setString('companyId', companyId);
  // ignore: use_build_context_synchronously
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
      );
    }
  }
}
