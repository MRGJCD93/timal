import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:timal/pages/calendar_main/views/calendar_main_mobile.dart';
import 'package:timal/pages/calendar_main/views/calendar_main_web.dart';

class CalendarMainPage extends StatelessWidget {
  final void Function(String) changeLang;
  final void Function(int) mobileRouter;
  const CalendarMainPage({
    super.key,
    required this.changeLang,
    required this.mobileRouter,
  });

  @override
  Widget build(BuildContext context) {
    var screenWidth = MediaQuery.of(context).size.width;
    if (screenWidth > 600 && kIsWeb) {
      return CalendarMainWebView(
          changeLang: changeLang, mobileRouter: mobileRouter);
    } else {
      return CalendarMainMobileView(
          changeLang: changeLang, mobileRouter: mobileRouter);
    }
  }
}
