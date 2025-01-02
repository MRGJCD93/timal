import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:timal/pages/menu/views/menu_mobile.dart';
import 'package:timal/pages/menu/views/menu_web.dart';

class MenuPage extends StatelessWidget {
  final void Function(String) changeLang;
  const MenuPage({
    super.key,
    required this.changeLang,
  });

  @override
  Widget build(BuildContext context) {
    var screenWidth = MediaQuery.of(context).size.width;
    if (screenWidth > 600 && kIsWeb) {
      return MenuWebView(changeLang: changeLang);
    } else {
      return MenuMobileView(changeLang: changeLang);
    }
  }
}
