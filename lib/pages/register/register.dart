import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:timal/pages/register/views/register_mobile.dart';
import 'package:timal/pages/register/views/register_web.dart';

class RegisterPage extends StatelessWidget {
  final void Function(String) changeLang;
  const RegisterPage({
    super.key,
    required this.changeLang,
  });

  @override
  Widget build(BuildContext context) {
    var screenWidth = MediaQuery.of(context).size.width;
    if (screenWidth > 600 && kIsWeb) {
      return RegisterWebView(changeLang: changeLang);
    } else {
      return RegisterMobileView(changeLang: changeLang);
    }
  }
}
