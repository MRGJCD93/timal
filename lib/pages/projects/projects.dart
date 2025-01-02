// ignore_for_file: use_build_context_synchronously
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:timal/pages/projects/views/projects_mobile.dart';
import 'package:timal/pages/projects/views/projects_web.dart';

class ProjectsPage extends StatelessWidget {
  final void Function(int) mobileRouter;
  final void Function(String) changeLang;
  final int statusProject;

  const ProjectsPage({
    super.key,
    required this.mobileRouter,
    required this.changeLang,
    required this.statusProject,
  });

  @override
  Widget build(BuildContext context) {
    var screenWidth = MediaQuery.of(context).size.width;
    if (screenWidth > 600 && kIsWeb) {
      return ProjectsWebView(
          mobileRouter: mobileRouter,
          changeLang: changeLang,
          statusProject: statusProject);
    } else {
      return ProjectsMobileView(
          mobileRouter: mobileRouter,
          changeLang: changeLang,
          statusProject: statusProject);
    }
  }
}
