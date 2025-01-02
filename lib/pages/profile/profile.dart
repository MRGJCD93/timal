import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:timal/pages/profile/views/profile_mobile.dart';
import 'package:timal/pages/profile/views/profile_web.dart';

class ProfilePage extends StatelessWidget {
  final void Function(String) changeLang;
  final void Function(int) mobileRouter;
  const ProfilePage({
    super.key,
    required this.changeLang,
    required this.mobileRouter,
  });

  @override
  Widget build(BuildContext context) {
    double screenWidth = MediaQuery.of(context).size.width;
    if (screenWidth > 600 && kIsWeb) {
      return ProfileWebView(changeLang: changeLang, mobileRouter: mobileRouter);
    } else {
      return ProfileMobileView(
          changeLang: changeLang, mobileRouter: mobileRouter);
    }
  }
}
