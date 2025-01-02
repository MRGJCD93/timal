// ignore_for_file: use_build_context_synchronously

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:timal/pages/project_options/views/project_options_mobile.dart';
import 'package:timal/pages/project_options/views/project_options_web.dart';

class ProjectOptionsPage extends StatelessWidget {
  final void Function(String) changeLang;
  final void Function(int) mobileRouter;

  const ProjectOptionsPage({
    super.key,
    required this.changeLang,
    required this.mobileRouter,
  });

  @override
  Widget build(BuildContext context) {
    var screenWidth = MediaQuery.of(context).size.width;
    if (screenWidth > 600 && kIsWeb) {
      return ProjectOptionsWebView(
          changeLang: changeLang, mobileRouter: mobileRouter);
    } else {
      return ProjectOptionsMobileView(
          changeLang: changeLang, mobileRouter: mobileRouter);
    }
  }
}
