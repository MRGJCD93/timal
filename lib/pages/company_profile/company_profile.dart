import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:timal/pages/company_profile/views/company_profile_mobile.dart';
import 'package:timal/pages/company_profile/views/company_profile_web.dart';

class CompanyProfilePage extends StatelessWidget {
  final String title;
  final void Function(String) changeLang;
  final void Function(int) mobileRouter;

  const CompanyProfilePage({
    super.key,
    required this.title,
    required this.changeLang,
    required this.mobileRouter,
  });

  @override
  Widget build(BuildContext context) {
    var screenWidth = MediaQuery.of(context).size.width;
    if (screenWidth > 600 && kIsWeb) {
      return CompanyProfileWebView(
          title: title, changeLang: changeLang, mobileRouter: mobileRouter);
    } else {
      return CompanyProfileMobileView(
          title: title, changeLang: changeLang, mobileRouter: mobileRouter);
    }
  }
}
