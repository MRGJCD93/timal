// ignore_for_file: use_build_context_synchronously

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:timal/pages/permissions/views/permissions_mobile.dart';
import 'package:timal/pages/permissions/views/permissions_web.dart';

class PermissionsPage extends StatelessWidget {
  final void Function(String) changeLang;
  const PermissionsPage({
    super.key,
    required this.changeLang,
  });

  @override
  Widget build(BuildContext context) {
    var screenWidth = MediaQuery.of(context).size.width;
    if (screenWidth > 600 && kIsWeb) {
      return PermissionsWebView(changeLang: changeLang);
    } else {
      return PermissionsMobileView(changeLang: changeLang);
    }
  }
}
