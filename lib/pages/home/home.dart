// ignore_for_file: use_build_context_synchronously

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:timal/pages/home/views/home_mobile.dart';
import 'package:timal/pages/home/views/home_web.dart';

class HomePage extends StatelessWidget {
  final void Function(int, {int? statusProject}) mobileRouter;
  final void Function(String) changeLang;
  const HomePage({
    super.key,
    required this.mobileRouter,
    required this.changeLang,
  });

  @override
  Widget build(BuildContext context) {
    var screenWidth = MediaQuery.of(context).size.width;
    if (screenWidth > 600 && kIsWeb) {
      return HomeWebView(mobileRouter: mobileRouter, changeLang: changeLang);
    } else {
      return HomeMobileView(mobileRouter: mobileRouter, changeLang: changeLang);
    }
  }
}
