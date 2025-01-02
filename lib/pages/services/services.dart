import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:timal/pages/services/views/services_mobile.dart';
import 'package:timal/pages/services/views/services_web.dart';

class ServicesPage extends StatelessWidget {
  final void Function(String) changeLang;
  const ServicesPage({
    super.key,
    required this.changeLang,
  });

  @override
  Widget build(BuildContext context) {
    var screenWidth = MediaQuery.of(context).size.width;
    if (screenWidth > 600 && kIsWeb) {
      return ServicesWebView(changeLang: changeLang);
    } else {
      return ServicesMobileView(changeLang: changeLang);
    }
  }
}
