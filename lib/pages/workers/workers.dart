import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:timal/pages/workers/views/workers_mobile.dart';
import 'package:timal/pages/workers/views/workers_web.dart';

class WorkersPage extends StatelessWidget {
  final void Function(String) changeLang;
  final void Function(int) mobileRouter;
  const WorkersPage({
    super.key,
    required this.changeLang,
    required this.mobileRouter,
  });

  @override
  Widget build(BuildContext context) {
    var screenWidth = MediaQuery.of(context).size.width;
    if (screenWidth > 600 && kIsWeb) {
      return WorkersWebView(changeLang: changeLang, mobileRouter: mobileRouter);
    } else {
      return WorkersMobileView(
          changeLang: changeLang, mobileRouter: mobileRouter);
    }
  }
}
