import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:timal/pages/login/views/login_mobile.dart';
import 'package:timal/pages/login/views/login_web.dart';

class LoginPage extends StatelessWidget {
  final void Function(String) changeLang;
  const LoginPage({
    super.key,
    required this.changeLang,
  });

  @override
  Widget build(BuildContext context) {
    var screenWidth = MediaQuery.of(context).size.width;
    if (screenWidth > 600 && kIsWeb) {
      return LoginWebView(changeLang: changeLang);
    } else {
      return LoginMobileView(changeLang: changeLang);
    }
  }
}
