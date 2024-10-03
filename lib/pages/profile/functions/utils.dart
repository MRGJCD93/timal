import 'package:flutter/material.dart';
import 'package:timal/pages/company_profile/company_profile.dart';

String capitalizeFirstLetter(String text) {
  if (text.isEmpty) {
    return text;
  }
  return text[0].toUpperCase() + text.substring(1).toLowerCase();
}

void goToCompany(
  BuildContext context,
  String title,
  Function(String) changeLang,
  Function(int) mobileRouter,
) {
  if (context.mounted) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => CompanyProfilePage(
          title: title,
          changeLang: changeLang,
          mobileRouter: mobileRouter,
        ),
      ),
    );
  }
}
