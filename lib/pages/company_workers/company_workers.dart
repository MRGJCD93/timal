import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:timal/pages/company_workers/views/company_workers_mobile.dart';
import 'package:timal/pages/company_workers/views/company_workers_web.dart';

class CompanyWorkersPage extends StatelessWidget {
  final void Function(String) changeLang;
  final void Function(int) mobileRouter;

  const CompanyWorkersPage({
    super.key,
    required this.changeLang,
    required this.mobileRouter,
  });

  @override
  Widget build(BuildContext context) {
    var screenWidth = MediaQuery.of(context).size.width;
    if (screenWidth > 600 && kIsWeb) {
      return CompanyWorkersWebView(
          changeLang: changeLang, mobileRouter: mobileRouter);
    } else {
      return CompanyWorkersMobileView(
          changeLang: changeLang, mobileRouter: mobileRouter);
    }
  }
}
