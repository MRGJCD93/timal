// ignore_for_file: use_build_context_synchronously

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:timal/pages/materials/views/materials_mobile.dart';
import 'package:timal/pages/materials/views/materials_web.dart';

class MaterialsPage extends StatelessWidget {
  final void Function(String) changeLang;
  const MaterialsPage({
    super.key,
    required this.changeLang,
  });

  @override
  Widget build(BuildContext context) {
    var screenWidth = MediaQuery.of(context).size.width;
    if (screenWidth > 600 && kIsWeb) {
      return MaterialsWebView(changeLang: changeLang);
    } else {
      return MaterialsMobileView(changeLang: changeLang);
    }
  }
}
