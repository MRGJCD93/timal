import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:pocketbase/pocketbase.dart';
import 'package:timal/pages/info_job/views/info_job_main_mobile.dart';
import 'package:timal/pages/info_job/views/info_job_main_web.dart';

final pb = PocketBase("https://api.timaljob.com");

class InfoJobMainPage extends StatelessWidget {
  final void Function(String) changeLang;
  final void Function(int) mobileRouter;
  const InfoJobMainPage({
    super.key,
    required this.changeLang,
    required this.mobileRouter,
  });

  @override
  Widget build(BuildContext context) {
    var screenWidth = MediaQuery.of(context).size.width;
    if (screenWidth > 600 && kIsWeb) {
      return InfoJobMainWebView(
          changeLang: changeLang, mobileRouter: mobileRouter);
    } else {
      return InfoJobMainMobileView(
          changeLang: changeLang, mobileRouter: mobileRouter);
    }
  }
}
