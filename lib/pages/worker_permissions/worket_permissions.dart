// ignore_for_file: use_build_context_synchronously

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:timal/pages/worker_permissions/views/worker_permissions_mobile.dart';
import 'package:timal/pages/worker_permissions/views/worker_permissions_web.dart';

class WorkerPermissionsPage extends StatelessWidget {
  final void Function(String) changeLang;
  final void Function(int) mobileRouter;
  const WorkerPermissionsPage({
    super.key,
    required this.changeLang,
    required this.mobileRouter,
  });

  @override
  Widget build(BuildContext context) {
    var screenWidth = MediaQuery.of(context).size.width;
    if (screenWidth > 600 && kIsWeb) {
      return WorkerPermissionsWebView(
          changeLang: changeLang, mobileRouter: mobileRouter);
    } else {
      return WorkerPermissionsMobileView(
          changeLang: changeLang, mobileRouter: mobileRouter);
    }
  }
}
