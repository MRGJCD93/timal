import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:pocketbase/pocketbase.dart';
import 'package:timal/pages/info_job/views/info_job_mobile.dart';
import 'package:timal/pages/info_job/views/info_job_web.dart';

final pb = PocketBase("https://api.timaljob.com");

class InfoJobPage extends StatelessWidget {
  final void Function(String) changeLang;
  final void Function(int) mobileRouter;

  const InfoJobPage({
    super.key,
    required this.changeLang,
    required this.mobileRouter,
  });

  @override
  Widget build(BuildContext context) {
    var screenWidth = MediaQuery.of(context).size.width;
    if (screenWidth > 600 && kIsWeb) {
      return InfoJobWebView(changeLang: changeLang, mobileRouter: mobileRouter);
    } else {
      return InfoJobMobileView(
          changeLang: changeLang, mobileRouter: mobileRouter);
    }
  }
}
